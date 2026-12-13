# State — Makine durum geçişleri ve geçmiş kaydı

`Makine`, mevcut `MakineDurumu` değerine karşılık gelen `MakineState` uygulamasını (`BosDurum`, `CalisiyorDurum`, `ArizaliDurum`) kullanır. Her somut durum yalnızca izin verilen geçişlere onay verir; geçersiz bir geçişte `GecersizMakineDurumGecisiException` (`409 Conflict`) fırlatılır ve makinenin durumu ile `makine_durum_gecmisi` tablosu değişmeden kalır.

## Sınıf diyagramı

```mermaid
classDiagram
    class MakineState {
        <<interface>>
        +durum() MakineDurumu
        +calistir() MakineDurumu
        +calismayiBitir() MakineDurumu
        +arizaBildir() MakineDurumu
        +bakimiTamamla() MakineDurumu
        +of(MakineDurumu durum)$ MakineState
    }
    class BosDurum {
        +calistir() MakineDurumu
        +arizaBildir() MakineDurumu
    }
    class CalisiyorDurum {
        +calismayiBitir() MakineDurumu
    }
    class ArizaliDurum {
        +bakimiTamamla() MakineDurumu
    }
    class Makine {
        -Long id
        -MakineDurumu durum
        +calistir(Long degistirenId) MakineDurumGecmisi
        +calismayiBitir(Long degistirenId) MakineDurumGecmisi
        +arizaBildir(Long degistirenId) MakineDurumGecmisi
        +bakimiTamamla(Long degistirenId) MakineDurumGecmisi
    }
    class MakineDurumServisi {
        +calistir(long makineId, Long degistirenId) MakineDurumu
        +calismayiBitir(long makineId, Long degistirenId) MakineDurumu
        +arizaAc(long makineId, Long degistirenId) MakineDurumu
        +bakimKapat(long makineId, Long degistirenId) MakineDurumu
        +gecmisiGetir(long makineId) List~MakineDurumGecmisi~
    }
    class MakineDurumGecmisi {
        -Long makineId
        -MakineDurumu oncekiDurum
        -MakineDurumu yeniDurum
        -LocalDateTime degisiklikZamani
        -Long degistirenId
    }

    MakineState <|.. BosDurum
    MakineState <|.. CalisiyorDurum
    MakineState <|.. ArizaliDurum
    Makine --> MakineState : geçişi devreder
    Makine ..> MakineDurumGecmisi : üretir
    MakineDurumServisi --> Makine
    MakineDurumServisi --> MakineDurumGecmisiRepository
```

## Durum geçiş diyagramı

```mermaid
stateDiagram-v2
    [*] --> BOS
    BOS --> CALISIYOR : calistir()
    CALISIYOR --> BOS : calismayiBitir()
    BOS --> ARIZALI : arizaBildir() / arizaAc()
    ARIZALI --> BOS : bakimiTamamla() / bakimKapat()
```

> `ARIZALI → CALISIYOR` geçişi yasaktır. `ArizaliDurum.calistir()` çağrısı `GecersizMakineDurumGecisiException` fırlatır; makine `ARIZALI` kalır ve geçmişe yeni satır eklenmez.

## Arıza ve bakım servisi için metot imzaları (18. adım)

`com.camasirhane.makine.MakineDurumServisi` bir Spring `@Service` bileşenidir. `bakimKapat` varsayılan `REQUIRED` transaction yayılımıyla çağrıldığı servis transaction'ına katılır.

```java
// POST /api/arizalar içinde (BOS -> ARIZALI)
MakineDurumu arizaAc(long makineId, Long degistirenId);
MakineDurumu arizaAc(long makineId);

// POST /api/arizalar/{id}/bakim içinde, bakım prosedürüyle aynı transaction'da (ARIZALI -> BOS)
MakineDurumu bakimKapat(long makineId, Long degistirenId);
MakineDurumu bakimKapat(long makineId);
```

## Gösterim

1. `BOS` durumundaki makine `1` için `calistir(1L, 101L)` ve ardından `calismayiBitir(1L, 101L)` çağrılarını yapın. Makinenin `BOS → CALISIYOR → BOS` geçişlerini tamamladığını ve `makine_durum_gecmisi` tablosuna iki satır yazıldığını gösterin.
2. `arizaAc(1L, 101L)` ile makineyi `ARIZALI` durumuna alın; geçmişe `BOS → ARIZALI` satırı eklenir.
3. Makine `ARIZALI` iken `calistir(1L, 101L)` çağrısını deneyin. `GecersizMakineDurumGecisiException` (`409`) fırlatıldığını, makinenin `ARIZALI` kaldığını ve geçmiş satır sayısının değişmediğini gösterin.
4. `bakimKapat(1L, 103L)` çağrısıyla makinenin `ARIZALI → BOS` durumuna geçtiğini ve geçmişe son kaydın eklendiğini doğrulayın.
