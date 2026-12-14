# Singleton — Varsayılan slot süresi

`SlotYapilandirmasi`, `common` paketinde 60 dakikalık varsayılan slot süresini tutar. Sınıfın kurucusu özeldir. `ornek()` her çağrıda aynı değişmez yapılandırma nesnesini döndürür.

## Kaynak kodda kullanım

- `Slot` kurucusu, bitiş saatini hesaplarken varsayılan süreyi `SlotYapilandirmasi.ornek()` üzerinden alır. [Slot.java:24](../alan_servis/src/main/java/com/camasirhane/rezervasyon/Slot.java#L24)
- Rezervasyon servisinin `slotOlustur()` metodu bu kurucuyu çağırır. [RezervasyonServisi.java:45](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonServisi.java#L45)
- Tek örnek `ORNEK` alanında tutulur. Özel kurucu ve `ornek()` metodu aynı sınıftadır. [SlotYapilandirmasi.java:8–16](../alan_servis/src/main/java/com/camasirhane/common/SlotYapilandirmasi.java#L8-L16)

```mermaid
classDiagram
    class SlotYapilandirmasi {
        -SlotYapilandirmasi ORNEK$
        -Duration varsayilanSlotSuresi
        -SlotYapilandirmasi()
        +ornek() SlotYapilandirmasi$
        +varsayilanSlotSuresi() Duration
    }
```

13. adımda slot oluşturulurken bitiş, başlangıca yapılandırmadaki süre eklenerek hesaplanır.

```java
var sure = SlotYapilandirmasi.ornek().varsayilanSlotSuresi();
var bitis = baslangic.plus(sure);
```

## Gösterim

1. `SlotYapilandirmasi.ornek()` çağrısını iki kez yapın ve `==` ile aynı nesnenin döndüğünü gösterin.
2. Başlangıcı `10.00` olan bir slot için ayarı kullanarak bitişi hesaplayın. Sonuç `11.00` olur.
