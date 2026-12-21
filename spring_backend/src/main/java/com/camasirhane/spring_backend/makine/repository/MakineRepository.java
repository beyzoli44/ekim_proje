package com.camasirhane.spring_backend.makine.repository;

import com.camasirhane.spring_backend.makine.entity.Makine;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface MakineRepository extends JpaRepository<Makine, Long> {

  @Query(
      """
      select m
      from Makine m
      join fetch m.tur
      where m.camasirhaneId = :camasirhaneId
      order by m.id
      """)
  List<Makine> camasirhaneyeGoreListele(@Param("camasirhaneId") Long camasirhaneId);
}
