package com.camasirhane.ceza;

import java.time.OffsetDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Bir öğrenciye verilen ceza. Tablo: {@code ceza}. */
@Entity
@Table(name = "ceza")
public class Ceza {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "kullanici_id", nullable = false)
    private Long kullaniciId;

    @Column(name = "ceza_turu_id", nullable = false)
    private Long cezaTuruId;

    @Column(name = "aciklama", nullable = false)
    private String aciklama;

    @Column(name = "olusturma_zamani", nullable = false)
    private OffsetDateTime olusturmaZamani;

    /** JPA için gereklidir. */
    protected Ceza() {
    }

    public Ceza(Long kullaniciId, Long cezaTuruId, String aciklama) {
        this.kullaniciId = kullaniciId;
        this.cezaTuruId = cezaTuruId;
        this.aciklama = aciklama;
        this.olusturmaZamani = OffsetDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public Long getKullaniciId() {
        return kullaniciId;
    }

    public Long getCezaTuruId() {
        return cezaTuruId;
    }

    public String getAciklama() {
        return aciklama;
    }

    public OffsetDateTime getOlusturmaZamani() {
        return olusturmaZamani;
    }
}
