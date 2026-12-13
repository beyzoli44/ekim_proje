package com.camasirhane.rezervasyon;

import java.time.OffsetDateTime;

/** Başarıyla oluşturulan rezervasyonun API alanları. */
public record RezervasyonCevabi(
        long id,
        long slotId,
        long makineId,
        OffsetDateTime baslangic,
        OffsetDateTime bitis,
        String durum) {
}
