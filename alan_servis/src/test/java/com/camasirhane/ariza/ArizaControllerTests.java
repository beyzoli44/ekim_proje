package com.camasirhane.ariza;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.AfterEach;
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

/**
 * Arıza ve bakım API'lerini 18. adımın geçiş koşuluyla birlikte doğrular.
 * <p>
 * Yerel PostgreSQL'de schema.sql ve ornek_veri.sql'in kurulu olmasını ister.
 * Testler transaction içinde çalışmaz: servisin transaction'ı gerçekten commit edilir, böylece
 * makine durumunun rezervasyon tarafına commit sonrasında yansıdığı da sınanır. Her test kendi
 * makinesini, slotunu ve görevlisini oluşturur ve sonunda siler; demo verisine dokunulmaz.
 */
@SpringBootTest
@AutoConfigureMockMvc
class ArizaControllerTests {

    private static final long OGRENCI_A = 101;
    private static final long YONETICI = 103;
    private static final String GOREVLI_EPOSTA = "gorevli.ariza.test@example.com";
    private static final ZoneId SAAT_DILIMI = ZoneId.of("Europe/Istanbul");

    @Autowired
    private MockMvc mvc;

    @Autowired
    private JdbcTemplate jdbc;

    private long turId;
    private long makineId;
    private long slotId;
    private long gorevliId;
    private LocalDate gun;
    private String ogrenci;
    private String yonetici;
    private String gorevli;

    @BeforeEach
    void hazirla() throws Exception {
        gorevliSil();
        turId = jdbc.queryForObject("""
                insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
                values ('ARIZA-API-TEST', 8, 60, 60) returning id""", Long.class);
        makineId = jdbc.queryForObject("""
                insert into makine (camasirhane_id, makine_turu_id, kod)
                values (1, ?, 'ARIZA-API') returning id""", Long.class, turId);
        gun = LocalDate.now(SAAT_DILIMI).plusDays(1);
        slotId = jdbc.queryForObject("""
                insert into slot (makine_id, baslangic, bitis) values (?, ?, ?) returning id""", Long.class,
                makineId, gun.atTime(10, 0).atOffset(ZoneOffset.ofHours(3)),
                gun.atTime(11, 0).atOffset(ZoneOffset.ofHours(3)));
        // Demo verisinde görevli yok. Yöneticinin parola özetiyle geçici bir görevli eklenir.
        gorevliId = jdbc.queryForObject("""
                insert into kullanici (rol_id, oda_id, ad, soyad, eposta, sifre_hash)
                select r.id, null, 'Test', 'Görevli', ?, y.sifre_hash
                from rol r, kullanici y
                where r.ad = 'GOREVLI' and y.id = ?
                returning id""", Long.class, GOREVLI_EPOSTA, YONETICI);

        ogrenci = girisYap("ogrenci.a@example.com", "DemoOgrenciA2026!");
        yonetici = girisYap("yonetici@example.com", "DemoYonetici2026!");
        gorevli = girisYap(GOREVLI_EPOSTA, "DemoYonetici2026!");
    }

    @AfterEach
    void temizle() {
        jdbc.update("delete from bakim where ariza_id in (select id from ariza where makine_id = ?)", makineId);
        jdbc.update("delete from ariza where makine_id = ?", makineId);
        jdbc.update("""
                delete from rezervasyon_gecmisi where rezervasyon_id in
                (select r.id from rezervasyon r join slot s on s.id = r.slot_id where s.makine_id = ?)""", makineId);
        jdbc.update("delete from rezervasyon where slot_id in (select id from slot where makine_id = ?)", makineId);
        jdbc.update("delete from slot where makine_id = ?", makineId);
        jdbc.update("delete from makine where id = ?", makineId); // durum geçmişi cascade ile silinir
        jdbc.update("delete from makine_turu where id = ?", turId);
        gorevliSil();
    }

    // ---- POST /api/arizalar ----

    @Test
    void ogrenciArizaBildirir201VeMakineArizaliOlur() throws Exception {
        arizaBildir(ogrenci, makineId, "Makine su almıyor.")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.makineId").value(makineId))
                .andExpect(jsonPath("$.aciklama").value("Makine su almıyor."));

        var ariza = jdbc.queryForMap("select * from ariza where makine_id = ?", makineId);
        assertThat(ariza.get("bildiren_kullanici_id")).isEqualTo(OGRENCI_A);
        assertThat(ariza.get("durum")).isEqualTo("ACIK");
        assertThat(ariza.get("baslik")).isEqualTo("Makine su almıyor.");
        assertThat(makineDurumu()).isEqualTo("ARIZALI");
        assertThat(durumGecmisi()).containsExactly("BOS->ARIZALI");
    }

    @Test
    void arizaliMakineyeIkinciAriza409VeIkinciKayitAcilmaz() throws Exception {
        arizaBildir(ogrenci, makineId, "Su almıyor.").andExpect(status().isCreated());

        arizaBildir(ogrenci, makineId, "Hâlâ su almıyor.").andExpect(status().isConflict());

        assertThat(arizaSayisi()).isEqualTo(1);
        assertThat(durumGecmisi()).containsExactly("BOS->ARIZALI");
    }

    @Test
    void ayniMakineyeEszamanliIkiArizadanBiriKabulEdilir() throws Exception {
        String ogrenciB = girisYap("ogrenci.b@example.com", "DemoOgrenciB2026!");
        // Kilit yokken yarış her denemede oluşuyordu; birkaç tur, zamanlamaya bağlı geçişi önler.
        for (int tur = 0; tur < 5; tur++) {
            List<Integer> cevaplar;
            try (ExecutorService havuz = Executors.newFixedThreadPool(2)) {
                CountDownLatch basla = new CountDownLatch(1);
                List<Future<Integer>> istekler = List.of(ogrenci, ogrenciB).stream()
                        .map(token -> havuz.submit(() -> {
                            basla.await(10, TimeUnit.SECONDS);
                            return arizaBildir(token, makineId, "Su almıyor.")
                                    .andReturn().getResponse().getStatus();
                        }))
                        .toList();
                basla.countDown();
                cevaplar = List.of(istekler.get(0).get(20, TimeUnit.SECONDS),
                        istekler.get(1).get(20, TimeUnit.SECONDS));
            }

            assertThat(cevaplar).as("tur %d", tur).containsExactlyInAnyOrder(201, 409);
            assertThat(arizaSayisi()).as("tur %d", tur).isEqualTo(1);
            assertThat(durumGecmisi()).as("tur %d", tur).containsExactly("BOS->ARIZALI");

            jdbc.update("delete from ariza where makine_id = ?", makineId);
            jdbc.update("delete from makine_durum_gecmisi where makine_id = ?", makineId);
            jdbc.update("update makine set durum = 'BOS' where id = ?", makineId);
        }
    }

    @Test
    void calisanMakineyeAriza409VeMakineCalismayaDevamEder() throws Exception {
        jdbc.update("update makine set durum = 'CALISIYOR' where id = ?", makineId);

        arizaBildir(ogrenci, makineId, "Ses yapıyor.").andExpect(status().isConflict());

        assertThat(arizaSayisi()).isZero();
        assertThat(makineDurumu()).isEqualTo("CALISIYOR");
    }

    @Test
    void olmayanMakineyeAriza404() throws Exception {
        arizaBildir(ogrenci, Long.MAX_VALUE, "Su almıyor.").andExpect(status().isNotFound());
    }

    @Test
    void yoneticiVeGorevliArizaBildiremez() throws Exception {
        arizaBildir(yonetici, makineId, "Su almıyor.").andExpect(status().isForbidden());
        arizaBildir(gorevli, makineId, "Su almıyor.").andExpect(status().isForbidden());

        assertThat(arizaSayisi()).isZero();
        assertThat(makineDurumu()).isEqualTo("BOS");
    }

    @Test
    void oturumsuzIstekler401Doner() throws Exception {
        arizaBildir(null, makineId, "Su almıyor.").andExpect(status().isUnauthorized());
        arizaBildir("Bearer gecersiz", makineId, "Su almıyor.").andExpect(status().isUnauthorized());
        bakimKaydet(null, 1, "Bakım yapıldı.").andExpect(status().isUnauthorized());
        bakimKaydet("Bearer gecersiz", 1, "Bakım yapıldı.").andExpect(status().isUnauthorized());
    }

    @Test
    void gecersizIstekler400Doner() throws Exception {
        for (String govde : List.of(
                "{\"makineId\":" + makineId + ",\"aciklama\":\" \"}",
                "{\"makineId\":" + makineId + "}",
                "{\"aciklama\":\"Su almıyor.\"}",
                "{\"makineId\":0,\"aciklama\":\"Su almıyor.\"}",
                "{bozuk")) {
            mvc.perform(post("/api/arizalar").header(HttpHeaders.AUTHORIZATION, ogrenci)
                    .contentType(MediaType.APPLICATION_JSON).content(govde))
                    .andExpect(status().isBadRequest());
        }
        bakimKaydet(yonetici, 1, " ").andExpect(status().isBadRequest());
        bakimKaydet(yonetici, 0, "Bakım yapıldı.").andExpect(status().isBadRequest());
        mvc.perform(post("/api/arizalar/abc/bakim").header(HttpHeaders.AUTHORIZATION, yonetici)
                        .contentType(MediaType.APPLICATION_JSON).content("{\"aciklama\":\"Bakım.\"}"))
                .andExpect(status().isBadRequest());

        assertThat(arizaSayisi()).isZero();
    }

    // ---- POST /api/arizalar/{id}/bakim ----

    @Test
    void ogrenciBakimKaydedemez403VeArizaAcikKalir() throws Exception {
        long arizaId = arizaAc();

        bakimKaydet(ogrenci, arizaId, "Ben tamir ettim.").andExpect(status().isForbidden());

        assertThat(arizaDurumu(arizaId)).isEqualTo("ACIK");
        assertThat(bakimSayisi(arizaId)).isZero();
        assertThat(makineDurumu()).isEqualTo("ARIZALI");
    }

    @Test
    void yoneticiBakimKaydeder204ArizaKapanirMakineBosOlur() throws Exception {
        long arizaId = arizaAc();

        bakimKaydet(yonetici, arizaId, "Su giriş filtresi değiştirildi.").andExpect(status().isNoContent());

        assertThat(arizaDurumu(arizaId)).isEqualTo("KAPALI");
        assertThat(jdbc.queryForObject("select gorevli_id from bakim where ariza_id = ?", Long.class, arizaId))
                .isEqualTo(YONETICI);
        assertThat(makineDurumu()).isEqualTo("BOS");
        assertThat(durumGecmisi()).containsExactly("BOS->ARIZALI", "ARIZALI->BOS");
    }

    @Test
    void gorevliBakimKaydedebilir() throws Exception {
        long arizaId = arizaAc();

        bakimKaydet(gorevli, arizaId, "Kayış değiştirildi.").andExpect(status().isNoContent());

        assertThat(jdbc.queryForObject("select gorevli_id from bakim where ariza_id = ?", Long.class, arizaId))
                .isEqualTo(gorevliId);
        assertThat(makineDurumu()).isEqualTo("BOS");
    }

    @Test
    void kapanmisArizayaTekrarBakim204AmaIkinciKayitAcilmaz() throws Exception {
        long arizaId = arizaAc();
        bakimKaydet(yonetici, arizaId, "Filtre değiştirildi.").andExpect(status().isNoContent());

        bakimKaydet(yonetici, arizaId, "Tekrar bakıldı.").andExpect(status().isNoContent());

        assertThat(bakimSayisi(arizaId)).isEqualTo(1);
        assertThat(makineDurumu()).isEqualTo("BOS");
        assertThat(durumGecmisi()).containsExactly("BOS->ARIZALI", "ARIZALI->BOS");
    }

    @Test
    void olmayanArizayaBakim404() throws Exception {
        bakimKaydet(yonetici, Long.MAX_VALUE, "Bakım yapıldı.").andExpect(status().isNotFound());
    }

    // ---- 18. adımın geçiş koşulu ----

    @Test
    void arizaRezervasyonuEngellerBakimdanSonraRezervasyonAlinir() throws Exception {
        assertThat(bosSlotlar()).containsExactly(slotId);

        long arizaId = arizaAc();
        String cevap = rezervasyonIste()
                .andExpect(status().isConflict())
                .andReturn().getResponse().getContentAsString();
        assertThat(JsonPath.<String>read(cevap, "$.kod")).isEqualTo("MAKINE_ARIZALI");
        assertThat(bosSlotlar()).isEmpty();

        bakimKaydet(yonetici, arizaId, "Su giriş filtresi değiştirildi.").andExpect(status().isNoContent());

        assertThat(arizaDurumu(arizaId)).isEqualTo("KAPALI");
        mvc.perform(get("/api/makineler").param("camasirhaneId", "1").header(HttpHeaders.AUTHORIZATION, ogrenci))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.id == " + makineId + ")].durum").value("BOS"));
        assertThat(bosSlotlar()).containsExactly(slotId);
        rezervasyonIste()
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.slotId").value(slotId))
                .andExpect(jsonPath("$.durum").value("AKTIF"));
    }

    // ---- yardımcılar ----

    private long arizaAc() throws Exception {
        String cevap = arizaBildir(ogrenci, makineId, "Makine su almıyor.")
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return JsonPath.<Number>read(cevap, "$.id").longValue();
    }

    private ResultActions arizaBildir(String token, long hedefMakineId, String aciklama) throws Exception {
        var istek = post("/api/arizalar").contentType(MediaType.APPLICATION_JSON)
                .content("{\"makineId\":" + hedefMakineId + ",\"aciklama\":\"" + aciklama + "\"}");
        return mvc.perform(token == null ? istek : istek.header(HttpHeaders.AUTHORIZATION, token));
    }

    private ResultActions bakimKaydet(String token, long arizaId, String aciklama) throws Exception {
        var istek = post("/api/arizalar/" + arizaId + "/bakim").contentType(MediaType.APPLICATION_JSON)
                .content("{\"aciklama\":\"" + aciklama + "\"}");
        return mvc.perform(token == null ? istek : istek.header(HttpHeaders.AUTHORIZATION, token));
    }

    private ResultActions rezervasyonIste() throws Exception {
        return mvc.perform(post("/api/rezervasyonlar").header(HttpHeaders.AUTHORIZATION, ogrenci)
                .contentType(MediaType.APPLICATION_JSON).content("{\"slotId\":" + slotId + "}"));
    }

    private List<Long> bosSlotlar() throws Exception {
        String cevap = mvc.perform(get("/api/makineler/" + makineId + "/slotlar")
                        .header(HttpHeaders.AUTHORIZATION, ogrenci).param("tarih", gun.toString()))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        return JsonPath.<List<Number>>read(cevap, "$[*].id").stream().map(Number::longValue).toList();
    }

    private String girisYap(String eposta, String sifre) throws Exception {
        String cevap = mvc.perform(post("/api/oturum").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"eposta\":\"" + eposta + "\",\"sifre\":\"" + sifre + "\"}"))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        return "Bearer " + JsonPath.<String>read(cevap, "$.token");
    }

    private String makineDurumu() {
        return jdbc.queryForObject("select durum from makine where id = ?", String.class, makineId);
    }

    private List<String> durumGecmisi() {
        return jdbc.queryForList("""
                select onceki_durum || '->' || yeni_durum from makine_durum_gecmisi
                where makine_id = ? order by id""", String.class, makineId);
    }

    private String arizaDurumu(long arizaId) {
        return jdbc.queryForObject("select durum from ariza where id = ?", String.class, arizaId);
    }

    private long arizaSayisi() {
        return jdbc.queryForObject("select count(*) from ariza where makine_id = ?", Long.class, makineId);
    }

    private long bakimSayisi(long arizaId) {
        return jdbc.queryForObject("select count(*) from bakim where ariza_id = ?", Long.class, arizaId);
    }

    private void gorevliSil() {
        jdbc.update("delete from kullanici where eposta = ?", GOREVLI_EPOSTA);
    }
}
