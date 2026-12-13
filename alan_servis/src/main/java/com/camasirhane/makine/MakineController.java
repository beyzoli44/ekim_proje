package com.camasirhane.makine;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/makineler")
public class MakineController {

    private final MakineRepository makineler;

    public MakineController(MakineRepository makineler) {
        this.makineler = makineler;
    }

    @GetMapping
    public List<MakineCevabi> listele(@RequestParam("camasirhaneId") Long camasirhaneId) {
        return makineler.camasirhaneyeGoreListele(camasirhaneId);
    }
}
