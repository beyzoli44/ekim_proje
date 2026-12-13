package com.camasirhane.bildirim;

import java.time.OffsetDateTime;
import java.util.List;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/** Öğrencinin bildirimlerini okur. */
@Repository
public class BildirimSorgulari {

    private final JdbcClient jdbcClient;

    public BildirimSorgulari(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    /** En yeni bildirim önce gelir. */
    public List<BildirimCevabi> bildirimleriGetir(long kullaniciId) {
        return jdbcClient.sql("""
                select id, slot_id, mesaj, olusturma_zamani
                from bildirim
                where kullanici_id = :kullaniciId
                order by olusturma_zamani desc, id desc""")
                .param("kullaniciId", kullaniciId)
                .query((satir, sira) -> new BildirimCevabi(
                        satir.getLong("id"),
                        satir.getObject("slot_id", Long.class),
                        satir.getString("mesaj"),
                        satir.getObject("olusturma_zamani", OffsetDateTime.class)))
                .list();
    }
}
