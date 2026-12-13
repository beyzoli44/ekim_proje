# Facade — Yönetici raporu

`RaporFacade.ozetGetir()`, makine bazında aktif rezervasyon sayısını, açık arıza sayısını ve toplam ceza sayısını tek bir `RaporOzeti` nesnesinde birleştirir. Makine ve ceza sorguları `RaporSorgulari` üzerinden çalışır. Açık arıza sorgusu, Facade oluşturulurken bir `LongSupplier` olarak verilir.

## Rapor özeti

```mermaid
classDiagram
    class RaporFacade {
        +ozetGetir() RaporOzeti
    }
    class RaporSorgulari {
        +makineRezervasyonSayilari() List~MakineRezervasyonSayisi~
        +toplamCezaSayisi() long
    }
    class LongSupplier {
        <<interface>>
        +getAsLong() long
    }
    class RaporOzeti {
        +makineRezervasyonSayilari() List~MakineRezervasyonSayisi~
        +acikArizaSayisi() long
        +toplamCezaSayisi() long
    }
    class MakineRezervasyonSayisi {
        +makineId() long
        +aktifRezervasyonSayisi() long
    }

    RaporFacade --> RaporSorgulari
    RaporFacade --> LongSupplier : açık arıza sorgusu
    RaporFacade ..> RaporOzeti : döndürür
    RaporOzeti --> "0..*" MakineRezervasyonSayisi
```

`makineRezervasyonSayilari` listesinde her öğe bir makineyi temsil eder. Aktif rezervasyonu olmayan makine sıfır değeriyle listede yer alır.

## Gösterim

19. adımın açık arıza sorgusu eklendiğinde Facade'a bu sorguyu verin ve aynı örneği 21. adımda controller'a bağlayın.

```java
RaporFacade facade = new RaporFacade(raporSorgulari, raporSorgulari::acikArizaSayisi);
RaporOzeti ozet = facade.ozetGetir();
```

Birinci makineye ait bir aktif rezervasyon, ikinci makineye ait sıfır aktif rezervasyon, sıfır açık arıza ve bir ceza bulunan demo verisinde dönen özet şu biçimdedir.

```json
{
  "makineRezervasyonSayilari": [
    {"makineId": 1, "aktifRezervasyonSayisi": 1},
    {"makineId": 2, "aktifRezervasyonSayisi": 0}
  ],
  "acikArizaSayisi": 0,
  "toplamCezaSayisi": 1
}
```

21. adımda `GET /api/raporlar/ozet` aynı özeti döndürür. Üç alanı aynı veritabanındaki sorgu sonuçlarıyla karşılaştırın.
