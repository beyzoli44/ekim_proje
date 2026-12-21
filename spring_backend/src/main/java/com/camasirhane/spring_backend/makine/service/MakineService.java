package com.camasirhane.spring_backend.makine.service;

import com.camasirhane.spring_backend.makine.dto.MakineCevabi;
import com.camasirhane.spring_backend.makine.repository.MakineRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class MakineService {
  private final MakineRepository makineRepository;

  public MakineService(MakineRepository makineRepository) {
    this.makineRepository = makineRepository;
  }

  public List<MakineCevabi> listele(Long camasirhaneId) {
    return makineRepository.camasirhaneyeGoreListele(camasirhaneId).stream()
        .map(makine ->
            new MakineCevabi(
                makine.getId(), makine.getKod(), makine.getTur().getAd(), makine.getDurum().name()))
        .toList();
  }
}
