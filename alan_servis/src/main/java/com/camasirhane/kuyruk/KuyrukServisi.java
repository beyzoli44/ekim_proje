package com.camasirhane.kuyruk;

import java.sql.SQLException;
import java.util.List;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.camasirhane.bildirim.SiraGeldi;

/**
 * Kuyruğa katılma, ayrılma, bekleyen kayıtları listeleme ve sıradaki öğrenciyi seçme.
 * <p>
 * Öğrenci kimliğini {@link KuyrukController} token'dan okuyup parametre olarak verir.
 */
@Service
public class KuyrukServisi {

    /** PostgreSQL'in benzersizlik ihlali kodu. */
    private static final String BENZERSIZLIK_IHLALI = "23505";

    private final BeklemeKaydiRepository beklemeKaydiRepository;
    private final KuyrukSecici kuyrukSecici;
    private final ApplicationEventPublisher olaylar;

    public KuyrukServisi(BeklemeKaydiRepository beklemeKaydiRepository, KuyrukSecici kuyrukSecici,
            ApplicationEventPublisher olaylar) {
        this.beklemeKaydiRepository = beklemeKaydiRepository;
        this.kuyrukSecici = kuyrukSecici;
        this.olaylar = olaylar;
    }

    /**
     * Yinelenen kaydı veritabanındaki kısmi benzersiz indeks engeller. Böylece aynı anda
     * gelen iki istekten de yalnız biri kayıt oluşturur.
     */
    @Transactional
    public BeklemeKaydiCevabi katil(long kullaniciId, long slotId) {
        try {
            return BeklemeKaydiCevabi.from(
                    beklemeKaydiRepository.saveAndFlush(new BeklemeKaydi(slotId, kullaniciId)));
        } catch (DataIntegrityViolationException hata) {
            if (hata.getMostSpecificCause() instanceof SQLException sqlHatasi
                    && BENZERSIZLIK_IHLALI.equals(sqlHatasi.getSQLState())) {
                throw new ZatenKuyruktaException(hata);
            }
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Slot bulunamadı.", hata);
        }
    }

    @Transactional(readOnly = true)
    public List<BeklemeKaydiCevabi> kuyrugum(long kullaniciId) {
        return beklemeKaydiRepository
                .findByKullaniciIdAndDurumOrderById(kullaniciId, BeklemeDurumu.BEKLIYOR).stream()
                .map(BeklemeKaydiCevabi::from)
                .toList();
    }

    /** Kayıt silinmez, {@code IPTAL} olur. Öğrenci aynı slota yeniden katılabilir. */
    @Transactional
    public void ayril(long kullaniciId, long kayitId) {
        BeklemeKaydi kayit = beklemeKaydiRepository.findById(kayitId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Kuyruk kaydı bulunamadı."));
        if (kayit.getKullaniciId() != kullaniciId) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Yalnızca kayıt sahibi kuyruktan ayrılabilir.");
        }
        kayit.iptalEt();
    }

    /**
     * Slotu bekleyen ilk öğrenciyi seçer, kaydını {@code BILDIRILDI} yapar ve {@link SiraGeldi}
     * yayımlar. Bekleyen yoksa olay yayımlanmaz. Slot öğrenciye ayrılmaz, öğrenci rezervasyonu
     * kendisi yapar.
     * <p>
     * {@code SlotBosaldi}, iptal transaction'ı commit edildikten sonra gelir. O transaction'a
     * yazılan değişiklik kaydedilmeyeceği için yeni bir transaction açılır.
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void siradakineHaberVer(long slotId) {
        List<BeklemeKaydi> bekleyenler =
                beklemeKaydiRepository.findBySlotIdAndDurumOrderById(slotId, BeklemeDurumu.BEKLIYOR);
        kuyrukSecici.siradakiniSec(bekleyenler).ifPresent(kayit -> {
            kayit.bildirildiYap();
            olaylar.publishEvent(new SiraGeldi(kayit.getKullaniciId(), kayit.getSlotId()));
        });
    }
}
