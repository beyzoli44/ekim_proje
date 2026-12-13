package com.camasirhane.rezervasyon;

/** Rezervasyon isteğini çalıştıran komut. {@code Void}, gövdesiz sonucu temsil eder. */
public interface RezervasyonCommand<Sonuc> {

    Sonuc calistir();
}
