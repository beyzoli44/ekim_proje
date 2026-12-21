package com.camasirhane.spring_backend.rezervasyon.repository;

import com.camasirhane.spring_backend.rezervasyon.entity.Slot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.NativeQuery;
import org.springframework.data.repository.query.Param;

import java.time.OffsetDateTime;
import java.util.List;

public interface SlotRepository extends JpaRepository<Slot, Long> {

  @NativeQuery(
      """
      select s.id, s.makine_id, s.baslangic, s.bitis
      from slot s
      where s.makine_id = :makineId
        and s.baslangic >= :gunBaslangici
        and s.baslangic < :ertesiGunBaslangici
        and not exists (
            select 1
            from rezervasyon r
            where r.slot_id = s.id
              and r.durum = 'AKTIF'
        )
      order by s.baslangic, s.id
      """)
  List<Slot> bosSlotlariListele(
      @Param("makineId") Long makineId,
      @Param("gunBaslangici") OffsetDateTime gunBaslangici,
      @Param("ertesiGunBaslangici") OffsetDateTime ertesiGunBaslangici);
}
