package com.camasirhane.rezervasyon;

public final class RezervasyonOlusturCommand implements RezervasyonCommand<RezervasyonCevabi> {

    private final RezervasyonIslemleri islemler;
    private final long kullaniciId;
    private final long slotId;

    public RezervasyonOlusturCommand(RezervasyonIslemleri islemler, long kullaniciId, long slotId) {
        this.islemler = islemler;
        this.kullaniciId = kullaniciId;
        this.slotId = slotId;
    }

    @Override
    public RezervasyonCevabi calistir() {
        return islemler.olustur(kullaniciId, slotId);
    }
}
