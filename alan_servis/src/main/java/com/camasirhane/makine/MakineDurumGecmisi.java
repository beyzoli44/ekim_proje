package com.camasirhane.makine;

import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Makinenin durum geçiş kaydı. Tablo: {@code makine_durum_gecmisi}. */
@Entity
@Table(name = "makine_durum_gecmisi")
public class MakineDurumGecmisi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "makine_id", nullable = false)
    private Long makineId;

    @Enumerated(EnumType.STRING)
    @Column(name = "onceki_durum", length = 15)
    private MakineDurumu oncekiDurum;

    @Enumerated(EnumType.STRING)
    @Column(name = "yeni_durum", nullable = false, length = 15)
    private MakineDurumu yeniDurum;

    @Column(name = "degisiklik_zamani", nullable = false)
    private LocalDateTime degisiklikZamani;

    @Column(name = "degistiren_id")
    private Long degistirenId;

    protected MakineDurumGecmisi() {
    }

    public MakineDurumGecmisi(
            Long makineId,
            MakineDurumu oncekiDurum,
            MakineDurumu yeniDurum,
            Long degistirenId) {
        this.makineId = makineId;
        this.oncekiDurum = oncekiDurum;
        this.yeniDurum = yeniDurum;
        this.degisiklikZamani = LocalDateTime.now();
        this.degistirenId = degistirenId;
    }

    public Long getId() {
        return id;
    }

    public Long getMakineId() {
        return makineId;
    }

    public MakineDurumu getOncekiDurum() {
        return oncekiDurum;
    }

    public MakineDurumu getYeniDurum() {
        return yeniDurum;
    }

    public LocalDateTime getDegisiklikZamani() {
        return degisiklikZamani;
    }

    public Long getDegistirenId() {
        return degistirenId;
    }
}
