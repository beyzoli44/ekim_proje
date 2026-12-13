package com.camasirhane.makine;

/** {@code BOS} durumundaki makinenin geçiş kuralları: {@code CALISIYOR} veya {@code ARIZALI}. */
public final class BosDurum implements MakineState {

    static final BosDurum ORNEK = new BosDurum();

    private BosDurum() {
    }

    @Override
    public MakineDurumu durum() {
        return MakineDurumu.BOS;
    }

    @Override
    public MakineDurumu calistir() {
        return MakineDurumu.CALISIYOR;
    }

    @Override
    public MakineDurumu calismayiBitir() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.BOS, MakineDurumu.BOS);
    }

    @Override
    public MakineDurumu arizaBildir() {
        return MakineDurumu.ARIZALI;
    }

    @Override
    public MakineDurumu bakimiTamamla() {
        throw new GecersizMakineDurumGecisiException(MakineDurumu.BOS, MakineDurumu.BOS);
    }
}
