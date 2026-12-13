package com.camasirhane.kuyruk;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Component;

/**
 * Öncelik tabanlı seçim stratejisi: önce yüksek {@code oncelik}, eşitlikte en eski
 * {@code katilmaZamani}, zaman da eşitse küçük kayıt kimliği ({@code id}) seçilir.
 */
@Component
public final class OncelikStratejisi implements KuyrukSecimStratejisi {

    private static final Comparator<BeklemeKaydi> SIRALAMA = Comparator
            .comparingInt(BeklemeKaydi::getOncelik).reversed()
            .thenComparing(kayit -> kayit.getKatilmaZamani().toInstant())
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
