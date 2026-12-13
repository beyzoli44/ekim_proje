package com.camasirhane.rapor;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

import com.camasirhane.rapor.RaporOzeti.MakineRezervasyonSayisi;

/**
 * Yerel PostgreSQL'de SQL 01–05'in ve ornek_ortak_veri.sql'in kurulu olmasını ister.
 * Her test kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@Transactional
class RaporSorgulariTests {

    @Autowired
    private RaporSorgulari raporSorgulari;

    @Autowired
    private JdbcTemplate jdbc;

    @Test
    void doluMakineBirBosMakineSifirDoner() {
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('RAPOR-TEST', 8, 60, 60) returning id""", Long.class);
        long doluMakine = makineEkle(turId, "RAPOR-TEST-1");
        long bosMakine = makineEkle(turId, "RAPOR-TEST-2");
        Long slotId = jdbc.queryForObject("""
                insert into slot (makine_id, baslangic, bitis)
                values (?, now(), now() + interval '1 hour') returning id""", Long.class, doluMakine);
        jdbc.update("insert into rezervasyon (slot_id, kullanici_id, durum) values (?, 102, 'IPTAL')", slotId);
        jdbc.update("insert into rezervasyon (slot_id, kullanici_id, durum) values (?, 101, 'AKTIF')", slotId);

        assertThat(raporSorgulari.makineRezervasyonSayilari()).containsSubsequence(
                new MakineRezervasyonSayisi(doluMakine, 1),
                new MakineRezervasyonSayisi(bosMakine, 0));
    }

    @Test
    void toplamCezaSayisiEklenenCezaylaArtar() {
        long once = raporSorgulari.toplamCezaSayisi();
        Long turId = jdbc.queryForObject(
                "insert into ceza_turu (ad) values ('Rapor test türü') returning id", Long.class);
        jdbc.update("insert into ceza (kullanici_id, ceza_turu_id, aciklama) values (101, ?, 'Test')", turId);

        assertThat(raporSorgulari.toplamCezaSayisi()).isEqualTo(once + 1);
    }

    @Test
    void acikArizaSayisiKapaliArizayiSaymaz() {
        long once = raporSorgulari.acikArizaSayisi();
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('RAPOR-TEST', 8, 60, 60) returning id""", Long.class);
        long makineId = makineEkle(turId, "RAPOR-TEST-1");
        arizaEkle(makineId, "ACIK");
        arizaEkle(makineId, "KAPALI");

        assertThat(raporSorgulari.acikArizaSayisi()).isEqualTo(once + 1);
    }

    private void arizaEkle(long makineId, String durum) {
        jdbc.update("""
                insert into ariza (makine_id, bildiren_kullanici_id, baslik, aciklama, durum)
                values (?, 101, 'Test', 'Test', ?)""", makineId, durum);
    }

    private long makineEkle(Long turId, String kod) {
        return jdbc.queryForObject(
                "insert into makine (camasirhane_id, makine_turu_id, kod) values (1, ?, ?) returning id",
                Long.class, turId, kod);
    }
}
