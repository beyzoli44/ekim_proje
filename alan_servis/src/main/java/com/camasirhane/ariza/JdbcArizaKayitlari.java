package com.camasirhane.ariza;

import java.util.OptionalLong;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import org.springframework.web.server.ResponseStatusException;

/**
 * {@link ArizaKayitlari} arayüzünün SQL 05 tablolarıyla çalışan uygulaması.
 * Metotlar kendi transaction'ını açmaz, çağıran servisin transaction'ına katılır.
 */
@Repository
class JdbcArizaKayitlari implements ArizaKayitlari {

    /** {@code ariza.baslik} sütununun uzunluğu: {@code varchar(150)}. */
    static final int BASLIK_UZUNLUGU = 150;

    private final JdbcClient jdbc;

    JdbcArizaKayitlari(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void makineyiKilitle(long makineId) {
        boolean bulundu = jdbc.sql("select id from makine where id = :makineId for update")
                .param("makineId", makineId)
                .query(Long.class)
                .optional()
                .isPresent();
        if (!bulundu) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Makine bulunamadı.");
        }
    }

    @Override
    public long arizaOlustur(long makineId, long bildirenId, String aciklama) {
        return jdbc.sql("""
                insert into ariza (makine_id, bildiren_kullanici_id, baslik, aciklama)
                values (:makineId, :bildirenId, :baslik, :aciklama)
                returning id""")
                .param("makineId", makineId)
                .param("bildirenId", bildirenId)
                .param("baslik", baslikUret(aciklama))
                .param("aciklama", aciklama)
                .query(Long.class)
                .single();
    }

    @Override
    public OptionalLong bakimKaydet(long arizaId, long gorevliId, String aciklama) {
        // Satır kilitlenir: aynı arıza için eşzamanlı ikinci bakım isteği bu noktada bekler.
        // Prosedür olmayan arızada hata fırlattığı için varlık kontrolü 404 üretmek üzere burada yapılır.
        ArizaDurumu ariza = jdbc.sql("select makine_id, durum from ariza where id = :arizaId for update")
                .param("arizaId", arizaId)
                .query((rs, satir) -> new ArizaDurumu(rs.getLong("makine_id"), rs.getString("durum")))
                .optional()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Arıza bulunamadı."));

        if (!"ACIK".equals(ariza.durum())) {
            // Kapanmış arıza: ikinci bakım kaydı açılmaz, makine durumuna dokunulmaz.
            return OptionalLong.empty();
        }

        jdbc.sql("call bakim_kaydet(:arizaId, :gorevliId, :aciklama)")
                .param("arizaId", arizaId)
                .param("gorevliId", gorevliId)
                .param("aciklama", aciklama)
                .update();
        return OptionalLong.of(ariza.makineId());
    }

    /**
     * API başlık almadığı için başlık açıklamadan üretilir: baştaki ve sondaki boşluklar atılır,
     * sütuna sığmayan kısım kesilir. Kesim karakter (code point) sınırında yapılır.
     */
    static String baslikUret(String aciklama) {
        String temiz = aciklama.strip();
        if (temiz.codePointCount(0, temiz.length()) <= BASLIK_UZUNLUGU) {
            return temiz;
        }
        return temiz.substring(0, temiz.offsetByCodePoints(0, BASLIK_UZUNLUGU)).strip();
    }

    private record ArizaDurumu(long makineId, String durum) {
    }
}
