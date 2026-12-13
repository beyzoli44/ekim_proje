# Kuyruk ve bildirim API'si

Bütün çağrılar `Authorization: Bearer <token>` başlığı ister. Öğrenci kimliği token'dan okunur, istekte gönderilmez. Token eksik veya geçersizse `401`, kullanıcı öğrenci değilse `403` döner. Saatler ofsetli ISO 8601 biçimindedir. Aynı an `+03:00` veya `Z` ofsetiyle gelebilir, ekranda yerel saate çevirin.

| Çağrı | İş | Başarılı cevap |
|---|---|---|
| `POST /api/kuyruk` | Slotun kuyruğuna katıl | `201` |
| `GET /api/kuyrugum` | Beklediğim kayıtları listele | `200` |
| `DELETE /api/kuyruk/{id}` | Kuyruktan ayrıl | `204` |
| `GET /api/bildirimlerim` | Bildirimlerimi listele | `200` |

## Kuyruğa katıl

`POST /api/kuyruk`

```json
{ "slotId": 1001 }
```

`201 Created`

```json
{ "id": 1, "slotId": 1001, "durum": "BEKLIYOR" }
```

Öğrenci bu slotta zaten bekliyorsa `409 Conflict` döner:

```json
{ "kod": "ZATEN_KUYRUKTA" }
```

`slotId` gönderilmezse `400 Bad Request`, slot yoksa `404 Not Found` döner.

## Kuyruğum

`GET /api/kuyrugum`

Yalnızca oturumdaki öğrencinin `BEKLIYOR` durumundaki kayıtları gelir. "Ayrıl" düğmesi buradaki `id` değerini kullanır.

`200 OK`

```json
[
  { "id": 1, "slotId": 1001, "durum": "BEKLIYOR" }
]
```

Kayıt yoksa `[]` döner.

## Kuyruktan ayrıl

`DELETE /api/kuyruk/1`

Başarılı olursa gövdesiz `204 No Content`, kayıt başka bir öğrenciye aitse `403 Forbidden`, kayıt yoksa `404 Not Found` döner.

## Bildirimlerim

`GET /api/bildirimlerim`

`200 OK`

```json
[
  {
    "id": 1,
    "slotId": 1001,
    "mesaj": "Beklediğiniz saat boşaldı.",
    "olusturmaZamani": "2026-12-14T09:15:00+03:00"
  }
]
```

En yeni bildirim önce gelir, bildirim yoksa `[]` döner. Slot sonradan silinmişse `slotId` `null` olur. Bildirim saati öğrenci için ayırmaz. Öğrenci rezervasyonu `POST /api/rezervasyonlar` ile kendisi yapar.

## Kuyruk demosu için öğrenci C

Ortak demo verisinden sonra [ornek_kuyruk_verisi.sql](../../veri_tabani/ornek_kuyruk_verisi.sql) dosyasını bir kez çalıştırın. Öğrenci `104`, B ile aynı rolde ve odadadır.

| Kimlik | E-posta | Yerel demo parolası |
|---|---|---|
| 104 | `ogrenci.c@example.com` | `DemoOgrenciC2026!` |
