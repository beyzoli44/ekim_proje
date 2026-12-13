# Veritabanı ER diyagramı

Bu diyagram, `development` dalında yer alan SQL 01–04 dosyalarındaki 16 tabloyu ve yabancı anahtarlarını gösterir. Aynı tablolar [şema taslağında](schema_taslak.sql) bir araya getirilmiştir. Arıza, bakım ve bildirim tabloları SQL 05 tesliminde diyagrama eklenecektir.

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
```

- `kullanici.oda_id` sütunu boş olabilir. Öğrenci rolündeki kullanıcı için oda bağlantısı zorunludur.
- `makine_durum_gecmisi.degistiren_id` boş olabilir. İlgili kullanıcı silinirse geçmiş satırı korunur ve bu alan boşaltılır.
- Bir slotun birden çok rezervasyon kaydı olabilir. Kısmi benzersiz indeks bunlardan en fazla birinin `AKTIF` olmasına izin verir.
