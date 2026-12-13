package com.camasirhane.rezervasyon;

public final class RezervasyonIptalCommand implements RezervasyonCommand<Void> {

    private final RezervasyonIslemleri islemler;
    private final long kullaniciId;
    private final long rezervasyonId;

    public RezervasyonIptalCommand(RezervasyonIslemleri islemler, long kullaniciId, long rezervasyonId) {
        this.islemler = islemler;
        this.kullaniciId = kullaniciId;
        this.rezervasyonId = rezervasyonId;
    }

    @Override
    public Void calistir() {
        islemler.iptalEt(kullaniciId, rezervasyonId);
        return null;
    }

    long kullaniciId() {
        return kullaniciId;
    }

    long rezervasyonId() {
        return rezervasyonId;
    }
}
