package com.camasirhane.spring_backend.kullanici.service;

import com.camasirhane.spring_backend.kullanici.dto.OturumCevabi;
import com.camasirhane.spring_backend.kullanici.repository.KullaniciRepository;
import com.camasirhane.spring_backend.kullanici.repository.KullaniciRepository.GirisKaydi;
import com.github.benmanes.caffeine.cache.Cache;
import com.github.benmanes.caffeine.cache.Caffeine;
import java.security.SecureRandom;
import java.time.Duration;
import java.util.Base64;
import java.util.regex.Pattern;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.Pbkdf2PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class OturumService {

  private static final Pattern PAROLA_OZETI = Pattern.compile("[0-9a-f]{96}");

  private final KullaniciRepository kullanicilar;
  private final Pbkdf2PasswordEncoder parolalar =
      Pbkdf2PasswordEncoder.defaultsForSpringSecurity_v5_8();
  private final String yedekParolaOzeti = parolalar.encode("");
  private final SecureRandom rastgele = new SecureRandom();
  private final Cache<String, OturumKimligi> oturumlar =
      Caffeine.newBuilder().expireAfterWrite(Duration.ofHours(8)).maximumSize(10_000).build();

  public OturumService(KullaniciRepository kullanicilar) {
    this.kullanicilar = kullanicilar;
  }

  public OturumCevabi girisYap(String eposta, String sifre) {
    var kayit = kullanicilar.epostayaGoreBul(eposta.strip());
    var parolaOzeti =
        kayit.map(GirisKaydi::sifreHash).filter(ozet -> PAROLA_OZETI.matcher(ozet).matches());

    boolean parolaDogru = parolalar.matches(sifre, parolaOzeti.orElse(yedekParolaOzeti));
    if (!parolaDogru || parolaOzeti.isEmpty()) {
      throw new ResponseStatusException(HttpStatus.UNAUTHORIZED);
    }

    GirisKaydi kullanici = kayit.orElseThrow();
    var kimlik =
        new OturumKimligi(kullanici.kullaniciId(), kullanici.rol(), kullanici.camasirhaneId());

    byte[] tokenVerisi = new byte[32];
    rastgele.nextBytes(tokenVerisi);
    String token = Base64.getUrlEncoder().withoutPadding().encodeToString(tokenVerisi);
    oturumlar.put(token, kimlik);

    return new OturumCevabi(token, kimlik.kullaniciId(), kimlik.rol(), kimlik.camasirhaneId());
  }

  private record OturumKimligi(long kullaniciId, String rol, Long camasirhaneId) {}
}
