package com.camasirhane.rapor;

import java.util.List;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import com.camasirhane.rapor.RaporOzeti.MakineRezervasyonSayisi;

/**
 * Yönetici raporunun okuduğu sorgular. {@code RaporFacade} bu metotları çağırır.
 */
@Repository
public class RaporSorgulari {

    private final JdbcClient jdbcClient;

    public RaporSorgulari(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    /** Aktif rezervasyonu olmayan makine de sıfırla listede yer alır. */
    public List<MakineRezervasyonSayisi> makineRezervasyonSayilari() {
        return jdbcClient.sql("""
                select makine_id, aktif_rezervasyon_sayisi
                from makine_rezervasyon_ozeti
                order by makine_id""")
                .query((satir, sira) -> new MakineRezervasyonSayisi(
                        satir.getLong("makine_id"),
                        satir.getLong("aktif_rezervasyon_sayisi")))
                .list();
    }

    public long acikArizaSayisi() {
        return jdbcClient.sql("select count(*) from ariza where durum = 'ACIK'").query(Long.class).single();
    }

    public long toplamCezaSayisi() {
        return jdbcClient.sql("select count(*) from ceza").query(Long.class).single();
    }
}
