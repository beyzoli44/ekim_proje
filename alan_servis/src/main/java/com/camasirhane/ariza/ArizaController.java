package com.camasirhane.ariza;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Positive;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.camasirhane.ariza.ArizaServisi.ArizaCevabi;
import com.camasirhane.ariza.ArizaServisi.ArizaIstegi;
import com.camasirhane.ariza.ArizaServisi.BakimIstegi;

/**
 * Arıza bildirme ve bakım kaydetme çağrıları. Örnek istek ve cevaplar: {@code arayuz/api/ariza.md}.
 * <p>
 * Gövde ve yol değişkeni burada doğrulanır, hatalı istek {@code 400} alır ve servise ulaşmaz.
 * Rol kontrolü ({@code 401}/{@code 403}) ve makine durum geçişi {@link ArizaServisi} içindedir.
 */
@RestController
@RequestMapping("/api/arizalar")
public class ArizaController {

    private final ArizaServisi arizaServisi;

    public ArizaController(ArizaServisi arizaServisi) {
        this.arizaServisi = arizaServisi;
    }

    /** Öğrenci arıza bildirir, makine {@code ARIZALI} olur. */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ArizaCevabi bildir(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @Valid @RequestBody ArizaIstegi istek) {
        return arizaServisi.arizaAc(authorization, istek);
    }

    /** Görevli veya yönetici bakım kaydeder, arıza kapanır ve makine {@code BOS} olur. */
    @PostMapping("/{id}/bakim")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void bakimKaydet(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @PathVariable("id") @Positive long arizaId,
            @Valid @RequestBody BakimIstegi istek) {
        arizaServisi.bakimKaydet(authorization, arizaId, istek);
    }
}
