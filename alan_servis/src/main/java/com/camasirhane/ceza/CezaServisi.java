package com.camasirhane.ceza;

import java.util.List;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

/**
 * Ceza ekleme ve listeleme işlemleri.
 * <p>
 * Yönetici kontrolü burada değil, {@link CezaController} içinde yapılır.
 */
@Service
public class CezaServisi {

    private final CezaRepository cezaRepository;

    public CezaServisi(CezaRepository cezaRepository) {
        this.cezaRepository = cezaRepository;
    }

    @Transactional
    public CezaCevabi ekle(Long kullaniciId, Long cezaTuruId, String aciklama) {
        try {
            return CezaCevabi.from(cezaRepository.saveAndFlush(new Ceza(kullaniciId, cezaTuruId, aciklama)));
        } catch (DataIntegrityViolationException hata) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Öğrenci veya ceza türü bulunamadı.", hata);
        }
    }

    /** En yeni ceza önce gelir. */
    @Transactional(readOnly = true)
    public List<CezaCevabi> listele(Long kullaniciId) {
        return cezaRepository.findByKullaniciIdOrderByIdDesc(kullaniciId).stream()
                .map(CezaCevabi::from)
                .toList();
    }
}
