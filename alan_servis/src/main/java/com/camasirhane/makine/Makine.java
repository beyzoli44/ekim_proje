package com.camasirhane.makine;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "makine")
public class Makine {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "camasirhane_id", nullable = false)
    private Long camasirhaneId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "makine_turu_id", nullable = false)
    private MakineTuru tur;

    @Column(nullable = false, length = 20)
    private String kod;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 15)
    private MakineDurumu durum;

    protected Makine() {
    }

    public Makine(Long camasirhaneId, MakineTuru tur, String kod) {
        this.camasirhaneId = camasirhaneId;
        this.tur = tur;
        this.kod = kod;
        this.durum = MakineDurumu.BOS;
    }

    public MakineDurumGecmisi calistir(Long degistirenId) {
        return durumDegistir(mevcutState().calistir(), degistirenId);
    }

    public MakineDurumGecmisi calismayiBitir(Long degistirenId) {
        return durumDegistir(mevcutState().calismayiBitir(), degistirenId);
    }

    public MakineDurumGecmisi arizaBildir(Long degistirenId) {
        return durumDegistir(mevcutState().arizaBildir(), degistirenId);
    }

    public MakineDurumGecmisi bakimiTamamla(Long degistirenId) {
        return durumDegistir(mevcutState().bakimiTamamla(), degistirenId);
    }

    private MakineState mevcutState() {
        return MakineState.of(durum);
    }

    private MakineDurumGecmisi durumDegistir(MakineDurumu yeniDurum, Long degistirenId) {
        MakineDurumu oncekiDurum = this.durum;
        this.durum = yeniDurum;
        return new MakineDurumGecmisi(this.id, oncekiDurum, yeniDurum, degistirenId);
    }

    public Long getId() {
        return id;
    }

    public Long getCamasirhaneId() {
        return camasirhaneId;
    }

    public MakineTuru getTur() {
        return tur;
    }

    public String getKod() {
        return kod;
    }

    public MakineDurumu getDurum() {
        return durum;
    }
}
