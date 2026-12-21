package com.camasirhane.spring_backend.kullanici.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record GirisIstegi(
    @NotBlank @Email @Size(max = 254) String eposta, @NotNull @Size(max = 1024) String sifre) {}
