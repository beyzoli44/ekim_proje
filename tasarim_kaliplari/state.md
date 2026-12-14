# State — Makine durum geçişleri ve geçmiş kaydı

`Makine`, mevcut `MakineDurumu` değerine karşılık gelen `MakineState` uygulamasını (`BosDurum`, `CalisiyorDurum`, `ArizaliDurum`) kullanır. Her somut durum yalnızca izin verilen geçişlere onay verir; geçersiz bir geçişte `GecersizMakineDurumGecisiException` (`409 Conflict`) fırlatılır ve makinenin durumu ile `makine_durum_gecmisi` tablosu değişmeden kalır.

## Kaynak kodda kullanım

- `Makine`, geçiş kararını mevcut duruma devreder ve izin verilen geçişler için geçmiş kaydı oluşturur. [Makine.java:47–70](../alan_servis/src/main/java/com/camasirhane/makine/Makine.java#L47-L70)
- `MakineState.of()` mevcut durum değerini ilgili somut durum nesnesine eşler. [MakineState.java:16–21](../alan_servis/src/main/java/com/camasirhane/makine/MakineState.java#L16-L21)
- Çalıştırma, işi bitirme, arıza açma ve bakım kapatma işlemlerinde servis ilgili geçişi çağırır, ardından makineyi ve geçmişi kaydeder. [MakineDurumServisi.java:31–33](../alan_servis/src/main/java/com/camasirhane/makine/MakineDurumServisi.java#L31-L33), [MakineDurumServisi.java:46–48](../alan_servis/src/main/java/com/camasirhane/makine/MakineDurumServisi.java#L46-L48), [MakineDurumServisi.java:64–66](../alan_servis/src/main/java/com/camasirhane/makine/MakineDurumServisi.java#L64-L66), [MakineDurumServisi.java:82–84](../alan_servis/src/main/java/com/camasirhane/makine/MakineDurumServisi.java#L82-L84)
- Arıza kaydı açıldığında ve bakım tamamlandığında `ArizaServisi` bu geçişleri tetikler. [ArizaServisi.java:32](../alan_servis/src/main/java/com/camasirhane/ariza/ArizaServisi.java#L32), [ArizaServisi.java:43](../alan_servis/src/main/java/com/camasirhane/ariza/ArizaServisi.java#L43)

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
