package com.camasirhane.bildirim;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface BildirimRepository extends JpaRepository<Bildirim, Long> {

    boolean existsByKullaniciIdAndSlotIdAndBildirimTuruId(
            Long kullaniciId,
            Long slotId,
            Long bildirimTuruId);

    List<Bildirim> findByKullaniciIdOrderByOlusturmaZamaniDescIdDesc(Long kullaniciId);

    long countByKullaniciIdAndSlotId(Long kullaniciId, Long slotId);
}
