# Facade — Yönetici raporu

`RaporFacade.ozetGetir()`, makine bazında aktif rezervasyon sayısını, açık arıza sayısını ve toplam ceza sayısını tek bir `RaporOzeti` nesnesinde birleştirir. `RaporFacade` bir Spring servisidir ve üç sorguyu `RaporSorgulari` üzerinden çalıştırır.

## Kaynak kodda kullanım

- `GET /api/raporlar/ozet` için controller, yönetici rolünü doğruladıktan sonra Facade'ı tek çağrıyla kullanır. [RaporController.java:23–27](../alan_servis/src/main/java/com/camasirhane/rapor/RaporController.java#L23-L27)
- Facade, üç sorgunun sonucunu tek bir `RaporOzeti` nesnesinde birleştirir. [RaporFacade.java:15–19](../alan_servis/src/main/java/com/camasirhane/rapor/RaporFacade.java#L15-L19)

## Rapor özeti

```mermaid
classDiagram
    class RaporFacade {
        +ozetGetir() RaporOzeti
    }
    class RaporSorgulari {
        +makineRezervasyonSayilari() List~MakineRezervasyonSayisi~
        +acikArizaSayisi() long
        +toplamCezaSayisi() long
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
    RaporFacade ..> RaporOzeti : döndürür
    RaporOzeti --> "0..*" MakineRezervasyonSayisi
```

`makineRezervasyonSayilari` listesinde her öğe bir makineyi temsil eder. Aktif rezervasyonu olmayan makine sıfır değeriyle listede yer alır.

## Gösterim

21. adımda `RaporFacade` bean'ini controller'ın kurucusuna enjekte edin ve özeti tek çağrıyla alın.

```java
RaporOzeti ozet = raporFacade.ozetGetir();
```

Birinci makine için bir, ikinci makine için sıfır aktif rezervasyon bulunan yerel provada bir açık arıza, bir kapalı arıza ve bir ceza kullanıldı. `ozetGetir()` şu sonucu verdi.

```json
{
  "makineRezervasyonSayilari": [
    {"makineId": 1, "aktifRezervasyonSayisi": 1},
    {"makineId": 2, "aktifRezervasyonSayisi": 0}
  ],
  "acikArizaSayisi": 1,
  "toplamCezaSayisi": 1
}
```

21. adımda `GET /api/raporlar/ozet` aynı özeti döndürür. Üç alanı aynı veritabanındaki sorgu sonuçlarıyla karşılaştırın.
