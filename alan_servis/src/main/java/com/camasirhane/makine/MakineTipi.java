package com.camasirhane.makine;

import java.math.BigDecimal;

/** Factory Method desenindeki ortak makine tipi ürünü. */
public interface MakineTipi {

    String ad();

    BigDecimal kapasiteKg();

    int varsayilanSureDk();

    int slotSuresiDk();

    BigDecimal ucret();

    default MakineTuru turEntityOlustur() {
        return new MakineTuru(ad(), kapasiteKg(), varsayilanSureDk(), slotSuresiDk(), ucret());
    }
}
