package com.camasirhane.kuyruk;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;

import org.springframework.context.annotation.Primary;
import org.springframework.stereotype.Component;

/**
 * Üretimde kullanılan varsayılan seçim stratejisi: en eski {@code katilmaZamani} kazanır.
 * Katılma zamanı eşitse küçük kayıt kimliği ({@code id}) seçilir.
 */
@Component
@Primary
public final class GelisSirasiStratejisi implements KuyrukSecimStratejisi {

    private static final Comparator<BeklemeKaydi> SIRALAMA = Comparator
            .comparing((BeklemeKaydi kayit) -> kayit.getKatilmaZamani().toInstant())
            .thenComparing(BeklemeKaydi::getId, Comparator.nullsLast(Long::compareTo));

    @Override
    public Optional<BeklemeKaydi> siradakiniSec(List<BeklemeKaydi> kayitlar) {
        if (kayitlar == null || kayitlar.isEmpty()) {
            return Optional.empty();
        }
        return kayitlar.stream()
                .filter(kayit -> kayit.getDurum() == BeklemeDurumu.BEKLIYOR)
                .min(SIRALAMA);
    }
}
