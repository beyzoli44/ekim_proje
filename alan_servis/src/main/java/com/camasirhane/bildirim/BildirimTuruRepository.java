package com.camasirhane.bildirim;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

public interface BildirimTuruRepository extends JpaRepository<BildirimTuru, Long> {

    Optional<BildirimTuru> findByKod(String kod);
}
