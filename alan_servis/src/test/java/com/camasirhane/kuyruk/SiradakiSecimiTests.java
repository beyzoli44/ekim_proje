package com.camasirhane.kuyruk;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;

import com.camasirhane.bildirim.SiraGeldi;
import com.camasirhane.rezervasyon.RezervasyonServisi;

/**
 * Yerel PostgreSQL'de SQL 01–05'in ve ortak demo kullanıcılarının kurulu olmasını ister.
 * Olay, iptal commit edildikten sonra yayımlandığı için testler geri alınan bir transaction
 * içinde çalışmaz. Her test kendi kayıtlarını siler.
 */
@SpringBootTest
@Import(SiradakiSecimiTests.OlayAyari.class)
class SiradakiSecimiTests {

    private static final long OGRENCI_A = 101;
    private static final long OGRENCI_B = 102;

    @Autowired
    private KuyrukServisi kuyrukServisi;

    @Autowired
    private RezervasyonServisi rezervasyonServisi;

    @Autowired
    private JdbcTemplate jdbc;

    @Autowired
    private OlayKaydi olaylar;

    private long turId;
    private long makineId;
    private long slotId;
    private long ogrenciC;

    @TestConfiguration
    static class OlayAyari {
        @Bean
        OlayKaydi siraGeldiKaydi() {
            return new OlayKaydi();
        }
    }

    static class OlayKaydi {
        final List<SiraGeldi> kayitlar = new CopyOnWriteArrayList<>();
        boolean hataVer;

        @EventListener
        public void dinle(SiraGeldi olay) {
            if (hataVer) {
                throw new IllegalStateException("Test: bildirim kaydedilemedi");
            }
            kayitlar.add(olay);
        }
    }

    @BeforeEach
    void hazirla() {
        String kod = "S-" + UUID.randomUUID().toString().substring(0, 12);
        turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values (?, 8, 60, 60) returning id""", Long.class, kod);
        makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, ?) returning id""", Long.class, turId, kod);
        ogrenciC = jdbc.queryForObject("""
                insert into kullanici (rol_id, oda_id, ad, soyad, eposta)
                values (1, 1, 'Test', 'C', ?) returning id""", Long.class, kod + "@example.com");
        slotId = rezervasyonServisi.slotOlustur(makineId, LocalDate.now(ZoneId.of("Europe/Istanbul"))
                .plusDays(1).atTime(10, 0).atOffset(ZoneOffset.ofHours(3))).id();
        olaylar.kayitlar.clear();
        olaylar.hataVer = false;
    }

    @AfterEach
    void temizle() {
        jdbc.update("delete from bildirim where slot_id = ?", slotId);
        jdbc.update("delete from bekleme_kaydi where slot_id = ?", slotId);
        jdbc.update("""
                delete from rezervasyon_gecmisi where rezervasyon_id in
                    (select id from rezervasyon where slot_id = ?)""", slotId);
        jdbc.update("delete from rezervasyon where slot_id = ?", slotId);
        jdbc.update("delete from slot where id = ?", slotId);
        jdbc.update("delete from makine where id = ?", makineId);
        jdbc.update("delete from makine_turu where id = ?", turId);
        jdbc.update("delete from kullanici where id = ?", ogrenciC);
    }

    @Test
    void iptaldeYalnizIlkBekleyeneHaberVerilir() {
        long rezervasyonId = rezervasyonServisi.olustur(OGRENCI_A, slotId).id();
        long bKaydi = kuyrukServisi.katil(OGRENCI_B, slotId).id();
        long cKaydi = kuyrukServisi.katil(ogrenciC, slotId).id();

        rezervasyonServisi.iptalEt(OGRENCI_A, rezervasyonId);

        assertThat(olaylar.kayitlar).containsExactly(new SiraGeldi(OGRENCI_B, slotId));
        assertThat(durum(bKaydi)).isEqualTo("BILDIRILDI");
        assertThat(durum(cKaydi)).isEqualTo("BEKLIYOR");
    }

    @Test
    void slotYenidenBosalincaSonrakiBekleyeneGecilir() {
        long aRezervasyonu = rezervasyonServisi.olustur(OGRENCI_A, slotId).id();
        kuyrukServisi.katil(OGRENCI_B, slotId);
        kuyrukServisi.katil(ogrenciC, slotId);
        rezervasyonServisi.iptalEt(OGRENCI_A, aRezervasyonu);

        long bRezervasyonu = rezervasyonServisi.olustur(OGRENCI_B, slotId).id();
        rezervasyonServisi.iptalEt(OGRENCI_B, bRezervasyonu);

        assertThat(olaylar.kayitlar).containsExactly(
                new SiraGeldi(OGRENCI_B, slotId), new SiraGeldi(ogrenciC, slotId));
    }

    @Test
    void kuyruktanAyrilanAtlanir() {
        long rezervasyonId = rezervasyonServisi.olustur(OGRENCI_A, slotId).id();
        kuyrukServisi.ayril(OGRENCI_B, kuyrukServisi.katil(OGRENCI_B, slotId).id());
        kuyrukServisi.katil(ogrenciC, slotId);

        rezervasyonServisi.iptalEt(OGRENCI_A, rezervasyonId);

        assertThat(olaylar.kayitlar).containsExactly(new SiraGeldi(ogrenciC, slotId));
    }

    @Test
    void kuyrukBossaOlayYayimlanmaz() {
        long rezervasyonId = rezervasyonServisi.olustur(OGRENCI_A, slotId).id();

        rezervasyonServisi.iptalEt(OGRENCI_A, rezervasyonId);

        assertThat(olaylar.kayitlar).isEmpty();
    }

    @Test
    void bildirimHatasiIptaliBozmazVeOgrenciKuyruktaKalir() {
        long rezervasyonId = rezervasyonServisi.olustur(OGRENCI_A, slotId).id();
        long bKaydi = kuyrukServisi.katil(OGRENCI_B, slotId).id();
        olaylar.hataVer = true;

        rezervasyonServisi.iptalEt(OGRENCI_A, rezervasyonId);

        assertThat(jdbc.queryForObject("select durum from rezervasyon where id = ?", String.class, rezervasyonId))
                .isEqualTo("IPTAL");
        assertThat(durum(bKaydi)).isEqualTo("BEKLIYOR");
    }

    private String durum(long kayitId) {
        return jdbc.queryForObject("select durum from bekleme_kaydi where id = ?", String.class, kayitId);
    }
}
