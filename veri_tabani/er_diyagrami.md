# Veritabanı ER diyagramı

Bu diyagram, [birleşik şemadaki](schema.sql) 20 tabloyu ve yabancı anahtarlarını gösterir.

```mermaid
erDiagram
    yurt ||..o{ blok : yurt_id
    blok ||..o{ oda : blok_id
    blok ||..o{ camasirhane : blok_id
    rol ||..o{ kullanici : rol_id
    oda |o..o{ kullanici : oda_id

    camasirhane ||..o{ makine : camasirhane_id
    makine_turu ||..o{ makine : makine_turu_id
    makine_turu ||..o{ yikama_programi : makine_turu_id
    makine ||..o{ makine_durum_gecmisi : makine_id
    kullanici |o..o{ makine_durum_gecmisi : degistiren_id

    makine ||..o{ slot : makine_id
    slot ||..o{ rezervasyon : slot_id
    kullanici ||..o{ rezervasyon : kullanici_id
    rezervasyon ||..o{ rezervasyon_gecmisi : rezervasyon_id

    slot ||..o{ bekleme_kaydi : slot_id
    kullanici ||..o{ bekleme_kaydi : kullanici_id
    kullanici ||..o{ ceza : kullanici_id
    ceza_turu ||..o{ ceza : ceza_turu_id

    makine ||..o{ ariza : makine_id
    kullanici ||..o{ ariza : bildiren_kullanici_id
    ariza ||..o{ bakim : ariza_id
    kullanici ||..o{ bakim : gorevli_id
    kullanici ||..o{ bildirim : kullanici_id
    slot |o..o{ bildirim : slot_id
    bildirim_turu ||..o{ bildirim : bildirim_turu_id

    yurt {
        bigint id PK
    }
    blok {
        bigint id PK
        bigint yurt_id FK
    }
    oda {
        bigint id PK
        bigint blok_id FK
    }
    camasirhane {
        bigint id PK
        bigint blok_id FK
    }
    rol {
        bigint id PK
    }
    kullanici {
        bigint id PK
        bigint rol_id FK
        bigint oda_id FK
    }
    makine_turu {
        bigint id PK
    }
    makine {
        bigint id PK
        bigint camasirhane_id FK
        bigint makine_turu_id FK
    }
    yikama_programi {
        bigint id PK
        bigint makine_turu_id FK
    }
    makine_durum_gecmisi {
        bigint id PK
        bigint makine_id FK
        bigint degistiren_id FK
    }
    slot {
        bigint id PK
        bigint makine_id FK
    }
    rezervasyon {
        bigint id PK
        bigint slot_id FK
        bigint kullanici_id FK
    }
    rezervasyon_gecmisi {
        bigint id PK
        bigint rezervasyon_id FK
    }
    bekleme_kaydi {
        bigint id PK
        bigint slot_id FK
        bigint kullanici_id FK
    }
    ceza_turu {
        bigint id PK
    }
    ceza {
        bigint id PK
        bigint kullanici_id FK
        bigint ceza_turu_id FK
    }
    bildirim_turu {
        bigint id PK
    }
    ariza {
        bigint id PK
        bigint makine_id FK
        bigint bildiren_kullanici_id FK
    }
    bakim {
        bigint id PK
        bigint ariza_id FK
        bigint gorevli_id FK
    }
    bildirim {
        bigint id PK
        bigint kullanici_id FK
        bigint slot_id FK
        bigint bildirim_turu_id FK
    }
```

- `kullanici.oda_id` sütunu boş olabilir. Öğrenci rolündeki kullanıcı için oda bağlantısı zorunludur.
- `makine_durum_gecmisi.degistiren_id` boş olabilir. İlgili kullanıcı silinirse geçmiş satırı korunur ve bu alan boşaltılır.
- Bir slotun birden çok rezervasyon kaydı olabilir. Kısmi benzersiz indeks bunlardan en fazla birinin `AKTIF` olmasına izin verir.
- `bildirim.slot_id` boş olabilir. İlgili slot silinirse bildirim korunur ve bu alan boşaltılır.
