package com.camasirhane.makine;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface MakineDurumGecmisiRepository extends JpaRepository<MakineDurumGecmisi, Long> {

    List<MakineDurumGecmisi> findByMakineIdOrderByDegisiklikZamaniAscIdAsc(Long makineId);
}
