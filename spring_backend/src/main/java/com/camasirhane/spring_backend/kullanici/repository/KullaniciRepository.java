package com.camasirhane.spring_backend.kullanici.repository;

import java.util.Optional;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class KullaniciRepository {

  private final JdbcClient jdbc;

  public KullaniciRepository(JdbcClient jdbc) {
    this.jdbc = jdbc;
  }

  public Optional<GirisKaydi> epostayaGoreBul(String eposta) {
    return jdbc.sql(
            """
            select k.id, r.ad as rol, k.sifre_hash,
                   (select min(c.id)
                    from camasirhane c
                    where c.blok_id = o.blok_id) as camasirhane_id
            from kullanici k
            join rol r on r.id = k.rol_id
            left join oda o on o.id = k.oda_id
            where lower(k.eposta) = lower(:eposta)
            """)
        .param("eposta", eposta)
        .query((rs, rowNum) ->
            new GirisKaydi(
                rs.getLong("id"),
                rs.getString("rol"),
                rs.getObject("camasirhane_id", Long.class),
                rs.getString("sifre_hash")))
        .optional();
  }

  public record GirisKaydi(long kullaniciId, String rol, Long camasirhaneId, String sifreHash) {}
}
