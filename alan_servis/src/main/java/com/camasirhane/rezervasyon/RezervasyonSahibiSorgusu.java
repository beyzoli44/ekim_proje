package com.camasirhane.rezervasyon;

@FunctionalInterface
public interface RezervasyonSahibiSorgusu {

    /** Kayıtlı sahibin kimliğini döndürür. Kayıt bulunamazsa sorgu hata verir. */
    long sahipIdGetir(long rezervasyonId);
}
