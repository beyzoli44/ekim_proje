package com.camasirhane.bildirim;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Bildirim türünü temsil eder. Tablo: {@code bildirim_turu}. */
@Entity
@Table(name = "bildirim_turu")
public class BildirimTuru {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "kod", nullable = false, unique = true, length = 40)
    private String kod;

    @Column(name = "ad", nullable = false, length = 100)
    private String ad;

    protected BildirimTuru() {
    }

    public BildirimTuru(String kod, String ad) {
        this.kod = kod;
        this.ad = ad;
    }

    public Long getId() {
        return id;
    }

    public String getKod() {
        return kod;
    }

    public String getAd() {
        return ad;
    }
}
