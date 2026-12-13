package com.camasirhane.ceza;

import java.time.OffsetDateTime;

/** API'nin döndürdüğü ceza. Alanlar {@code arayuz/api/ceza_rapor.md} ile aynıdır. */
public record CezaCevabi(
        Long id,
        Long kullaniciId,
        Long cezaTuruId,
        String aciklama,
        OffsetDateTime olusturmaZamani) {

    static CezaCevabi from(Ceza ceza) {
        return new CezaCevabi(
                ceza.getId(),
                ceza.getKullaniciId(),
                ceza.getCezaTuruId(),
                ceza.getAciklama(),
                ceza.getOlusturmaZamani());
    }
}
