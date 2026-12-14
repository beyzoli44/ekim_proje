# Factory Method — Çamaşır ve kurutma makinesi üretimi

`MakineFabrikasi`, makine türüne göre nesne üretimini alt sınıflara bırakan soyut üreticidir. `CamasirMakinesiFabrikasi` ve `KurutmaMakinesiFabrikasi`, `tipOlustur()` fabrika metodunu uygulayarak sırasıyla `CamasirMakinesi` (`CAMASIR`) ve `KurutmaMakinesi` (`KURUTMA`) ürünlerini döndürür. Üst sınıftaki `turOlustur()` ve `makineOlustur(camasirhaneId, kod)` metotları somut sınıfa bağlı kalmadan `MakineTuru` ve başlangıç durumu `BOS` olan `Makine` nesnesini kurar.

## Kaynak kodda kullanım

- Soyut fabrika `tipOlustur()` metodunu tanımlar. `makineOlustur()` içinden çağrılan `turOlustur()`, türü oluşturmak için bu metoda başvurur. [MakineFabrikasi.java:9–16](../alan_servis/src/main/java/com/camasirhane/makine/MakineFabrikasi.java#L9-L16)
- Somut fabrikalar `tipOlustur()` içinde kendi ürünlerini oluşturur. [CamasirMakinesiFabrikasi.java:7–8](../alan_servis/src/main/java/com/camasirhane/makine/CamasirMakinesiFabrikasi.java#L7-L8), [KurutmaMakinesiFabrikasi.java:7–8](../alan_servis/src/main/java/com/camasirhane/makine/KurutmaMakinesiFabrikasi.java#L7-L8)

Bu fabrikaları çağıran bir uygulama akışı henüz yok. Aşağıdaki örnek, bir istemcinin fabrikaları nasıl çağırabileceğini gösterir.

```mermaid
classDiagram
    class MakineTipi {
        <<interface>>
        +ad() String
        +kapasiteKg() BigDecimal
        +varsayilanSureDk() int
        +slotSuresiDk() int
        +ucret() BigDecimal
        +turEntityOlustur() MakineTuru
    }
    class CamasirMakinesi {
        +ad() String
        +kapasiteKg() BigDecimal
        +varsayilanSureDk() int
        +slotSuresiDk() int
        +ucret() BigDecimal
    }
    class KurutmaMakinesi {
        +ad() String
        +kapasiteKg() BigDecimal
        +varsayilanSureDk() int
        +slotSuresiDk() int
        +ucret() BigDecimal
    }
    class MakineFabrikasi {
        <<abstract>>
        +tipOlustur()* MakineTipi
        +turOlustur() MakineTuru
        +makineOlustur(Long camasirhaneId, String kod) Makine
    }
    class CamasirMakinesiFabrikasi {
        +tipOlustur() MakineTipi
    }
    class KurutmaMakinesiFabrikasi {
        +tipOlustur() MakineTipi
    }
    class Makine {
        -Long camasirhaneId
        -MakineTuru tur
        -String kod
        -MakineDurumu durum
    }

    MakineTipi <|.. CamasirMakinesi
    MakineTipi <|.. KurutmaMakinesi
    MakineFabrikasi <|-- CamasirMakinesiFabrikasi
    MakineFabrikasi <|-- KurutmaMakinesiFabrikasi
    CamasirMakinesiFabrikasi ..> CamasirMakinesi : oluşturur
    KurutmaMakinesiFabrikasi ..> KurutmaMakinesi : oluşturur
    MakineFabrikasi ..> MakineTipi
    MakineFabrikasi ..> Makine : oluşturur
```

## Kullanım örneği

```java
MakineFabrikasi camasirFabrikasi = new CamasirMakinesiFabrikasi();
Makine camasirMakinesi = camasirFabrikasi.makineOlustur(1L, "CM-01");

MakineFabrikasi kurutmaFabrikasi = new KurutmaMakinesiFabrikasi();
Makine kurutmaMakinesi = kurutmaFabrikasi.makineOlustur(1L, "KM-01");
```

## Gösterim

1. `new CamasirMakinesiFabrikasi().makineOlustur(1L, "CM-01")` çağrısını yapın. Dönen makinenin tür adının `CAMASIR`, kapasitesinin `8.0` kg, slot süresinin `60` dk ve başlangıç durumunun `BOS` olduğunu gösterin.
2. `new KurutmaMakinesiFabrikasi().makineOlustur(1L, "KM-01")` çağrısını yapın. Dönen makinenin tür adının `KURUTMA`, kapasitesinin `7.0` kg, slot süresinin `60` dk ve başlangıç durumunun `BOS` olduğunu gösterin.
3. İstemcinin yalnızca `MakineFabrikasi` ve `MakineTipi` arayüzlerine bağımlı kaldığını, yeni bir makine türü eklemek için yeni bir alt fabrika sınıfının yeterli olduğunu vurgulayın.
