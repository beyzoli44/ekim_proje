package com.camasirhane.rezervasyon;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface SlotRepository extends JpaRepository<Slot, Long> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from Slot s where s.id = :id")
    Optional<Slot> kilitle(@Param("id") long id);

    @Query("""
            select s from Slot s
            where s.makineId = :makineId and s.baslangic >= :baslangic and s.baslangic < :bitis
              and not exists (select r.id from Rezervasyon r where r.slot = s and r.durum = 'AKTIF')
            order by s.baslangic, s.id
            """)
    List<Slot> bosSlotlar(@Param("makineId") long makineId,
                         @Param("baslangic") OffsetDateTime baslangic,
                         @Param("bitis") OffsetDateTime bitis);
}
