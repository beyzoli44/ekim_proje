package com.camasirhane.ceza;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface CezaRepository extends JpaRepository<Ceza, Long> {

    List<Ceza> findByKullaniciIdOrderByIdDesc(Long kullaniciId);
}
