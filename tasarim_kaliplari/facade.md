# Facade — Yönetici raporu

`RaporOzeti`, 20. adımda `RaporFacade.ozetGetir()` metodunun döndüreceği yönetici raporudur. Facade, 19. adımda teslim edilecek makine bazında aktif rezervasyon, açık arıza ve toplam ceza sorgularını bir çağrı altında birleştirecek.

## Rapor özeti

```mermaid
classDiagram
    class RaporOzeti {
        +makineRezervasyonSayilari() List~MakineRezervasyonSayisi~
        +acikArizaSayisi() long
        +toplamCezaSayisi() long
    }
    class MakineRezervasyonSayisi {
        +makineId() long
        +aktifRezervasyonSayisi() long
    }

    RaporOzeti --> "0..*" MakineRezervasyonSayisi
```

`makineRezervasyonSayilari` listesinde her öğe bir makineyi temsil eder. Aktif rezervasyonu olmayan makine sıfır değeriyle listede yer alır.

## Gösterim

19. adımın sorguları bağlandıktan sonra `ozetGetir()` metodunu bir kez çağırın. Birinci makineye ait bir aktif rezervasyon, ikinci makineye ait sıfır aktif rezervasyon, sıfır açık arıza ve bir ceza bulunan demo verisinde dönen özet şu biçimdedir.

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
