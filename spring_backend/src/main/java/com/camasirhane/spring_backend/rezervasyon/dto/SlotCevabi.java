package com.camasirhane.spring_backend.rezervasyon.dto;

import java.time.OffsetDateTime;

public record SlotCevabi(Long id, OffsetDateTime baslangic, OffsetDateTime bitis) {}
