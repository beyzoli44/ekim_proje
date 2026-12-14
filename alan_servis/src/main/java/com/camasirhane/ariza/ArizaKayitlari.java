package com.camasirhane.ariza;

import java.util.OptionalLong;

/** SQL 05 tablolarıyla çalışan, çağıran servisin transaction'ına katılan kayıt işlemleri. */
public interface ArizaKayitlari {

    /**
     * Makine satırını transaction sonuna kadar kilitler. Aynı makine için eşzamanlı arıza
     * bildirimleri sıraya girer; sonraki istek makinenin güncel durumunu görür.
     * Bulunmayan makinede HTTP 404 üretir.
     */
    void makineyiKilitle(long makineId);

    long arizaOlustur(long makineId, long bildirenId, String aciklama);

    /**
     * Açık arızayı kilitleyip bakım prosedürünü çağırır ve makine kimliğini döndürür.
     * Kapanmış arızada boş sonuç döndürür, bulunmayan arızada HTTP 404 üretir.
     */
    OptionalLong bakimKaydet(long arizaId, long gorevliId, String aciklama);
}
