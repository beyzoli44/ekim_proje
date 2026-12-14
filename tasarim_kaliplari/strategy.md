# Strategy — Bekleme kuyruğunda sıradaki öğrenciyi seçme

`KuyrukSecimStratejisi`, boşalan bir slot için bekleyen öğrenciler arasından sıradakini seçen ortak arayüzdür. İki somut kural tanımlıdır:

- `GelisSirasiStratejisi` (`@Primary`, üretimde kullanılan kural): En eski `katilmaZamani` kaydını seçer. Zaman eşitse küçük `id` kazanır.
- `OncelikStratejisi`: Önce yüksek `oncelik` değerini, öncelik eşitse en eski `katilmaZamani` kaydını, zaman da eşitse küçük `id` kaydını seçer.

`KuyrukSecici`, seçimi tanımlı stratejiye devreden bağlam sınıfıdır. Her iki strateji yalnızca `BEKLIYOR` durumundaki kayıtları değerlendirir.

## Kaynak kodda kullanım

- Boşalan slot için `KuyrukServisi`, bekleyen kayıtlarla `KuyrukSecici.siradakiniSec()` metodunu çağırır. [KuyrukServisi.java:84–87](../alan_servis/src/main/java/com/camasirhane/kuyruk/KuyrukServisi.java#L84-L87)
- `KuyrukSecici` seçimi varsayılan stratejiye devreder. `@Primary` ile bağlanan geliş sırası stratejisi uygulamadaki seçim kuralıdır. [KuyrukSecici.java:22–23](../alan_servis/src/main/java/com/camasirhane/kuyruk/KuyrukSecici.java#L22-L23), [GelisSirasiStratejisi.java:15–29](../alan_servis/src/main/java/com/camasirhane/kuyruk/GelisSirasiStratejisi.java#L15-L29)
- Öncelik kuralı alternatif bir strateji olarak tanımlıdır. Seçicinin ikinci metodu, açıkça verilen stratejiyi çalıştırır. [OncelikStratejisi.java:14–28](../alan_servis/src/main/java/com/camasirhane/kuyruk/OncelikStratejisi.java#L14-L28), [KuyrukSecici.java:27–28](../alan_servis/src/main/java/com/camasirhane/kuyruk/KuyrukSecici.java#L27-L28)

## Sınıf diyagramı

```mermaid
classDiagram
    class KuyrukSecimStratejisi {
        <<interface>>
        +siradakiniSec(List~BeklemeKaydi~ kayitlar) Optional~BeklemeKaydi~
    }
    class GelisSirasiStratejisi {
        +siradakiniSec(List~BeklemeKaydi~ kayitlar) Optional~BeklemeKaydi~
    }
    class OncelikStratejisi {
        +siradakiniSec(List~BeklemeKaydi~ kayitlar) Optional~BeklemeKaydi~
    }
    class KuyrukSecici {
        -KuyrukSecimStratejisi varsayilanStrateji
        +siradakiniSec(List~BeklemeKaydi~ kayitlar) Optional~BeklemeKaydi~
        +siradakiniSec(List~BeklemeKaydi~ kayitlar, KuyrukSecimStratejisi strateji) Optional~BeklemeKaydi~
    }
    class BeklemeKaydi {
        -Long id
        -Long slotId
        -Long kullaniciId
        -OffsetDateTime katilmaZamani
        -int oncelik
        -BeklemeDurumu durum
    }

    KuyrukSecimStratejisi <|.. GelisSirasiStratejisi
    KuyrukSecimStratejisi <|.. OncelikStratejisi
    KuyrukSecici --> KuyrukSecimStratejisi
    KuyrukSecimStratejisi ..> BeklemeKaydi : seçer
```

## Üretimde kullanım (17. adım — Rana)

`GelisSirasiStratejisi` `@Primary` olarak işaretlidir. `KuyrukServisi` içine `KuyrukSecici` (veya doğrudan `KuyrukSecimStratejisi`) enjekte edilerek üretimde geliş sırası stratejisi çağrılır:

```java
// SlotBosaldi olayında ilgili slotun BEKLIYOR kayıtları okunur:
Optional<BeklemeKaydi> secilen = kuyrukSecici.siradakiniSec(bekleyenler);
// Seçilen kayıt varsa durumu BILDIRILDI yapılır ve olay yayımlanır:
// eventPublisher.publishEvent(new SiraGeldi(kayit.getKullaniciId(), kayit.getSlotId()));
```

## Gösterim (üç örnek kayıtla farklı seçim)

Aynı `1001` slotunda `BEKLIYOR` durumundaki üç örnek kayıt oluşturun:

| Kayıt `id` | Öğrenci `kullaniciId` | `katilmaZamani` | `oncelik` |
|---|---|---|---|
| `10` | `102` (B) | `2026-12-14T09:00:00+03:00` | `0` |
| `11` | `104` (C) | `2026-12-14T09:05:00+03:00` | `2` |
| `12` | `105` (D) | `2026-12-14T09:05:00+03:00` | `2` |

```java
List<BeklemeKaydi> adaylar = List.of(
        BeklemeKaydi.ornek(10L, 1001L, 102L, OffsetDateTime.parse("2026-12-14T09:00:00+03:00"), 0),
        BeklemeKaydi.ornek(11L, 1001L, 104L, OffsetDateTime.parse("2026-12-14T09:05:00+03:00"), 2),
        BeklemeKaydi.ornek(12L, 1001L, 105L, OffsetDateTime.parse("2026-12-14T09:05:00+03:00"), 2)
);

Optional<BeklemeKaydi> gelisSecimi = new GelisSirasiStratejisi().siradakiniSec(adaylar);
Optional<BeklemeKaydi> oncelikSecimi = new OncelikStratejisi().siradakiniSec(adaylar);
```

1. `GelisSirasiStratejisi` en eski zamanlı kayıt olan **`id=10` (öğrenci `102`)** kaydını seçer.
2. `OncelikStratejisi` en yüksek önceliğe (`2`) sahip `11` ve `12` kayıtlarını karşılaştırır; katılma zamanları eşit olduğu için küçük kayıt kimliğine sahip **`id=11` (öğrenci `104`)** kaydını seçer.
3. Böylece aynı üç kayıt üzerinde iki strateji farklı öğrenci seçer ve eşitlik kuralı (`küçük id`) doğrulanır.
