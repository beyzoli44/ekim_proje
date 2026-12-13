package com.camasirhane.kuyruk;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

/** Öğrenci aynı slotta zaten bekliyor. */
public class ZatenKuyruktaException extends ResponseStatusException {

    public static final String KOD = "ZATEN_KUYRUKTA";

    public ZatenKuyruktaException(Throwable neden) {
        super(HttpStatus.CONFLICT, KOD, neden);
    }
}
