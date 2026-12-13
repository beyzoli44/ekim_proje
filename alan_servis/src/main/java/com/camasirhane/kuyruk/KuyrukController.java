package com.camasirhane.kuyruk;

import java.util.List;
import java.util.Map;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.camasirhane.kullanici.KullaniciRolu;
import com.camasirhane.kullanici.OturumKimligi;
import com.camasirhane.kullanici.OturumServisi;

/** Örnek istek ve cevaplar: {@code arayuz/api/kuyruk_bildirim.md}. */
@RestController
@RequestMapping("/api")
public class KuyrukController {

    private final KuyrukServisi kuyrukServisi;
    private final OturumServisi oturumServisi;

    public KuyrukController(KuyrukServisi kuyrukServisi, OturumServisi oturumServisi) {
        this.kuyrukServisi = kuyrukServisi;
        this.oturumServisi = oturumServisi;
    }

    @PostMapping("/kuyruk")
    @ResponseStatus(HttpStatus.CREATED)
    public BeklemeKaydiCevabi katil(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @Valid @RequestBody KatilmaIstegi istek) {
        return kuyrukServisi.katil(ogrenciKimligi(authorization), istek.slotId());
    }

    @GetMapping("/kuyrugum")
    public List<BeklemeKaydiCevabi> kuyrugum(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization) {
        return kuyrukServisi.kuyrugum(ogrenciKimligi(authorization));
    }

    @DeleteMapping("/kuyruk/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void ayril(
            @RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization,
            @PathVariable("id") long id) {
        kuyrukServisi.ayril(ogrenciKimligi(authorization), id);
    }

    @ExceptionHandler(ZatenKuyruktaException.class)
    @ResponseStatus(HttpStatus.CONFLICT)
    public Map<String, String> zatenKuyrukta() {
        return Map.of("kod", ZatenKuyruktaException.KOD);
    }

    private long ogrenciKimligi(String authorization) {
        OturumKimligi kimlik = oturumServisi.kimlikGetir(authorization);
        kimlik.rolDogrula(KullaniciRolu.OGRENCI);
        return kimlik.kullaniciId();
    }

    public record KatilmaIstegi(@NotNull Long slotId) {
    }
}
