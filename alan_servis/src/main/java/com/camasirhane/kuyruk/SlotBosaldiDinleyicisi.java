package com.camasirhane.kuyruk;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import com.camasirhane.rezervasyon.SlotBosaldi;

/**
 * Boşalan slotu kuyruğa iletir.
 * <p>
 * Olay geldiğinde iptal zaten kaydedilmiştir. Kuyrukta çıkan hata bu yüzden yalnız loglanır,
 * iptal eden öğrenciye hata olarak dönmez.
 */
@Component
class SlotBosaldiDinleyicisi {

    private static final Logger log = LoggerFactory.getLogger(SlotBosaldiDinleyicisi.class);

    private final KuyrukServisi kuyrukServisi;

    SlotBosaldiDinleyicisi(KuyrukServisi kuyrukServisi) {
        this.kuyrukServisi = kuyrukServisi;
    }

    @EventListener
    void slotBosaldi(SlotBosaldi olay) {
        try {
            kuyrukServisi.siradakineHaberVer(olay.slotId());
        } catch (RuntimeException hata) {
            log.error("Slot {} için sıradaki öğrenciye haber verilemedi.", olay.slotId(), hata);
        }
    }
}
