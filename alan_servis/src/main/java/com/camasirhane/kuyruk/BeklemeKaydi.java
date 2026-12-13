package com.camasirhane.kuyruk;

import java.time.OffsetDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Bir öğrencinin dolu bir slot için kuyruktaki yeri. Tablo: {@code bekleme_kaydi}. */
@Entity
@Table(name = "bekleme_kaydi")
public class BeklemeKaydi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "slot_id", nullable = false)
    private Long slotId;

    @Column(name = "kullanici_id", nullable = false)
    private Long kullaniciId;

    @Column(name = "katilma_zamani", nullable = false)
    private OffsetDateTime katilmaZamani;

    /** Büyük sayı daha yüksek önceliktir. */
    @Column(name = "oncelik", nullable = false)
    private int oncelik;

    @Enumerated(EnumType.STRING)
    @Column(name = "durum", nullable = false)
    private BeklemeDurumu durum;

    /** JPA için gereklidir. */
    protected BeklemeKaydi() {
    }

    public BeklemeKaydi(Long slotId, Long kullaniciId) {
        this.slotId = slotId;
        this.kullaniciId = kullaniciId;
        this.katilmaZamani = OffsetDateTime.now();
        this.durum = BeklemeDurumu.BEKLIYOR;
    }

    /** Strateji gösterimi gibi bellek içi örnek kayıtlar için fabrika metodu. */
    public static BeklemeKaydi ornek(
            Long id,
            Long slotId,
            Long kullaniciId,
            OffsetDateTime katilmaZamani,
            int oncelik) {
        BeklemeKaydi kayit = new BeklemeKaydi();
        kayit.id = id;
        kayit.slotId = slotId;
        kayit.kullaniciId = kullaniciId;
        kayit.katilmaZamani = katilmaZamani;
        kayit.oncelik = oncelik;
        kayit.durum = BeklemeDurumu.BEKLIYOR;
        return kayit;
    }

    public void bildirildiYap() {
        durum = BeklemeDurumu.BILDIRILDI;
    }

    public void iptalEt() {
        durum = BeklemeDurumu.IPTAL;
    }

    public Long getId() {
        return id;
    }

    public Long getSlotId() {
        return slotId;
    }

    public Long getKullaniciId() {
        return kullaniciId;
    }

    public OffsetDateTime getKatilmaZamani() {
        return katilmaZamani;
    }

    public int getOncelik() {
        return oncelik;
    }

    public BeklemeDurumu getDurum() {
        return durum;
    }
}
