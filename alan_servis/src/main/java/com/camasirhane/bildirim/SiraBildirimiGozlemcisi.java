package com.camasirhane.bildirim;

import java.sql.SQLException;

import org.springframework.context.event.EventListener;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * {@link SiraGeldi} olayını dinleyerek ilgili öğrenciye sıra bildirimi kaydeden somut Observer.
 * <p>
 * Aynı {@code (kullaniciId, slotId)} çifti için olay tekrar işlendiğinde yeni satır oluşturmaz,
 * öğrenci ve slot için tek bildirim korunur.
 */
@Component
public class SiraBildirimiGozlemcisi implements SiraGeldiGozlemcisi {

    public static final String SIRA_BILDIRIMI_KODU = "SIRA_GELDI";
    public static final String SIRA_BILDIRIMI_ADI = "Sıra Geldi";
    public static final String SIRA_BILDIRIMI_MESAJI = "Beklediğiniz saat boşaldı.";

    /** PostgreSQL'in benzersizlik ihlali kodu. */
    private static final String BENZERSIZLIK_IHLALI = "23505";

    private final BildirimTuruRepository bildirimTuruRepository;
    private final BildirimRepository bildirimRepository;

    public SiraBildirimiGozlemcisi(
            BildirimTuruRepository bildirimTuruRepository,
            BildirimRepository bildirimRepository) {
        this.bildirimTuruRepository = bildirimTuruRepository;
        this.bildirimRepository = bildirimRepository;
    }

    @Override
    @EventListener
    @Transactional
    public void siraGeldi(SiraGeldi olay) {
        BildirimTuru tur = siraBildirimTuruGetir();
        if (bildirimRepository.existsByKullaniciIdAndSlotIdAndBildirimTuruId(
                olay.kullaniciId(), olay.slotId(), tur.getId())) {
            return;
        }
        try {
            bildirimRepository.saveAndFlush(new Bildirim(
                    olay.kullaniciId(),
                    olay.slotId(),
                    tur.getId(),
                    SIRA_BILDIRIMI_MESAJI));
        } catch (DataIntegrityViolationException hata) {
            if (hata.getMostSpecificCause() instanceof SQLException sqlHatasi
                    && BENZERSIZLIK_IHLALI.equals(sqlHatasi.getSQLState())) {
                return;
            }
            throw hata;
        }
    }

    private BildirimTuru siraBildirimTuruGetir() {
        return bildirimTuruRepository.findByKod(SIRA_BILDIRIMI_KODU)
                .orElseGet(() -> bildirimTuruRepository.saveAndFlush(
                        new BildirimTuru(SIRA_BILDIRIMI_KODU, SIRA_BILDIRIMI_ADI)));
    }
}
