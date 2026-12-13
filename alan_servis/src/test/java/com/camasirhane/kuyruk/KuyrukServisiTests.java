package com.camasirhane.kuyruk;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.assertj.core.api.ThrowableAssert.ThrowingCallable;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

/**
 * Yerel PostgreSQL'de SQL 01–04'ün ve ornek_ortak_veri.sql'in kurulu olmasını ister.
 * Her test kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@Transactional
class KuyrukServisiTests {

    private static final long OGRENCI_A = 101;
    private static final long OGRENCI_B = 102;

    @Autowired
    private KuyrukServisi kuyrukServisi;

    @Autowired
    private JdbcTemplate jdbc;

    private long slotId;

    @BeforeEach
    void slotEkle() {
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('KUYRUK-TEST', 8, 60, 60) returning id""", Long.class);
        Long makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, 'KUYRUK-TEST') returning id""", Long.class, turId);
        slotId = jdbc.queryForObject("""
                insert into slot (makine_id, baslangic, bitis)
                values (?, now(), now() + interval '1 hour') returning id""", Long.class, makineId);
    }

    @Test
    void katilanOgrenciBekliyorDurumundaKayitAlir() {
        BeklemeKaydiCevabi kayit = kuyrukServisi.katil(OGRENCI_B, slotId);

        assertThat(kayit.slotId()).isEqualTo(slotId);
        assertThat(kayit.durum()).isEqualTo("BEKLIYOR");
        assertThat(kuyrukServisi.kuyrugum(OGRENCI_B)).contains(kayit);
    }

    @Test
    void ayniSlotaTekrarKatilmaReddedilir() {
        kuyrukServisi.katil(OGRENCI_B, slotId);

        durumKoduDoner(HttpStatus.CONFLICT, () -> kuyrukServisi.katil(OGRENCI_B, slotId));
    }

    @Test
    void olmayanSlotaKatilmaReddedilir() {
        durumKoduDoner(HttpStatus.NOT_FOUND, () -> kuyrukServisi.katil(OGRENCI_B, -1));
    }

    @Test
    void kuyrugumBaskaOgrencininKaydiniGostermez() {
        BeklemeKaydiCevabi bKaydi = kuyrukServisi.katil(OGRENCI_B, slotId);

        assertThat(kuyrukServisi.kuyrugum(OGRENCI_A)).doesNotContain(bKaydi);
    }

    @Test
    void ayrilanKayitListedenCikarVeOgrenciYenidenKatilabilir() {
        BeklemeKaydiCevabi kayit = kuyrukServisi.katil(OGRENCI_B, slotId);

        kuyrukServisi.ayril(OGRENCI_B, kayit.id());

        assertThat(kuyrukServisi.kuyrugum(OGRENCI_B)).doesNotContain(kayit);
        assertThat(kuyrukServisi.katil(OGRENCI_B, slotId).id()).isNotEqualTo(kayit.id());
    }

    @Test
    void baskaOgrencininKaydindanAyrilmaReddedilirVeKayitKorunur() {
        BeklemeKaydiCevabi kayit = kuyrukServisi.katil(OGRENCI_B, slotId);

        durumKoduDoner(HttpStatus.FORBIDDEN, () -> kuyrukServisi.ayril(OGRENCI_A, kayit.id()));

        assertThat(kuyrukServisi.kuyrugum(OGRENCI_B)).contains(kayit);
    }

    @Test
    void olmayanKayittanAyrilmaReddedilir() {
        durumKoduDoner(HttpStatus.NOT_FOUND, () -> kuyrukServisi.ayril(OGRENCI_B, -1));
    }

    private static void durumKoduDoner(HttpStatus beklenen, ThrowingCallable islem) {
        assertThatThrownBy(islem).isInstanceOfSatisfying(ResponseStatusException.class,
                hata -> assertThat(hata.getStatusCode()).isEqualTo(beklenen));
    }
}
