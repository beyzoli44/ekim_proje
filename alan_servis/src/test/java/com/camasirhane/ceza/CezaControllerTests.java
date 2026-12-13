package com.camasirhane.ceza;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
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
 * Yerel PostgreSQL'de SQL 01–04'ün ve ornek_ortak_veri.sql'in kurulu olmasını ister.
 * Her test kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class CezaControllerTests {

    @Autowired
    private MockMvc mvc;

    @Autowired
    private JdbcTemplate jdbc;

    private Long cezaTuruId;
    private String yoneticiToken;
    private String ogrenciToken;

    @BeforeEach
    void hazirla() throws Exception {
        cezaTuruId = jdbc.queryForObject(
                "insert into ceza_turu (ad) values ('Test ceza türü') returning id", Long.class);
        yoneticiToken = girisYap("yonetici@example.com", "DemoYonetici2026!");
        ogrenciToken = girisYap("ogrenci.a@example.com", "DemoOgrenciA2026!");
    }

    @Test
    void yoneticiCezaEklerVeYalnizIlgiliOgrencininListesindeGorur() throws Exception {
        String cevap = ekle(yoneticiToken, 101, cezaTuruId, "Gelmedi.")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.kullaniciId").value(101))
                .andExpect(jsonPath("$.cezaTuruId").value(cezaTuruId))
                .andExpect(jsonPath("$.aciklama").value("Gelmedi."))
                .andExpect(jsonPath("$.olusturmaZamani").isString())
                .andReturn().getResponse().getContentAsString();
        Number cezaId = JsonPath.read(cevap, "$.id");

        listele(yoneticiToken, 101).andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").value(cezaId));
        listele(yoneticiToken, 102).andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.id == " + cezaId + ")]").isEmpty());
    }

    @Test
    void ogrenciYoneticiCagrilarinaErisemez() throws Exception {
        ekle(ogrenciToken, 101, cezaTuruId, "Gelmedi.").andExpect(status().isForbidden());
        listele(ogrenciToken, 101).andExpect(status().isForbidden());
    }

    @Test
    void oturumsuzIstek401Doner() throws Exception {
        ekle("Bearer gecersiz", 101, cezaTuruId, "Gelmedi.").andExpect(status().isUnauthorized());
        mvc.perform(get("/api/cezalar").param("kullaniciId", "101")).andExpect(status().isUnauthorized());
    }

    @Test
    void bosAciklama400Doner() throws Exception {
        ekle(yoneticiToken, 101, cezaTuruId, " ").andExpect(status().isBadRequest());
    }

    @Test
    void olmayanOgrenci404Doner() throws Exception {
        ekle(yoneticiToken, -1, cezaTuruId, "Gelmedi.").andExpect(status().isNotFound());
    }

    @Test
    void olmayanCezaTuru404Doner() throws Exception {
        ekle(yoneticiToken, 101, -1, "Gelmedi.").andExpect(status().isNotFound());
    }

    private ResultActions ekle(String token, long kullaniciId, long turId, String aciklama) throws Exception {
        return mvc.perform(post("/api/cezalar").header(HttpHeaders.AUTHORIZATION, token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"kullaniciId\":" + kullaniciId + ",\"cezaTuruId\":" + turId
                        + ",\"aciklama\":\"" + aciklama + "\"}"));
    }

    private ResultActions listele(String token, long kullaniciId) throws Exception {
        return mvc.perform(get("/api/cezalar").param("kullaniciId", String.valueOf(kullaniciId))
                .header(HttpHeaders.AUTHORIZATION, token));
    }

    private String girisYap(String eposta, String sifre) throws Exception {
        String cevap = mvc.perform(post("/api/oturum").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"eposta\":\"" + eposta + "\",\"sifre\":\"" + sifre + "\"}"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.<String>read(cevap, "$.token");
    }
}
