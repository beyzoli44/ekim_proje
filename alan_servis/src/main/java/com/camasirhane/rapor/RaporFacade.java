package com.camasirhane.rapor;

import java.util.function.LongSupplier;

/** Yönetici raporunda kullanılan üç sorguyu bir çağrıda birleştirir. */
public class RaporFacade {

    private final RaporSorgulari raporSorgulari;
    private final LongSupplier acikArizaSayisi;

    public RaporFacade(RaporSorgulari raporSorgulari, LongSupplier acikArizaSayisi) {
        this.raporSorgulari = raporSorgulari;
        this.acikArizaSayisi = acikArizaSayisi;
    }

    public RaporOzeti ozetGetir() {
        return new RaporOzeti(
                raporSorgulari.makineRezervasyonSayilari(),
                acikArizaSayisi.getAsLong(),
                raporSorgulari.toplamCezaSayisi());
    }
}
