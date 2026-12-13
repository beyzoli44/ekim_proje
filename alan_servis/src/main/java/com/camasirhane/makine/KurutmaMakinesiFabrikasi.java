package com.camasirhane.makine;

/** Kurutma makinesi üreten somut fabrika. */
public final class KurutmaMakinesiFabrikasi extends MakineFabrikasi {

    @Override
    public MakineTipi tipOlustur() {
        return new KurutmaMakinesi();
    }
}
