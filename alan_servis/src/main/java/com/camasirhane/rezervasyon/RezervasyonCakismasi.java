package com.camasirhane.rezervasyon;

final class RezervasyonCakismasi extends RuntimeException {
    private final String kod;

    RezervasyonCakismasi(String kod) {
        super(kod);
        this.kod = kod;
    }

    String kod() { return kod; }
}
