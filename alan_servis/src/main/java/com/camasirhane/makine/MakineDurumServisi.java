package com.camasirhane.makine;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

/**
 * Makine durum geçişlerini State deseni üzerinden uygular ve her geçerli geçişte
 * {@code makine_durum_gecmisi} tablosuna bir kayıt yazar.
 */
@Service
public class MakineDurumServisi {

    private final MakineRepository makineRepository;
    private final MakineDurumGecmisiRepository gecmisRepository;

    public MakineDurumServisi(
            MakineRepository makineRepository,
            MakineDurumGecmisiRepository gecmisRepository) {
        this.makineRepository = makineRepository;
        this.gecmisRepository = gecmisRepository;
    }

    /** {@code BOS -> CALISIYOR} geçişini uygular ve geçmiş kaydı ekler. */
    @Transactional
    public MakineDurumu calistir(long makineId, Long degistirenId) {
        Makine makine = makineBul(makineId);
        MakineDurumGecmisi gecmis = makine.calistir(degistirenId);
        makineRepository.save(makine);
        gecmisRepository.save(gecmis);
        return makine.getDurum();
    }

    @Transactional
    public MakineDurumu calistir(long makineId) {
        return calistir(makineId, null);
    }

    /** {@code CALISIYOR -> BOS} geçişini uygular ve geçmiş kaydı ekler. */
    @Transactional
    public MakineDurumu calismayiBitir(long makineId, Long degistirenId) {
        Makine makine = makineBul(makineId);
        MakineDurumGecmisi gecmis = makine.calismayiBitir(degistirenId);
        makineRepository.save(makine);
        gecmisRepository.save(gecmis);
        return makine.getDurum();
    }

    @Transactional
    public MakineDurumu calismayiBitir(long makineId) {
        return calismayiBitir(makineId, null);
    }

    /**
     * Arıza bildirildiğinde çağrılır ({@code BOS -> ARIZALI}).
     * Geçersiz geçişte makine durumu ve geçmişi değiştirilmeden {@link GecersizMakineDurumGecisiException} fırlatır.
     */
    @Transactional
    public MakineDurumu arizaAc(long makineId, Long degistirenId) {
        Makine makine = makineBul(makineId);
        MakineDurumGecmisi gecmis = makine.arizaBildir(degistirenId);
        makineRepository.save(makine);
        gecmisRepository.save(gecmis);
        return makine.getDurum();
    }

    @Transactional
    public MakineDurumu arizaAc(long makineId) {
        return arizaAc(makineId, null);
    }

    /**
     * Bakım tamamlandığında çağrılır ({@code ARIZALI -> BOS}).
     * Varsayılan {@code REQUIRED} yayılımıyla bakım servisinin transaction'ına katılır.
     */
    @Transactional
    public MakineDurumu bakimKapat(long makineId, Long degistirenId) {
        Makine makine = makineBul(makineId);
        MakineDurumGecmisi gecmis = makine.bakimiTamamla(degistirenId);
        makineRepository.save(makine);
        gecmisRepository.save(gecmis);
        return makine.getDurum();
    }

    @Transactional
    public MakineDurumu bakimKapat(long makineId) {
        return bakimKapat(makineId, null);
    }

    @Transactional(readOnly = true)
    public List<MakineDurumGecmisi> gecmisiGetir(long makineId) {
        return gecmisRepository.findByMakineIdOrderByDegisiklikZamaniAscIdAsc(makineId);
    }

    private Makine makineBul(long makineId) {
        return makineRepository.findById(makineId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Makine bulunamadı."));
    }
}
