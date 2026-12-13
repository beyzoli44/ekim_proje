package com.camasirhane.rapor;

import org.springframework.stereotype.Service;

/** Yönetici raporunda kullanılan üç sorguyu bir çağrıda birleştirir. */
@Service
public class RaporFacade {

    private final RaporSorgulari raporSorgulari;

    public RaporFacade(RaporSorgulari raporSorgulari) {
        this.raporSorgulari = raporSorgulari;
    }

    public RaporOzeti ozetGetir() {
        return new RaporOzeti(
                raporSorgulari.makineRezervasyonSayilari(),
                raporSorgulari.acikArizaSayisi(),
                raporSorgulari.toplamCezaSayisi());
    }
}
