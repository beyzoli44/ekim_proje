package com.camasirhane.makine;

/**
 * Makine türüne göre nesne üretimini alt sınıflara bırakan Factory Method soyut üreticisi.
 */
public abstract class MakineFabrikasi {

    /** Alt sınıfların kendi makine tipini döndürdüğü fabrika metodu. */
    public abstract MakineTipi tipOlustur();

    public final MakineTuru turOlustur() {
        return tipOlustur().turEntityOlustur();
    }

    public final Makine makineOlustur(Long camasirhaneId, String kod) {
        return new Makine(camasirhaneId, turOlustur(), kod);
    }
}
