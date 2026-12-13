package com.camasirhane.common;

import java.time.Duration;

/** Slot oluşturulurken kullanılan ortak süre ayarı. */
public final class SlotYapilandirmasi {

    private static final SlotYapilandirmasi ORNEK = new SlotYapilandirmasi();

    private final Duration varsayilanSlotSuresi = Duration.ofMinutes(60);

    private SlotYapilandirmasi() {
    }

    public static SlotYapilandirmasi ornek() {
        return ORNEK;
    }

    public Duration varsayilanSlotSuresi() {
        return varsayilanSlotSuresi;
    }
}
