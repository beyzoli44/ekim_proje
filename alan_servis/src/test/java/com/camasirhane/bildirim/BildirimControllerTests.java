package com.camasirhane.bildirim;

import static org.hamcrest.Matchers.contains;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

/**
 * Yerel PostgreSQL'de SQL 01–05'in ve ornek_ortak_veri.sql'in kurulu olmasını ister.
 * Her test kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class BildirimControllerTests {

    private static final long OGRENCI_A = 101;
    private static final long OGRENCI_B = 102;

    @Autowired
    private MockMvc mvc;

    @Autowired
    private JdbcTemplate jdbc;

    private long slotId;
    private long bildirimTuruId;
    private String bToken;

    @BeforeEach
    void hazirla() throws Exception {
        jdbc.update("delete from bildirim where kullanici_id in (?, ?)", OGRENCI_A, OGRENCI_B);
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('BILDIRIM-TEST', 8, 60, 60) returning id""", Long.class);
        Long makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, 'BILDIRIM-TEST') returning id""", Long.class, turId);
        slotId = jdbc.queryForObject("""
                insert into slot (makine_id, baslangic, bitis)
                values (?, now(), now() + interval '1 hour') returning id""", Long.class, makineId);
        bildirimTuruId = jdbc.queryForObject("""
                insert into bildirim_turu (kod, ad)
                values ('BILDIRIM-TEST', 'Test') returning id""", Long.class);
        bToken = girisYap("ogrenci.b@example.com", "DemoOgrenciB2026!");
    }

    @Test
    void ogrenciYalnizKendiBildiriminiGorur() throws Exception {
        bildirimEkle(OGRENCI_A, slotId, "A için", "2026-12-14T09:00:00+03:00");
        long id = bildirimEkle(OGRENCI_B, slotId, "B için", "2026-12-14T09:15:00+03:00");

        bildirimlerim(bToken).andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].length()").value(4))
                .andExpect(jsonPath("$[0].id").value(id))
                .andExpect(jsonPath("$[0].slotId").value(slotId))
                .andExpect(jsonPath("$[0].mesaj").value("B için"))
                .andExpect(jsonPath("$[0].olusturmaZamani").value("2026-12-14T06:15:00Z"));
    }

    @Test
    void enYeniBildirimOnceGelir() throws Exception {
        bildirimEkle(OGRENCI_B, slotId, "Yeni", "2026-12-14T10:00:00+03:00");
        bildirimEkle(OGRENCI_B, null, "Eski", "2026-12-14T09:00:00+03:00");

        bildirimlerim(bToken).andExpect(status().isOk())
                .andExpect(jsonPath("$[*].mesaj").value(contains("Yeni", "Eski")))
                .andExpect(jsonPath("$[1].slotId").isEmpty());
    }

    @Test
    void bildirimYoksaBosListeDoner() throws Exception {
        bildirimlerim(bToken).andExpect(status().isOk()).andExpect(content().json("[]"));
    }

    @Test
    void oturumsuzIstek401Doner() throws Exception {
        mvc.perform(get("/api/bildirimlerim")).andExpect(status().isUnauthorized());
    }

    @Test
    void yonetici403Alir() throws Exception {
        bildirimlerim(girisYap("yonetici@example.com", "DemoYonetici2026!")).andExpect(status().isForbidden());
    }

    private ResultActions bildirimlerim(String token) throws Exception {
        return mvc.perform(get("/api/bildirimlerim").header(HttpHeaders.AUTHORIZATION, token));
    }

    private long bildirimEkle(long kullaniciId, Long slot, String mesaj, String zaman) {
        return jdbc.queryForObject("""
                insert into bildirim (kullanici_id, slot_id, bildirim_turu_id, mesaj, olusturma_zamani)
                values (?, ?, ?, ?, ?::timestamptz) returning id""",
                Long.class, kullaniciId, slot, bildirimTuruId, mesaj, zaman);
    }

    private String girisYap(String eposta, String sifre) throws Exception {
        String cevap = mvc.perform(post("/api/oturum").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"eposta\":\"" + eposta + "\",\"sifre\":\"" + sifre + "\"}"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.<String>read(cevap, "$.token");
    }
}
