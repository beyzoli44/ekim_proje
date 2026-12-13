package com.camasirhane.rezervasyon;

import java.time.OffsetDateTime;
import jakarta.persistence.*;

@Entity
@Table(name = "rezervasyon")
public class Rezervasyon {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "slot_id", nullable = false)
    private Slot slot;
    @Column(name = "kullanici_id", nullable = false)
    private long kullaniciId;
    @Column(nullable = false, length = 20)
    private String durum;
    @Column(name = "olusturma_zamani", nullable = false)
    private OffsetDateTime olusturmaZamani;

    protected Rezervasyon() { }

    Rezervasyon(Slot slot, long kullaniciId) {
        this.slot = slot;
        this.kullaniciId = kullaniciId;
        this.durum = "AKTIF";
        this.olusturmaZamani = OffsetDateTime.now();
    }

    public Long getId() { return id; }
    public Slot getSlot() { return slot; }
    public long getKullaniciId() { return kullaniciId; }
    public String getDurum() { return durum; }
    void iptalEt() { durum = "IPTAL"; }

    RezervasyonCevabi cevap() {
        return new RezervasyonCevabi(id, slot.getId(), slot.getMakineId(),
                slot.getBaslangic(), slot.getBitis(), durum);
    }
}
