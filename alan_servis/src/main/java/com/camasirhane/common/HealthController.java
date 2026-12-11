package com.camasirhane.common;

import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Uygulamanın ayakta olup olmadığını kontrol etmek için kullanılan basit endpoint.
 * <p>
 * Kurulumu yeni yapan bir ekip üyesi, uygulamayı çalıştırdıktan sonra tarayıcıda
 * http://localhost:8080/api/health adresini açar. {"status":"UP"} cevabı geliyorsa
 * kurulum doğru yapılmış demektir.
 */
@RestController
@RequestMapping("/api")
public class HealthController {

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "UP");
    }
}
