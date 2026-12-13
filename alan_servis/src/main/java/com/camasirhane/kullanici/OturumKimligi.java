package com.camasirhane.kullanici;

import java.util.Arrays;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

public record OturumKimligi(long kullaniciId, KullaniciRolu rol, Long camasirhaneId) {

    public void rolDogrula(KullaniciRolu... izinliRoller) {
        if (!Arrays.asList(izinliRoller).contains(rol)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN);
        }
    }
}
