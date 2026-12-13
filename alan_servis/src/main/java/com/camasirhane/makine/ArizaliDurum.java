package com.camasirhane.makine;

/**
 * {@code ARIZALI} durumundaki makinenin geçiş kuralları: yalnızca bakım tamamlandığında {@code BOS}.
 * {@code ARIZALI -> CALISIYOR} isteği reddedilir, makine durumu ve geçmişi korunur.
 */
public final class ArizaliDurum implements MakineState {

    static final ArizaliDurum ORNEK = new ArizaliDurum();

    private ArizaliDurum() {
    }

    @Override
    public MakineDurumu durum() {
        return MakineDurumu.ARIZALI;
    }

    @Override
    public MakineDurumu calistir() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.ARIZALI, MakineDurumu.CALISIYOR);
    }

    @Override
    public MakineDurumu calismayiBitir() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.ARIZALI, MakineDurumu.BOS);
    }

    @Override
    public MakineDurumu arizaBildir() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.ARIZALI, MakineDurumu.ARIZALI);
    }

    @Override
    public MakineDurumu bakimiTamamla() {
        return MakineDurumu.BOS;
    }
}
