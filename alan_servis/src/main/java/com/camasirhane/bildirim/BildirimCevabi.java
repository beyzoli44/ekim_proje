package com.camasirhane.bildirim;

import java.time.OffsetDateTime;

/**
 * API'nin döndürdüğü bildirim. Alanlar {@code arayuz/api/kuyruk_bildirim.md} ile aynıdır.
 *
 * @param slotId bildirimin slotu silinmişse {@code null}
 */
public record BildirimCevabi(long id, Long slotId, String mesaj, OffsetDateTime olusturmaZamani) {
}
