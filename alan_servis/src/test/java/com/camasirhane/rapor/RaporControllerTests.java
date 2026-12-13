package com.camasirhane.rapor;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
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
class RaporControllerTests {

    @Autowired
    private MockMvc mvc;

    @Autowired
    private JdbcTemplate jdbc;

    @Test
    void yoneticiUcAlaniGorur() throws Exception {
        long oncekiAriza = jdbc.queryForObject("select count(*) from ariza where durum = 'ACIK'", Long.class);
        long oncekiCeza = jdbc.queryForObject("select count(*) from ceza", Long.class);
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('RAPOR-API-TEST', 8, 60, 60) returning id""", Long.class);
        long doluMakine = makineEkle(turId, "RAPOR-API-1");
        long bosMakine = makineEkle(turId, "RAPOR-API-2");
        Long slotId = jdbc.queryForObject("""
                insert into slot (makine_id, baslangic, bitis)
                values (?, now(), now() + interval '1 hour') returning id""", Long.class, doluMakine);
        jdbc.update("insert into rezervasyon (slot_id, kullanici_id, durum) values (?, 101, 'AKTIF')", slotId);
        jdbc.update("""
                insert into ariza (makine_id, bildiren_kullanici_id, baslik, aciklama)
                values (?, 101, 'Test', 'Test'), (?, 101, 'Test', 'Test')""", bosMakine, bosMakine);
        Long cezaTuruId = jdbc.queryForObject(
                "insert into ceza_turu (ad) values ('Rapor API testi') returning id", Long.class);
        jdbc.update("insert into ceza (kullanici_id, ceza_turu_id, aciklama) values (101, ?, 'Test')", cezaTuruId);

        ozet(girisYap("yonetici@example.com", "DemoYonetici2026!"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(3))
                .andExpect(jsonPath(aktifSayi(doluMakine)).value(1))
                .andExpect(jsonPath(aktifSayi(bosMakine)).value(0))
                .andExpect(jsonPath("$.acikArizaSayisi").value(oncekiAriza + 2))
                .andExpect(jsonPath("$.toplamCezaSayisi").value(oncekiCeza + 1));
    }

    @Test
    void ogrenci403Alir() throws Exception {
        ozet(girisYap("ogrenci.a@example.com", "DemoOgrenciA2026!")).andExpect(status().isForbidden());
    }

    @Test
    void oturumsuzIstek401Doner() throws Exception {
        mvc.perform(get("/api/raporlar/ozet")).andExpect(status().isUnauthorized());
    }

    private static String aktifSayi(long makineId) {
        return "$.makineRezervasyonSayilari[?(@.makineId == " + makineId + ")].aktifRezervasyonSayisi";
    }

    private ResultActions ozet(String token) throws Exception {
        return mvc.perform(get("/api/raporlar/ozet").header(HttpHeaders.AUTHORIZATION, token));
    }

    private long makineEkle(Long turId, String kod) {
        return jdbc.queryForObject(
                "insert into makine (camasirhane_id, makine_turu_id, kod) values (1, ?, ?) returning id",
                Long.class, turId, kod);
    }

    private String girisYap(String eposta, String sifre) throws Exception {
        String cevap = mvc.perform(post("/api/oturum").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"eposta\":\"" + eposta + "\",\"sifre\":\"" + sifre + "\"}"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.<String>read(cevap, "$.token");
    }
}
