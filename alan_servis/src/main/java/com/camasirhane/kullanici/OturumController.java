package com.camasirhane.kullanici;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/oturum")
public class OturumController {

    private final OturumServisi oturumlar;

    public OturumController(OturumServisi oturumlar) {
        this.oturumlar = oturumlar;
    }

    @PostMapping
    public ResponseEntity<OturumCevabi> girisYap(@Valid @RequestBody GirisIstegi istek) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                .body(oturumlar.girisYap(istek.eposta(), istek.sifre()));
    }

    public record GirisIstegi(
            @NotBlank @Email @Size(max = 254) String eposta,
            @NotNull @Size(max = 1024) String sifre) {
    }
}
