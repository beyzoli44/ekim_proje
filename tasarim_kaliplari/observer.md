# Observer — Sıra geldiğinde öğrenciye bildirim yazma

`SiraGeldi(kullaniciId, slotId)`, boşalan bir slot için kuyruktan sıradaki öğrenci seçildiğinde `KuyrukServisi` tarafından `ApplicationEventPublisher` üzerinden yayımlanan alan olayıdır. `SiraBildirimiGozlemcisi`, `SiraGeldiGozlemcisi` arayüzünü uygular ve `@EventListener` ile olayı dinler. Olay geldiğinde `bildirim_turu` tablosundaki `SIRA_GELDI` türünü kullanarak `bildirim` tablosuna ilgili öğrenci için kayıt yazar.

Aynı `(kullaniciId, slotId)` olayı tekrar işlendiğinde `BildirimRepository.existsByKullaniciIdAndSlotIdAndBildirimTuruId(...)` kontrolü ve veritabanındaki `uq_bildirim_sira_kullanici_slot` tekil indeksi sayesinde ikinci satır oluşturulmaz; öğrenci ve slot için tek bildirim kalır.

## Sınıf diyagramı

```mermaid
classDiagram
    class KuyrukServisi {
        -ApplicationEventPublisher olaylar
        +siradakineHaberVer(long slotId) void
    }
    class ApplicationEventPublisher {
        <<interface>>
        +publishEvent(Object event) void
    }
    class SiraGeldi {
        <<record>>
        +kullaniciId() long
        +slotId() long
    }
    class SiraGeldiGozlemcisi {
        <<interface>>
        +siraGeldi(SiraGeldi olay) void
    }
    class SiraBildirimiGozlemcisi {
        +SIRA_BILDIRIMI_KODU String$
        +SIRA_BILDIRIMI_MESAJI String$
        +siraGeldi(SiraGeldi olay) void
    }
    class BildirimTuruRepository {
        <<interface>>
        +findByKod(String kod) Optional~BildirimTuru~
    }
    class BildirimRepository {
        <<interface>>
        +existsByKullaniciIdAndSlotIdAndBildirimTuruId(Long kullaniciId, Long slotId, Long bildirimTuruId) boolean
        +findByKullaniciIdOrderByOlusturmaZamaniDescIdDesc(Long kullaniciId) List~Bildirim~
        +countByKullaniciIdAndSlotId(Long kullaniciId, Long slotId) long
    }
    class Bildirim {
        -Long id
        -Long kullaniciId
        -Long slotId
        -Long bildirimTuruId
        -String mesaj
        -boolean okundu
        -OffsetDateTime olusturmaZamani
    }
    class BildirimTuru {
        -Long id
        -String kod
        -String ad
    }

    KuyrukServisi --> ApplicationEventPublisher : yayımlar
    KuyrukServisi ..> SiraGeldi : oluşturur
    ApplicationEventPublisher ..> SiraGeldiGozlemcisi : bildirir
    SiraGeldiGozlemcisi <|.. SiraBildirimiGozlemcisi
    SiraBildirimiGozlemcisi --> BildirimTuruRepository
    SiraBildirimiGozlemcisi --> BildirimRepository
    BildirimTuruRepository ..> BildirimTuru
    BildirimRepository ..> Bildirim : kaydeder
```

## Olay akışı

```mermaid
sequenceDiagram
    participant Kuyruk as KuyrukServisi
    participant Bus as ApplicationEventPublisher
    participant Observer as SiraBildirimiGozlemcisi
    participant Repo as BildirimRepository
    participant DB as PostgreSQL (bildirim)

    Kuyruk->>Bus: publishEvent(new SiraGeldi(102, 1001))
    Bus->>Observer: siraGeldi(SiraGeldi(102, 1001))
    Observer->>Repo: existsByKullaniciIdAndSlotIdAndBildirimTuruId(102, 1001, turId)
    Repo->>DB: SELECT ...
    DB-->>Repo: false
    Observer->>Repo: saveAndFlush(Bildirim)
    Repo->>DB: INSERT INTO bildirim (...)
    DB-->>Repo: 1 satır eklendi

    Note over Bus,DB: Aynı olay tekrar işlendiğinde
    Bus->>Observer: siraGeldi(SiraGeldi(102, 1001))
    Observer->>Repo: existsByKullaniciIdAndSlotIdAndBildirimTuruId(102, 1001, turId)
    Repo->>DB: SELECT ...
    DB-->>Repo: true (yeni kayıt yazılmaz)
```

## Gösterim

1. Öğrenci A (`101`) `1001` slotunu tutarken öğrenci B (`102`) ve C (`104`) sırayla kuyruğa katılır.
2. A rezervasyonu iptal ettiğinde `SlotBosaldi` → `KuyrukServisi.siradakineHaberVer(1001)` çalışır ve yalnızca B için `SiraGeldi(102, 1001)` olayı yayımlanır.
3. `SiraBildirimiGozlemcisi` olayı yakalar ve `bildirim` tablosuna `kullanici_id = 102`, `slot_id = 1001`, `mesaj = "Beklediğiniz saat boşaldı."` satırını ekler.
4. Aynı `new SiraGeldi(102L, 1001L)` olayı ikinci kez yayımlandığında `bildirim` tablosunda `(102, 1001)` için satır sayısının `1` kaldığını (`countByKullaniciIdAndSlotId(102L, 1001L) == 1`) gösterin.
