package com.camasirhane.spring_backend.kullanici.dto;

public record OturumCevabi(String token, long kullaniciId, String rol, Long camasirhaneId) {}
