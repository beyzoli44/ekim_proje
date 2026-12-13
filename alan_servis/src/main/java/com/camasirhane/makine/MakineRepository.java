package com.camasirhane.makine;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface MakineRepository extends JpaRepository<Makine, Long> {

    @Query("""
            select new com.camasirhane.makine.MakineCevabi(m.id, m.kod, t.ad, m.durum)
            from Makine m join m.tur t
            where m.camasirhaneId = :camasirhaneId
            order by m.id
            """)
    List<MakineCevabi> camasirhaneyeGoreListele(@Param("camasirhaneId") Long camasirhaneId);
}
