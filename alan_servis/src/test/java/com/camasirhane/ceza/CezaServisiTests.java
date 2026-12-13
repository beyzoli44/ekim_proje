package com.camasirhane.ceza;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

/**
 * Yerel PostgreSQL'de şemanın ve demo öğrencilerinin (101, 102) kurulu olmasını ister.
 * Her test kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@Transactional
class CezaServisiTests {

    @Autowired
    private CezaServisi cezaServisi;

    @Autowired
    private JdbcTemplate jdbc;

    private Long cezaTuruId;

    @BeforeEach
    void cezaTuruEkle() {
        cezaTuruId = jdbc.queryForObject(
                "insert into ceza_turu (ad) values ('Test ceza türü') returning id", Long.class);
    }

    @Test
    void eklenenCezaKimlikVeZamanlaDoner() {
        CezaCevabi ceza = cezaServisi.ekle(101L, cezaTuruId, "Rezervasyon saatinde gelmedi.");

        assertThat(ceza.id()).isNotNull();
        assertThat(ceza.kullaniciId()).isEqualTo(101L);
        assertThat(ceza.cezaTuruId()).isEqualTo(cezaTuruId);
        assertThat(ceza.aciklama()).isEqualTo("Rezervasyon saatinde gelmedi.");
        assertThat(ceza.olusturmaZamani()).isNotNull();
    }

    @Test
    void listeYalnizIlgiliOgrencininCezalariniVerir() {
        CezaCevabi aCezasi = cezaServisi.ekle(101L, cezaTuruId, "A'nın cezası");
        CezaCevabi bCezasi = cezaServisi.ekle(102L, cezaTuruId, "B'nin cezası");

        assertThat(cezaServisi.listele(101L)).extracting(CezaCevabi::id)
                .contains(aCezasi.id())
                .doesNotContain(bCezasi.id());
    }

    @Test
    void enYeniCezaOnceGelir() {
        CezaCevabi ilk = cezaServisi.ekle(101L, cezaTuruId, "İlk");
        CezaCevabi ikinci = cezaServisi.ekle(101L, cezaTuruId, "İkinci");

        assertThat(cezaServisi.listele(101L)).extracting(CezaCevabi::id)
                .containsSubsequence(ikinci.id(), ilk.id());
    }

    @Test
    void olmayanOgrenciyeCezaEklenemez() {
        assertThatThrownBy(() -> cezaServisi.ekle(-1L, cezaTuruId, "Geçersiz"))
                .isInstanceOf(DataIntegrityViolationException.class);
    }
}
