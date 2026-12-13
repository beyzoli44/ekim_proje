package com.camasirhane.ariza;

import java.util.OptionalLong;

/** SQL 05 ile uygulanacak, çağıran servisin transaction'ına katılan kayıt işlemleri. */
public interface ArizaKayitlari {

    long arizaOlustur(long makineId, long bildirenId, String aciklama);

    /**
     * Açık arızayı kilitleyip bakım prosedürünü çağırır ve makine kimliğini döndürür.
     * Kapanmış arızada boş sonuç döndürür, bulunmayan arızada HTTP 404 üretir.
     */
    OptionalLong bakimKaydet(long arizaId, long gorevliId, String aciklama);
}
