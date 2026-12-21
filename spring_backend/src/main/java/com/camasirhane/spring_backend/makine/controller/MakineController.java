package com.camasirhane.spring_backend.makine.controller;

import com.camasirhane.spring_backend.makine.dto.MakineCevabi;
import com.camasirhane.spring_backend.makine.service.MakineService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class MakineController {
  private final MakineService makineService;

  public MakineController(MakineService makineService) {
    this.makineService = makineService;
  }

  @GetMapping("/api/makineler")
  public List<MakineCevabi> listele(@RequestParam("camasirhaneId") Long camasirhaneId) {
    return makineService.listele(camasirhaneId);
  }
}
