package com.camasirhane.ariza;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.OptionalLong;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

/**
 * Yerel PostgreSQL'de schema.sql ve ornek_veri.sql'in kurulu olmasını ister.
 * Her test kendi makinesini oluşturur, kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@Transactional
class JdbcArizaKayitlariTests {

    private static final long OGRENCI_A = 101;
    private static final long YONETICI = 103;

    @Autowired
    private JdbcArizaKayitlari kayitlar;

    @Autowired
    private JdbcTemplate jdbc;

    private long makineId;

    @BeforeEach
    void hazirla() {
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('ARIZA-TEST', 8, 60, 60) returning id""", Long.class);
        makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, 'ARIZA-TEST') returning id""", Long.class, turId);
    }

    @Test
    void arizaAcikKayitOlarakEklenirVeBaslikAciklamadanUretilir() {
        long arizaId = kayitlar.arizaOlustur(makineId, OGRENCI_A, "  Makine su almıyor.  ");

        var satir = jdbc.queryForMap("select * from ariza where id = ?", arizaId);
        assertThat(satir.get("makine_id")).isEqualTo(makineId);
        assertThat(satir.get("bildiren_kullanici_id")).isEqualTo(OGRENCI_A);
        assertThat(satir.get("durum")).isEqualTo("ACIK");
        assertThat(satir.get("baslik")).isEqualTo("Makine su almıyor.");
        assertThat(satir.get("kapanma_zamani")).isNull();
    }

    @Test
    void uzunAciklamaBaslikta150KaraktereKesilirAciklamaTamKalir() {
        String uzun = "ş".repeat(200);

        long arizaId = kayitlar.arizaOlustur(makineId, OGRENCI_A, uzun);

        var satir = jdbc.queryForMap("select baslik, aciklama from ariza where id = ?", arizaId);
        assertThat((String) satir.get("baslik")).hasSize(JdbcArizaKayitlari.BASLIK_UZUNLUGU);
        assertThat(satir.get("aciklama")).isEqualTo(uzun);
    }

    @Test
    void baslikKesimiKarakterSinirindaYapilir() {
        // Emoji iki char (surrogate pair) kaplar; yarısından kesilmemeli.
        String metin = "a".repeat(149) + "😀" + "b";

        String baslik = JdbcArizaKayitlari.baslikUret(metin);

        assertThat(baslik.codePointCount(0, baslik.length())).isEqualTo(150);
        assertThat(baslik).endsWith("😀");
    }

    @Test
    void bakimAcikArizayiKapatirVeMakineKimliginiDoner() {
        long arizaId = kayitlar.arizaOlustur(makineId, OGRENCI_A, "Kapak kilitli kalıyor.");

        OptionalLong sonuc = kayitlar.bakimKaydet(arizaId, YONETICI, "Kilit değiştirildi.");

        assertThat(sonuc).hasValue(makineId);
        assertThat(jdbc.queryForObject("select durum from ariza where id = ?", String.class, arizaId))
                .isEqualTo("KAPALI");
        assertThat(jdbc.queryForObject("select count(*) from bakim where ariza_id = ? and gorevli_id = ?",
                Long.class, arizaId, YONETICI)).isEqualTo(1);
    }

    @Test
    void kapaliArizadaBakimBosDonerVeIkinciKayitAcilmaz() {
        long arizaId = kayitlar.arizaOlustur(makineId, OGRENCI_A, "Kapak kilitli kalıyor.");
        kayitlar.bakimKaydet(arizaId, YONETICI, "Kilit değiştirildi.");

        OptionalLong ikinci = kayitlar.bakimKaydet(arizaId, YONETICI, "Tekrar bakıldı.");

        assertThat(ikinci).isEmpty();
        assertThat(jdbc.queryForObject("select count(*) from bakim where ariza_id = ?", Long.class, arizaId))
                .isEqualTo(1);
    }

    @Test
    void olmayanMakineKilitlenirken404Doner() {
        kayitlar.makineyiKilitle(makineId);

        assertThatThrownBy(() -> kayitlar.makineyiKilitle(Long.MAX_VALUE))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        hata -> assertThat(hata.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }

    @Test
    void olmayanArizayaBakim404Doner() {
        assertThatThrownBy(() -> kayitlar.bakimKaydet(Long.MAX_VALUE, YONETICI, "Bakım."))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        hata -> assertThat(hata.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }
}
