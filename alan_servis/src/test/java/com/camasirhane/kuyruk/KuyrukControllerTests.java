package com.camasirhane.kuyruk;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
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
 * Yerel PostgreSQL'de SQL 01–04'ün ve ornek_ortak_veri.sql'in kurulu olmasını ister.
 * Her test kendi transaction'ında çalışır ve sonunda geri alınır.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class KuyrukControllerTests {

    @Autowired
    private MockMvc mvc;

    @Autowired
    private JdbcTemplate jdbc;

    private long slotId;
    private String aToken;
    private String bToken;

    @BeforeEach
    void hazirla() throws Exception {
        Long turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('KUYRUK-TEST', 8, 60, 60) returning id""", Long.class);
        Long makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, 'KUYRUK-TEST') returning id""", Long.class, turId);
        slotId = jdbc.queryForObject("""
                insert into slot (makine_id, baslangic, bitis)
                values (?, now(), now() + interval '1 hour') returning id""", Long.class, makineId);
        aToken = girisYap("ogrenci.a@example.com", "DemoOgrenciA2026!");
        bToken = girisYap("ogrenci.b@example.com", "DemoOgrenciB2026!");
    }

    @Test
    void katilmaKaydiDonerVeKuyrugumdaGorunur() throws Exception {
        katil(bToken).andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.slotId").value(slotId))
                .andExpect(jsonPath("$.durum").value("BEKLIYOR"));

        mvc.perform(get("/api/kuyrugum").header(HttpHeaders.AUTHORIZATION, bToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.slotId == " + slotId + ")].durum").value("BEKLIYOR"));
    }

    @Test
    void tekrarKatilma409VeKodDoner() throws Exception {
        katil(bToken).andExpect(status().isCreated());

        katil(bToken).andExpect(status().isConflict())
                .andExpect(jsonPath("$.kod").value("ZATEN_KUYRUKTA"));
    }

    @Test
    void ogrenciKendiKaydindanAyrilir() throws Exception {
        long kayitId = katilVeKimlikAl(bToken);

        mvc.perform(delete("/api/kuyruk/" + kayitId).header(HttpHeaders.AUTHORIZATION, bToken))
                .andExpect(status().isNoContent())
                .andExpect(content().string(""));

        mvc.perform(get("/api/kuyrugum").header(HttpHeaders.AUTHORIZATION, bToken))
                .andExpect(jsonPath("$[?(@.id == " + kayitId + ")]").isEmpty());
    }

    @Test
    void baskaOgrencininKaydi403Doner() throws Exception {
        long kayitId = katilVeKimlikAl(bToken);

        mvc.perform(delete("/api/kuyruk/" + kayitId).header(HttpHeaders.AUTHORIZATION, aToken))
                .andExpect(status().isForbidden());
    }

    @Test
    void slotIdOlmadan400Doner() throws Exception {
        mvc.perform(post("/api/kuyruk").header(HttpHeaders.AUTHORIZATION, bToken)
                        .contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void oturumsuzIstek401Doner() throws Exception {
        mvc.perform(get("/api/kuyrugum")).andExpect(status().isUnauthorized());
        mvc.perform(delete("/api/kuyruk/1")).andExpect(status().isUnauthorized());
        katil("Bearer gecersiz").andExpect(status().isUnauthorized());
    }

    @Test
    void yoneticiKuyrugaKatilamaz() throws Exception {
        katil(girisYap("yonetici@example.com", "DemoYonetici2026!")).andExpect(status().isForbidden());
    }

    private ResultActions katil(String token) throws Exception {
        return mvc.perform(post("/api/kuyruk").header(HttpHeaders.AUTHORIZATION, token)
                .contentType(MediaType.APPLICATION_JSON).content("{\"slotId\":" + slotId + "}"));
    }

    private long katilVeKimlikAl(String token) throws Exception {
        String cevap = katil(token).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        return JsonPath.<Number>read(cevap, "$.id").longValue();
    }

    private String girisYap(String eposta, String sifre) throws Exception {
        String cevap = mvc.perform(post("/api/oturum").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"eposta\":\"" + eposta + "\",\"sifre\":\"" + sifre + "\"}"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.<String>read(cevap, "$.token");
    }
}
