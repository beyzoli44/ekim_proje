package com.camasirhane.rezervasyon;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.sql.SQLException;
import java.util.List;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.server.ResponseStatusException;

@Service
public class RezervasyonServisi implements RezervasyonIslemleri, RezervasyonSahibiSorgusu {
    private static final ZoneId SAAT_DILIMI = ZoneId.of("Europe/Istanbul");
    private final SlotRepository slotlar;
    private final RezervasyonRepository rezervasyonlar;
    private final JdbcTemplate jdbc;
    private final ApplicationEventPublisher olaylar;

    public RezervasyonServisi(SlotRepository slotlar, RezervasyonRepository rezervasyonlar,
                             JdbcTemplate jdbc, ApplicationEventPublisher olaylar) {
        this.slotlar = slotlar;
        this.rezervasyonlar = rezervasyonlar;
        this.jdbc = jdbc;
        this.olaylar = olaylar;
    }

    public record SlotCevabi(long id, OffsetDateTime baslangic, OffsetDateTime bitis) { }

    /** Slot hazırlayan ekip kodu bu metodu kullanabilir; ayrı bir HTTP ucu değildir. */
    @Transactional
    public SlotCevabi slotOlustur(long makineId, OffsetDateTime baslangic) {
        if (makineId <= 0 || baslangic == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        if (jdbc.queryForObject("select count(*) from makine where id = ?", Long.class, makineId) == 0) {
            throw bulunamadi("Makine");
        }
        Slot slot = slotlar.saveAndFlush(new Slot(makineId, baslangic));
        return new SlotCevabi(slot.getId(), slot.getBaslangic(), slot.getBitis());
    }

    @Transactional(readOnly = true)
    public List<SlotCevabi> bosSlotlar(long makineId, LocalDate tarih) {
        List<String> durumlar = jdbc.queryForList("select durum from makine where id = ?", String.class, makineId);
        if (durumlar.isEmpty()) throw bulunamadi("Makine");
        if ("ARIZALI".equals(durumlar.getFirst())) return List.of();
        return slotlar.bosSlotlar(makineId, tarih.atStartOfDay(SAAT_DILIMI).toOffsetDateTime(),
                        tarih.plusDays(1).atStartOfDay(SAAT_DILIMI).toOffsetDateTime()).stream()
                .map(s -> new SlotCevabi(s.getId(), s.getBaslangic(), s.getBitis())).toList();
    }

    @Override
    @Transactional
    public RezervasyonCevabi olustur(long kullaniciId, long slotId) {
        // Aynı slot için oluşturma istekleri sırayla ilerler; indeks son güvenceyi sağlar.
        Slot slot = slotlar.kilitle(slotId).orElseThrow(() -> bulunamadi("Slot"));
        // Makine arızaya alınırken yapılan UPDATE ile rezervasyon aynı anda geçemez.
        String durum = jdbc.queryForObject("select durum from makine where id = ? for share",
                String.class, slot.getMakineId());
        if ("ARIZALI".equals(durum)) throw new RezervasyonCakismasi("MAKINE_ARIZALI");
        if (rezervasyonlar.existsBySlotIdAndDurum(slotId, "AKTIF")) {
            throw new RezervasyonCakismasi("SLOT_DOLU");
        }
        try {
            return rezervasyonlar.saveAndFlush(new Rezervasyon(slot, kullaniciId)).cevap();
        } catch (DataIntegrityViolationException hata) {
            // Slot kilidini kullanmayan başka bir yazıcı olsa da indeks hatası 409 olur.
            if (hata.getMostSpecificCause() instanceof SQLException sql
                    && "23505".equals(sql.getSQLState())
                    && sql.getMessage().contains("uq_rezervasyon_aktif_slot")) {
                throw new RezervasyonCakismasi("SLOT_DOLU");
            }
            throw hata;
        }
    }

    @Transactional(readOnly = true)
    public List<RezervasyonCevabi> rezervasyonlarim(long kullaniciId) {
        return rezervasyonlar.findByKullaniciIdOrderByIdDesc(kullaniciId).stream()
                .map(Rezervasyon::cevap).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public long sahipIdGetir(long rezervasyonId) {
        return rezervasyonlar.sahip(rezervasyonId).orElseThrow(() -> bulunamadi("Rezervasyon"));
    }

    @Override
    @Transactional
    public void iptalEt(long kullaniciId, long rezervasyonId) {
        Rezervasyon rezervasyon = rezervasyonlar.kilitle(rezervasyonId)
                .orElseThrow(() -> bulunamadi("Rezervasyon"));
        if (rezervasyon.getKullaniciId() != kullaniciId) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN);
        }
        if (!"AKTIF".equals(rezervasyon.getDurum())) return;
        long slotId = rezervasyon.getSlot().getId();
        rezervasyon.iptalEt();
        rezervasyonlar.flush();
        // Rollback durumunda bildirim yoktur; kuyruk dinleyicisi olmadan da çalışır.
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                olaylar.publishEvent(new SlotBosaldi(slotId));
            }
        });
    }

    private static ResponseStatusException bulunamadi(String kaynak) {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, kaynak + " bulunamadı.");
    }
}
