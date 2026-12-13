package com.camasirhane.makine;

import java.math.BigDecimal;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "makine_turu")
public class MakineTuru {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 40)
    private String ad;

    @Column(name = "kapasite_kg", nullable = false, precision = 4, scale = 1)
    private BigDecimal kapasiteKg;

    @Column(name = "varsayilan_sure_dk", nullable = false)
    private int varsayilanSureDk;

    @Column(name = "slot_suresi_dk", nullable = false)
    private int slotSuresiDk;

    @Column(nullable = false, precision = 8, scale = 2)
    private BigDecimal ucret;

    protected MakineTuru() {
    }

    public MakineTuru(
            String ad,
            BigDecimal kapasiteKg,
            int varsayilanSureDk,
            int slotSuresiDk,
            BigDecimal ucret) {
        this.ad = ad;
        this.kapasiteKg = kapasiteKg;
        this.varsayilanSureDk = varsayilanSureDk;
        this.slotSuresiDk = slotSuresiDk;
        this.ucret = ucret;
    }

    public Long getId() {
        return id;
    }

    public String getAd() {
        return ad;
    }

    public BigDecimal getKapasiteKg() {
        return kapasiteKg;
    }

    public int getVarsayilanSureDk() {
        return varsayilanSureDk;
    }

    public int getSlotSuresiDk() {
        return slotSuresiDk;
    }

    public BigDecimal getUcret() {
        return ucret;
    }
}
