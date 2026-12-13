package com.camasirhane.rezervasyon;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import com.camasirhane.kullanici.KullaniciRolu;
import com.camasirhane.kullanici.OturumServisi;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class RezervasyonController {
    private final RezervasyonServisi servis;
    private final OturumServisi oturumlar;

    public RezervasyonController(RezervasyonServisi servis, OturumServisi oturumlar) {
        this.servis = servis;
        this.oturumlar = oturumlar;
    }

    public record OlusturmaIstegi(@NotNull @Positive Long slotId) { }

    @GetMapping("/makineler/{makineId}/slotlar")
    public List<RezervasyonServisi.SlotCevabi> bosSlotlar(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @PathVariable @Positive long makineId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate tarih) {
        ogrenci(authorization);
        return servis.bosSlotlar(makineId, tarih);
    }

    @PostMapping("/rezervasyonlar")
    @ResponseStatus(HttpStatus.CREATED)
    public RezervasyonCevabi olustur(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @Valid @RequestBody OlusturmaIstegi istek) {
        return new RezervasyonOlusturCommand(servis, ogrenci(authorization), istek.slotId()).calistir();
    }

    @GetMapping("/rezervasyonlarim")
    public List<RezervasyonCevabi> rezervasyonlarim(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization) {
        return servis.rezervasyonlarim(ogrenci(authorization));
    }

    @DeleteMapping("/rezervasyonlar/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void iptal(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @PathVariable @Positive long id) {
        var komut = new RezervasyonIptalCommand(servis, ogrenci(authorization), id);
        new RezervasyonYetkiProxy(komut, servis).calistir();
    }

    @ExceptionHandler(RezervasyonCakismasi.class)
    @ResponseStatus(HttpStatus.CONFLICT)
    public Map<String, String> cakisma(RezervasyonCakismasi hata) {
        return Map.of("kod", hata.kod());
    }

    private long ogrenci(String authorization) {
        var kimlik = oturumlar.kimlikGetir(authorization);
        kimlik.rolDogrula(KullaniciRolu.OGRENCI);
        return kimlik.kullaniciId();
    }
}
