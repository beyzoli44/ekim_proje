# Singleton — Varsayılan slot süresi

`SlotYapilandirmasi`, `common` paketinde 60 dakikalık varsayılan slot süresini tutar. Sınıfın kurucusu özeldir. `ornek()` her çağrıda aynı değişmez yapılandırma nesnesini döndürür.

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
