package com.camasirhane.rapor;

import org.springframework.http.HttpHeaders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;

import com.camasirhane.kullanici.KullaniciRolu;
import com.camasirhane.kullanici.OturumServisi;

/** Yalnız yöneticiye açıktır. Örnek cevaplar: {@code arayuz/api/ceza_rapor.md}. */
@RestController
public class RaporController {

    private final RaporFacade raporFacade;
    private final OturumServisi oturumServisi;

    public RaporController(RaporFacade raporFacade, OturumServisi oturumServisi) {
        this.raporFacade = raporFacade;
        this.oturumServisi = oturumServisi;
    }

    @GetMapping("/api/raporlar/ozet")
    public RaporOzeti ozet(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization) {
        oturumServisi.kimlikGetir(authorization).rolDogrula(KullaniciRolu.YONETICI);
        return raporFacade.ozetGetir();
    }
}
