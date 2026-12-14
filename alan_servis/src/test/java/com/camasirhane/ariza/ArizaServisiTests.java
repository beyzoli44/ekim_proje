package com.camasirhane.ariza;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import jakarta.validation.ConstraintViolationException;
import org.junit.jupiter.api.Test;
import org.springframework.aop.support.AopUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.camasirhane.ariza.ArizaServisi.ArizaIstegi;
import com.camasirhane.ariza.ArizaServisi.BakimIstegi;

/**
 * Servisin Spring'e kayıtlı olduğunu ve doğrulama ile oturum kontrolünün
 * veritabanına yazmadan önce çalıştığını gösterir. HTTP akışı ArizaControllerTests içindedir.
 */
@SpringBootTest
@Transactional
class ArizaServisiTests {

    @Autowired
    private ArizaServisi servis;

    @Test
    void servisSpringeKayitliVeProxyIleSarili() {
        // @Transactional ve @Validated yalnızca proxy üzerinden çağrıldığında çalışır.
        assertThat(AopUtils.isAopProxy(servis)).isTrue();
    }

    @Test
    void bosAciklamaliArizaDogrulamadaReddedilir() {
        assertThatThrownBy(() -> servis.arizaAc("Bearer gecersiz", new ArizaIstegi(1L, " ")))
                .isInstanceOf(ConstraintViolationException.class);
    }

    @Test
    void pozitifOlmayanArizaKimligiDogrulamadaReddedilir() {
        assertThatThrownBy(() -> servis.bakimKaydet("Bearer gecersiz", 0, new BakimIstegi("Bakım.")))
                .isInstanceOf(ConstraintViolationException.class);
    }

    @Test
    void gecerliIstekteGecersizOturum401Doner() {
        assertThatThrownBy(() -> servis.arizaAc("Bearer gecersiz", new ArizaIstegi(1L, "Su almıyor.")))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        hata -> assertThat(hata.getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED));
        assertThatThrownBy(() -> servis.bakimKaydet(null, 1, new BakimIstegi("Bakım.")))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        hata -> assertThat(hata.getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED));
    }
}
