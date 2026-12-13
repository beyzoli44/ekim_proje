package com.camasirhane.rezervasyon;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import java.time.*;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.event.EventListener;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

/** Ayrı PostgreSQL test veritabanı, SQL 01–04 ve ortak demo kullanıcılarını ister. */
@SpringBootTest
@AutoConfigureMockMvc
@Import(RezervasyonApiTests.OlayAyari.class)
class RezervasyonApiTests {
    @Autowired MockMvc mvc;
    @Autowired JdbcTemplate jdbc;
    @Autowired RezervasyonServisi servis;
    @Autowired PlatformTransactionManager transactions;
    @Autowired OlayKaydi olaylar;
    @Autowired RezervasyonGecmisiRepository gecmis;
    long makineId;
    long turId;
    long slotId;
    LocalDate gun;
    String a;
    String b;

    @TestConfiguration
    static class OlayAyari {
        @Bean OlayKaydi olayKaydi() { return new OlayKaydi(); }
    }

    static class OlayKaydi {
        final ConcurrentLinkedQueue<SlotBosaldi> kayitlar = new ConcurrentLinkedQueue<>();
        @EventListener
        public void dinle(SlotBosaldi olay) { kayitlar.add(olay); }
    }

    @BeforeEach
    void hazirla() throws Exception {
        String kod = "R-" + UUID.randomUUID().toString().substring(0, 12);
        turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values (?, 8, 60, 60) returning id""", Long.class, kod);
        makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, ?) returning id""", Long.class, turId, kod);
        gun = LocalDate.now(ZoneId.of("Europe/Istanbul")).plusDays(1);
        slotId = servis.slotOlustur(makineId, gun.atTime(10, 0).atOffset(ZoneOffset.ofHours(3))).id();
        a = giris("ogrenci.a@example.com", "DemoOgrenciA2026!");
        b = giris("ogrenci.b@example.com", "DemoOgrenciB2026!");
        olaylar.kayitlar.clear();
    }

    @AfterEach
    void temizle() {
        if (makineId == 0) return;
        jdbc.update("delete from rezervasyon_gecmisi where rezervasyon_id in (select r.id from rezervasyon r join slot s on s.id = r.slot_id where s.makine_id = ?)", makineId);
        jdbc.update("delete from rezervasyon where slot_id in (select id from slot where makine_id = ?)", makineId);
        jdbc.update("delete from slot where makine_id = ?", makineId);
        jdbc.update("delete from makine where id = ?", makineId);
        jdbc.update("delete from makine_turu where id = ?", turId);
    }

    @Test
    void dortCagriVeIptalGecmisi() throws Exception {
        mvc.perform(get("/api/makineler/" + makineId + "/slotlar").param("tarih", gun.toString())
                        .header(HttpHeaders.AUTHORIZATION, a))
                .andExpect(status().isOk()).andExpect(jsonPath("$[0].id").value(slotId))
                .andExpect(jsonPath("$[0].baslangic").exists()).andExpect(jsonPath("$[0].bitis").exists());
        MvcResult olusan = olustur(a);
        assertEquals(201, olusan.getResponse().getStatus());
        long id = kimlik(olusan);
        mvc.perform(get("/api/rezervasyonlarim").header(HttpHeaders.AUTHORIZATION, a))
                .andExpect(status().isOk()).andExpect(jsonPath("$[?(@.id == " + id + ")].durum").value("AKTIF"));
        mvc.perform(get("/api/rezervasyonlarim").header(HttpHeaders.AUTHORIZATION, b))
                .andExpect(status().isOk()).andExpect(jsonPath("$[?(@.id == " + id + ")]").isEmpty());
        mvc.perform(delete("/api/rezervasyonlar/" + id).header(HttpHeaders.AUTHORIZATION, b))
                .andExpect(status().isForbidden());
        assertEquals("AKTIF", jdbc.queryForObject("select durum from rezervasyon where id = ?", String.class, id));
        mvc.perform(delete("/api/rezervasyonlar/" + id).header(HttpHeaders.AUTHORIZATION, a))
                .andExpect(status().isNoContent()).andExpect(content().string(""));
        var tarihce = gecmis.findByRezervasyonIdOrderById(id);
        assertEquals(1, tarihce.size());
        assertEquals("AKTIF", tarihce.getFirst().getEskiDurum());
        assertEquals("IPTAL", tarihce.getFirst().getYeniDurum());
        assertNotNull(tarihce.getFirst().getIslemZamani());
        assertEquals(List.of(new SlotBosaldi(slotId)), List.copyOf(olaylar.kayitlar));
        assertEquals(201, olustur(b).getResponse().getStatus());
    }

    @Test
    void cevapAlanlariVeIptalEdilenKayit() throws Exception {
        MvcResult sonuc = olustur(a);
        assertEquals(201, sonuc.getResponse().getStatus());
        var json = JsonPath.parse(sonuc.getResponse().getContentAsString());
        assertEquals(slotId, json.<Number>read("$.slotId").longValue());
        assertEquals(makineId, json.<Number>read("$.makineId").longValue());
        assertEquals("AKTIF", json.read("$.durum"));
        OffsetDateTime baslangic = OffsetDateTime.parse(json.read("$.baslangic"));
        OffsetDateTime bitis = OffsetDateTime.parse(json.read("$.bitis"));
        assertEquals(Duration.ofMinutes(60), Duration.between(baslangic, bitis));
        long id = kimlik(sonuc);
        servis.iptalEt(101, id);
        mvc.perform(get("/api/rezervasyonlarim").header(HttpHeaders.AUTHORIZATION, a))
                .andExpect(jsonPath("$[?(@.id == " + id + ")].durum").value("IPTAL"));
    }

    @Test
    void doluSlot409VeDogruKod() throws Exception {
        assertEquals(201, olustur(a).getResponse().getStatus());
        MvcResult sonuc = olustur(b);
        assertEquals(409, sonuc.getResponse().getStatus());
        assertEquals("SLOT_DOLU", JsonPath.read(sonuc.getResponse().getContentAsString(), "$.kod"));
        assertEquals(1L, aktifSayisi());
    }

    @Test
    void arizaliMakine409VeBosListe() throws Exception {
        jdbc.update("update makine set durum = 'ARIZALI' where id = ?", makineId);
        MvcResult sonuc = olustur(a);
        assertEquals(409, sonuc.getResponse().getStatus());
        assertEquals("MAKINE_ARIZALI", JsonPath.read(sonuc.getResponse().getContentAsString(), "$.kod"));
        assertEquals(0L, aktifSayisi());
        mvc.perform(get("/api/makineler/" + makineId + "/slotlar").param("tarih", gun.toString())
                        .header(HttpHeaders.AUTHORIZATION, a)).andExpect(content().json("[]"));
    }

    @Test
    void bosListeMakineTarihVeDoluSlotFiltreleri() throws Exception {
        servis.slotOlustur(makineId, gun.plusDays(1).atTime(10, 0).atOffset(ZoneOffset.ofHours(3)));
        mvc.perform(get("/api/makineler/" + makineId + "/slotlar").param("tarih", gun.toString())
                        .header(HttpHeaders.AUTHORIZATION, a))
                .andExpect(jsonPath("$.length()").value(1)).andExpect(jsonPath("$[0].id").value(slotId));
        olustur(a);
        mvc.perform(get("/api/makineler/" + makineId + "/slotlar").param("tarih", gun.toString())
                        .header(HttpHeaders.AUTHORIZATION, a)).andExpect(content().json("[]"));
        mvc.perform(get("/api/makineler/" + makineId + "/slotlar").param("tarih", gun.minusDays(1).toString())
                        .header(HttpHeaders.AUTHORIZATION, a)).andExpect(content().json("[]"));
    }

    @Test
    void eszamanliIkiOgrenciTekAktifKayit() throws Exception {
        try (ExecutorService pool = Executors.newFixedThreadPool(2)) {
            CountDownLatch hazir = new CountDownLatch(2);
            CountDownLatch basla = new CountDownLatch(1);
            var istekler = List.of(a, b).stream().map(token -> pool.submit(() -> {
                hazir.countDown();
                assertTrue(basla.await(10, TimeUnit.SECONDS));
                return olustur(token);
            })).toList();
            assertTrue(hazir.await(10, TimeUnit.SECONDS));
            basla.countDown();
            MvcResult bir = istekler.get(0).get(20, TimeUnit.SECONDS);
            MvcResult iki = istekler.get(1).get(20, TimeUnit.SECONDS);
            assertEquals(List.of(201, 409), List.of(bir.getResponse().getStatus(), iki.getResponse().getStatus()).stream().sorted().toList());
            MvcResult kaybeden = bir.getResponse().getStatus() == 409 ? bir : iki;
            assertEquals("SLOT_DOLU", JsonPath.read(kaybeden.getResponse().getContentAsString(), "$.kod"));
            assertEquals(1L, aktifSayisi());
        }
    }

    @Test
    void rollbackOlayVeGecmisBirakmaz() throws Exception {
        long id = kimlik(olustur(a));
        new TransactionTemplate(transactions).executeWithoutResult(tx -> {
            servis.iptalEt(101, id);
            assertTrue(olaylar.kayitlar.isEmpty());
            tx.setRollbackOnly();
        });
        assertTrue(olaylar.kayitlar.isEmpty());
        assertTrue(gecmis.findByRezervasyonIdOrderById(id).isEmpty());
        assertEquals(1L, aktifSayisi());
    }

    @Test
    void tekrarIptalTekGecmisVeTekOlay() throws Exception {
        long id = kimlik(olustur(a));
        servis.iptalEt(101, id);
        servis.iptalEt(101, id);
        assertEquals(1, gecmis.findByRezervasyonIdOrderById(id).size());
        assertEquals(1, olaylar.kayitlar.size());
    }

    @Test
    void oturumRolVeIstekDogrulamasi() throws Exception {
        mvc.perform(get("/api/rezervasyonlarim")).andExpect(status().isUnauthorized());
        assertEquals(401, olustur("Bearer gecersiz").getResponse().getStatus());
        String yonetici = giris("yonetici@example.com", "DemoYonetici2026!");
        assertEquals(403, olustur(yonetici).getResponse().getStatus());
        for (String body : List.of("{}", "{\"slotId\":-1}")) {
            mvc.perform(post("/api/rezervasyonlar").header(HttpHeaders.AUTHORIZATION, a)
                    .contentType(MediaType.APPLICATION_JSON).content(body)).andExpect(status().isBadRequest());
        }
        mvc.perform(get("/api/makineler/" + makineId + "/slotlar").header(HttpHeaders.AUTHORIZATION, a)
                .param("tarih", "yanlis")).andExpect(status().isBadRequest());
        mvc.perform(post("/api/rezervasyonlar").header(HttpHeaders.AUTHORIZATION, a)
                .contentType(MediaType.APPLICATION_JSON).content("{\"slotId\":9223372036854775807}"))
                .andExpect(status().isNotFound());
        mvc.perform(delete("/api/rezervasyonlar/9223372036854775807").header(HttpHeaders.AUTHORIZATION, a))
                .andExpect(status().isNotFound());
    }

    private long aktifSayisi() {
        return jdbc.queryForObject("select count(*) from rezervasyon where slot_id = ? and durum = 'AKTIF'", Long.class, slotId);
    }

    private MvcResult olustur(String token) throws Exception {
        return mvc.perform(post("/api/rezervasyonlar").header(HttpHeaders.AUTHORIZATION, token)
                .contentType(MediaType.APPLICATION_JSON).content("{\"slotId\":" + slotId + "}"))
                .andReturn();
    }

    private long kimlik(MvcResult sonuc) throws Exception {
        return JsonPath.<Number>read(sonuc.getResponse().getContentAsString(), "$.id").longValue();
    }

    private String giris(String eposta, String sifre) throws Exception {
        String cevap = mvc.perform(post("/api/oturum").contentType(MediaType.APPLICATION_JSON)
                .content("{\"eposta\":\"" + eposta + "\",\"sifre\":\"" + sifre + "\"}"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.<String>read(cevap, "$.token");
    }
}
