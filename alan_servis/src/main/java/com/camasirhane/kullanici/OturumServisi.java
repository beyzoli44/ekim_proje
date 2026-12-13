package com.camasirhane.kullanici;

import java.security.SecureRandom;
import java.time.Duration;
import java.util.Base64;
import java.util.regex.Pattern;

import com.github.benmanes.caffeine.cache.Cache;
import com.github.benmanes.caffeine.cache.Caffeine;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.Pbkdf2PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class OturumServisi {

    private static final Pattern PAROLA_OZETI = Pattern.compile("[0-9a-f]{96}");
    private static final String BEARER = "Bearer ";

    private final KullaniciSorgusu kullanicilar;
    private final Pbkdf2PasswordEncoder parolalar = Pbkdf2PasswordEncoder.defaultsForSpringSecurity_v5_8();
    private final String bosParolaOzeti = parolalar.encode("");
    private final SecureRandom rastgele = new SecureRandom();
    private final Cache<String, OturumKimligi> oturumlar = Caffeine.newBuilder()
            .expireAfterWrite(Duration.ofHours(8))
            .maximumSize(10_000)
            .build();

    OturumServisi(KullaniciSorgusu kullanicilar) {
        this.kullanicilar = kullanicilar;
    }

    OturumCevabi girisYap(String eposta, String sifre) {
        var kayit = kullanicilar.epostayaGoreBul(eposta.strip());
        var ozet = kayit.map(KullaniciSorgusu.GirisKaydi::sifreHash)
                .filter(hash -> PAROLA_OZETI.matcher(hash).matches());
        // Kullanılabilir özet olmadığında da parola doğrulaması aynı maliyetle çalışır.
        boolean parolaDogru = parolalar.matches(sifre, ozet.orElse(bosParolaOzeti));
        if (!parolaDogru || ozet.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
        }

        var kullanici = kayit.orElseThrow();
        var kimlik = new OturumKimligi(kullanici.kullaniciId(), KullaniciRolu.valueOf(kullanici.rol()),
                kullanici.camasirhaneId());
        byte[] tokenVerisi = new byte[32];
        rastgele.nextBytes(tokenVerisi);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(tokenVerisi);
        oturumlar.put(token, kimlik);
        return new OturumCevabi(token, kimlik.kullaniciId(), kimlik.rol(), kimlik.camasirhaneId());
    }

    public OturumKimligi kimlikGetir(String authorization) {
        if (authorization != null && authorization.regionMatches(true, 0, BEARER, 0, BEARER.length())) {
            OturumKimligi kimlik = oturumlar.getIfPresent(authorization.substring(BEARER.length()));
            if (kimlik != null) {
                return kimlik;
            }
        }
        throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
    }
}
