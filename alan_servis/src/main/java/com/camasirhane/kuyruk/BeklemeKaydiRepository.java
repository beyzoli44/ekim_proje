package com.camasirhane.kuyruk;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface BeklemeKaydiRepository extends JpaRepository<BeklemeKaydi, Long> {

    List<BeklemeKaydi> findByKullaniciIdAndDurumOrderById(Long kullaniciId, BeklemeDurumu durum);
}
