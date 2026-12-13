package com.camasirhane.kuyruk;

import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Component;

/**
 * Bekleme kuyruğunda seçimi tanımlı {@link KuyrukSecimStratejisi} uygulamasına devreden bağlam sınıfı.
 * Spring varsayılan olarak {@link GelisSirasiStratejisi} bileşenini enjekte eder.
 */
@Component
public class KuyrukSecici {

    private final KuyrukSecimStratejisi varsayilanStrateji;

    public KuyrukSecici(KuyrukSecimStratejisi varsayilanStrateji) {
        this.varsayilanStrateji = varsayilanStrateji;
    }

    /** Üretimdeki varsayılan strateji (geliş sırası) ile sıradaki kaydı seçer. */
    public Optional<BeklemeKaydi> siradakiniSec(List<BeklemeKaydi> kayitlar) {
        return varsayilanStrateji.siradakiniSec(kayitlar);
    }

    /** Verilen strateji ile sıradaki kaydı seçer. */
    public Optional<BeklemeKaydi> siradakiniSec(List<BeklemeKaydi> kayitlar, KuyrukSecimStratejisi strateji) {
        return strateji.siradakiniSec(kayitlar);
    }
}
