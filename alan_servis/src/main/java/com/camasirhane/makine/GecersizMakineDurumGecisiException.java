package com.camasirhane.makine;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

/** Makinenin mevcut durumundan istenen hedef duruma geçilemediğinde fırlatılır. */
public class GecersizMakineDurumGecisiException extends ResponseStatusException {

    private final MakineDurumu mevcutDurum;
    private final MakineDurumu hedefDurum;

    public GecersizMakineDurumGecisiException(MakineDurumu mevcutDurum, MakineDurumu hedefDurum) {
        super(HttpStatus.CONFLICT, "Geçersiz makine durum geçişi: " + mevcutDurum + " -> " + hedefDurum);
        this.mevcutDurum = mevcutDurum;
        this.hedefDurum = hedefDurum;
    }

    public MakineDurumu getMevcutDurum() {
        return mevcutDurum;
    }

    public MakineDurumu getHedefDurum() {
        return hedefDurum;
    }
}
