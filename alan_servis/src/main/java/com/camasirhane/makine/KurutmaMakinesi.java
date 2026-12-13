package com.camasirhane.makine;

import java.math.BigDecimal;

/** Kurutma makinesi türü için varsayılan özellikler. */
public final class KurutmaMakinesi implements MakineTipi {

    @Override
    public String ad() {
        return "KURUTMA";
    }

    @Override
    public BigDecimal kapasiteKg() {
        return new BigDecimal("7.0");
    }

    @Override
    public int varsayilanSureDk() {
        return 50;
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
