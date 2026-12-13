package com.camasirhane.bildirim;

import java.time.OffsetDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Öğrenciye gönderilen bildirim kaydı. Tablo: {@code bildirim}. */
@Entity
@Table(name = "bildirim")
public class Bildirim {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "kullanici_id", nullable = false)
    private Long kullaniciId;

    @Column(name = "slot_id")
    private Long slotId;

    @Column(name = "bildirim_turu_id", nullable = false)
    private Long bildirimTuruId;

    @Column(name = "mesaj", nullable = false)
    private String mesaj;

    @Column(name = "okundu", nullable = false)
    private boolean okundu;

    @Column(name = "olusturma_zamani", nullable = false)
    private OffsetDateTime olusturmaZamani;

    protected Bildirim() {
    }

    public Bildirim(Long kullaniciId, Long slotId, Long bildirimTuruId, String mesaj) {
        this.kullaniciId = kullaniciId;
        this.slotId = slotId;
        this.bildirimTuruId = bildirimTuruId;
        this.mesaj = mesaj;
        this.okundu = false;
        this.olusturmaZamani = OffsetDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public Long getKullaniciId() {
        return kullaniciId;
    }

    public Long getSlotId() {
        return slotId;
    }

    public Long getBildirimTuruId() {
        return bildirimTuruId;
    }

    public String getMesaj() {
        return mesaj;
    }

    public boolean isOkundu() {
        return okundu;
    }

    public OffsetDateTime getOlusturmaZamani() {
        return olusturmaZamani;
    }
}
