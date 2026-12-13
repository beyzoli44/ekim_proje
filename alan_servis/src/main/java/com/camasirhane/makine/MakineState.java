package com.camasirhane.makine;

/** Makinenin izin verilen durum geçişlerini tanımlayan State arayüzü. */
public interface MakineState {

    MakineDurumu durum();

    MakineDurumu calistir();

    MakineDurumu calismayiBitir();

    MakineDurumu arizaBildir();

    MakineDurumu bakimiTamamla();

    static MakineState of(MakineDurumu durum) {
        return switch (durum) {
            case BOS -> BosDurum.ORNEK;
            case CALISIYOR -> CalisiyorDurum.ORNEK;
            case ARIZALI -> ArizaliDurum.ORNEK;
        };
    }
}
