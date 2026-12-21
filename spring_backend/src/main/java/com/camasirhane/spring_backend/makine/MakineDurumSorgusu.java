package com.camasirhane.spring_backend.makine;

import com.camasirhane.spring_backend.makine.entity.MakineDurumu;
import com.camasirhane.spring_backend.makine.repository.MakineRepository;
import org.springframework.stereotype.Service;

@Service
public class MakineDurumSorgusu {

  public enum Sonuc {
    BULUNAMADI,
    ARIZALI,
    SLOT_SORGULANABILIR
  }

  private final MakineRepository makineRepository;

  public MakineDurumSorgusu(MakineRepository makineRepository) {
    this.makineRepository = makineRepository;
  }

  public Sonuc slotSorgulamaDurumu(Long makineId) {
    return makineRepository
        .findById(makineId)
        .map(makine ->
            makine.getDurum() == MakineDurumu.ARIZALI ? Sonuc.ARIZALI : Sonuc.SLOT_SORGULANABILIR)
        .orElse(Sonuc.BULUNAMADI);
  }
}
