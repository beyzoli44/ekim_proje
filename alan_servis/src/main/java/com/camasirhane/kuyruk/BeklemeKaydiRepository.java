package com.camasirhane.kuyruk;

import java.util.List;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

public interface BeklemeKaydiRepository extends JpaRepository<BeklemeKaydi, Long> {

    List<BeklemeKaydi> findByKullaniciIdAndDurumOrderById(Long kullaniciId, BeklemeDurumu durum);

    /** Aynı slot için eşzamanlı iki seçimin aynı kaydı almaması için satırları kilitler. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    List<BeklemeKaydi> findBySlotIdAndDurumOrderById(Long slotId, BeklemeDurumu durum);
}
