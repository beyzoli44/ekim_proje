package com.camasirhane.bildirim;

import java.util.List;

import org.springframework.http.HttpHeaders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;

import com.camasirhane.kullanici.KullaniciRolu;
import com.camasirhane.kullanici.OturumKimligi;
import com.camasirhane.kullanici.OturumServisi;

/** Örnek cevaplar: {@code arayuz/api/kuyruk_bildirim.md}. */
@RestController
public class BildirimController {

    private final BildirimSorgulari bildirimSorgulari;
    private final OturumServisi oturumServisi;

    public BildirimController(BildirimSorgulari bildirimSorgulari, OturumServisi oturumServisi) {
        this.bildirimSorgulari = bildirimSorgulari;
        this.oturumServisi = oturumServisi;
    }

    @GetMapping("/api/bildirimlerim")
    public List<BildirimCevabi> bildirimlerim(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization) {
        OturumKimligi kimlik = oturumServisi.kimlikGetir(authorization);
        kimlik.rolDogrula(KullaniciRolu.OGRENCI);
        return bildirimSorgulari.bildirimleriGetir(kimlik.kullaniciId());
    }
}
