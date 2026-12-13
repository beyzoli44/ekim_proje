package com.camasirhane.ceza;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Ceza ekleme ve listeleme işlemleri.
 * <p>
 * Yönetici kontrolü burada yapılmaz. Controller, oturum kodu (10. adım) birleşince
 * rol kontrolüyle birlikte eklenecektir.
 */
@Service
public class CezaServisi {

    private final CezaRepository cezaRepository;

    public CezaServisi(CezaRepository cezaRepository) {
        this.cezaRepository = cezaRepository;
    }

    @Transactional
    public CezaCevabi ekle(Long kullaniciId, Long cezaTuruId, String aciklama) {
        return CezaCevabi.from(cezaRepository.save(new Ceza(kullaniciId, cezaTuruId, aciklama)));
    }

    /** En yeni ceza önce gelir. */
    @Transactional(readOnly = true)
    public List<CezaCevabi> listele(Long kullaniciId) {
        return cezaRepository.findByKullaniciIdOrderByIdDesc(kullaniciId).stream()
                .map(CezaCevabi::from)
                .toList();
    }
}
