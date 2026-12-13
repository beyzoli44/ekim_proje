package com.camasirhane.ceza;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.camasirhane.kullanici.KullaniciRolu;
import com.camasirhane.kullanici.OturumServisi;

/** Yalnız yöneticiye açıktır. Örnek istek ve cevaplar: {@code arayuz/api/ceza_rapor.md}. */
@RestController
@RequestMapping("/api/cezalar")
public class CezaController {

    private final CezaServisi cezaServisi;
    private final OturumServisi oturumServisi;

    public CezaController(CezaServisi cezaServisi, OturumServisi oturumServisi) {
        this.cezaServisi = cezaServisi;
        this.oturumServisi = oturumServisi;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CezaCevabi ekle(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @Valid @RequestBody CezaIstegi istek) {
        yoneticiDogrula(authorization);
        return cezaServisi.ekle(istek.kullaniciId(), istek.cezaTuruId(), istek.aciklama());
    }

    @GetMapping
    public List<CezaCevabi> listele(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @RequestParam("kullaniciId") Long kullaniciId) {
        yoneticiDogrula(authorization);
        return cezaServisi.listele(kullaniciId);
    }

    private void yoneticiDogrula(String authorization) {
        oturumServisi.kimlikGetir(authorization).rolDogrula(KullaniciRolu.YONETICI);
    }

    public record CezaIstegi(
            @NotNull Long kullaniciId,
            @NotNull Long cezaTuruId,
            @NotBlank String aciklama) {
    }
}
