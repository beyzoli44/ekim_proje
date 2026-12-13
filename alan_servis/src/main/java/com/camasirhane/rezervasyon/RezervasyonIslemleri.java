package com.camasirhane.rezervasyon;

/** Komutların çağırdığı ve rezervasyon servisinin uyguladığı işlemler. */
public interface RezervasyonIslemleri {

    RezervasyonCevabi olustur(long kullaniciId, long slotId);

    void iptalEt(long kullaniciId, long rezervasyonId);
}
