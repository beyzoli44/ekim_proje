package com.camasirhane.spring_backend.rezervasyon.service;

import com.camasirhane.spring_backend.rezervasyon.dto.SlotCevabi;
import com.camasirhane.spring_backend.makine.MakineDurumSorgusu;
import com.camasirhane.spring_backend.rezervasyon.repository.SlotRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.List;

@Service
public class SlotService {

  private static final ZoneId ISTANBUL = ZoneId.of("Europe/Istanbul");

  private final MakineDurumSorgusu makineDurumSorgusu;
  private final SlotRepository slotRepository;

  public SlotService(MakineDurumSorgusu makineDurumSorgusu, SlotRepository slotRepository) {
    this.makineDurumSorgusu = makineDurumSorgusu;
    this.slotRepository = slotRepository;
  }

  @Transactional(readOnly = true)
  public List<SlotCevabi> bosSlotlariListele(Long makineId, LocalDate tarih) {
    var durum = makineDurumSorgusu.slotSorgulamaDurumu(makineId);

    if (durum == MakineDurumSorgusu.Sonuc.BULUNAMADI)
      throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Makine bulunamadı");

    if (durum == MakineDurumSorgusu.Sonuc.ARIZALI) return List.of();

    OffsetDateTime gunBaslangici = tarih.atStartOfDay(ISTANBUL).toOffsetDateTime();
    OffsetDateTime ertesiGunBaslangici =
        tarih.plusDays(1).atStartOfDay(ISTANBUL).toOffsetDateTime();

    return slotRepository.bosSlotlariListele(makineId, gunBaslangici, ertesiGunBaslangici).stream()
        .map(slot -> new SlotCevabi(slot.getId(), slot.getBaslangic(), slot.getBitis()))
        .toList();
  }
}
