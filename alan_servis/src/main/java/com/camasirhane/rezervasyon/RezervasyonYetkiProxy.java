package com.camasirhane.rezervasyon;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

/** İptal komutuna erişimi rezervasyon sahibiyle sınırlar. */
public final class RezervasyonYetkiProxy implements RezervasyonCommand<Void> {

    private final RezervasyonIptalCommand iptalCommand;
    private final RezervasyonSahibiSorgusu sahipSorgusu;

    public RezervasyonYetkiProxy(RezervasyonIptalCommand iptalCommand, RezervasyonSahibiSorgusu sahipSorgusu) {
        this.iptalCommand = iptalCommand;
        this.sahipSorgusu = sahipSorgusu;
    }

    @Override
    public Void calistir() {
        long sahipId = sahipSorgusu.sahipIdGetir(iptalCommand.rezervasyonId());
        if (iptalCommand.kullaniciId() != sahipId) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Yalnızca rezervasyon sahibi iptal edebilir.");
        }

        return iptalCommand.calistir();
    }
}
