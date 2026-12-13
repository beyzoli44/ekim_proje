package com.camasirhane.bildirim;

/**
 * Boşalan bir slot için kuyruktan sıradaki öğrenci seçildiğinde yayımlanan alan olayı.
 * <p>
 * Kuyruk servisi bu olayı {@code ApplicationEventPublisher.publishEvent(new SiraGeldi(kullaniciId, slotId))}
 * ile yayımlar; bildirim paketi dinleyerek ilgili öğrenciye tek bir sıra bildirimi kaydeder.
 */
public record SiraGeldi(long kullaniciId, long slotId) {
}
