# Makine listeleme API'si

`GET /api/makineler?camasirhaneId=1`

`200 OK`

```json
[
  { "id": 1, "ad": "CM-01", "tur": "CAMASIR", "durum": "BOS" },
  { "id": 2, "ad": "KM-01", "tur": "KURUTMA", "durum": "BOS" }
]
```

`ad`, ekranda gösterilen makine kodudur. `tur`, `makine_turu.ad` alanından gelir. `durum` `BOS`, `CALISIYOR` veya `ARIZALI` olabilir. Liste makine kimliğine göre sıralanır.

Makinesi olmayan bir çamaşırhane için `200 OK` ve `[]` döner. `camasirhaneId` eksikse veya sayı olarak okunamıyorsa `400 Bad Request` döner.

## Yerel örnek verisi

Boş veritabanına `veri_tabani/sql/` altındaki 01–03 dosyalarını ve `veri_tabani/ornek_ortak_veri.sql` dosyasını sırayla yükleyin. Ardından şu kayıtları ekleyin:

```sql
insert into makine_turu (ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
values ('CAMASIR', 8, 45, 60), ('KURUTMA', 8, 40, 60);

insert into makine (camasirhane_id, makine_turu_id, kod)
select 1, id, case ad when 'CAMASIR' then 'CM-01' else 'KM-01' end
from makine_turu
where ad in ('CAMASIR', 'KURUTMA')
order by id;

insert into camasirhane (blok_id, ad, kat, acilis_saati, kapanis_saati)
values (1, 'Boş Çamaşırhane', 0, '08:00', '22:00');
```

Spring Boot çalışırken `camasirhaneId=1` ile iki kaydı, `camasirhaneId=2` ile `[]` yanıtını kontrol edin.
