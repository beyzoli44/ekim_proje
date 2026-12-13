package com.camasirhane.makine;

import java.math.BigDecimal;

/** Çamaşır makinesi türü için varsayılan özellikler. */
public final class CamasirMakinesi implements MakineTipi {

    @Override
    public String ad() {
        return "CAMASIR";
    }

    @Override
    public BigDecimal kapasiteKg() {
        return new BigDecimal("8.0");
    }

    @Override
    public int varsayilanSureDk() {
        return 45;
    }

    @Override
    public int slotSuresiDk() {
        return 60;
    }

    @Override
    public BigDecimal ucret() {
        return BigDecimal.ZERO;
    }
}
