package com.camasirhane.makine;

/** {@code CALISIYOR} durumundaki makinenin geçiş kuralları: yalnızca {@code BOS}. */
public final class CalisiyorDurum implements MakineState {

    static final CalisiyorDurum ORNEK = new CalisiyorDurum();

    private CalisiyorDurum() {
    }

    @Override
    public MakineDurumu durum() {
        return MakineDurumu.CALISIYOR;
    }

    @Override
    public MakineDurumu calistir() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.CALISIYOR, MakineDurumu.CALISIYOR);
    }

    @Override
    public MakineDurumu calismayiBitir() {
        return MakineDurumu.BOS;
    }

    @Override
    public MakineDurumu arizaBildir() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.CALISIYOR, MakineDurumu.ARIZALI);
    }

    @Override
    public MakineDurumu bakimiTamamla() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.CALISIYOR, MakineDurumu.BOS);
    }
}
