# Ceza ve rapor API'si

Bütün çağrılar `Authorization: Bearer <token>` başlığı ister ve yalnızca yöneticiye açıktır. Öğrenci token'ıyla yapılan istek `403 Forbidden`, token'ı eksik veya geçersiz istek `401 Unauthorized` alır. Saatler ofsetli ISO 8601 biçimindedir. Aynı an `+03:00` veya `Z` ofsetiyle gelebilir, ekranda yerel saate çevirin.

| Çağrı | İş | Başarılı cevap |
|---|---|---|
| `POST /api/cezalar` | Öğrenciye ceza ekle | `201` |
| `GET /api/cezalar?kullaniciId=101` | Öğrencinin cezalarını listele | `200` |
| `GET /api/raporlar/ozet` | Yönetici raporunu getir | `200` |

## Ceza ekle

`POST /api/cezalar`

```json
{
  "kullaniciId": 101,
  "cezaTuruId": 1,
  "aciklama": "Rezervasyon saatinde gelmedi."
}
```

`201 Created`

```json
{
  "id": 1,
  "kullaniciId": 101,
  "cezaTuruId": 1,
  "aciklama": "Rezervasyon saatinde gelmedi.",
  "olusturmaZamani": "2026-12-14T11:30:00+03:00"
}
```

Eksik alan veya boş açıklama için `400 Bad Request`, öğrenci ya da ceza türü yoksa `404 Not Found` döner.

## Cezaları listele

`GET /api/cezalar?kullaniciId=101`

`200 OK`

```json
[
  {
    "id": 1,
    "kullaniciId": 101,
    "cezaTuruId": 1,
    "aciklama": "Rezervasyon saatinde gelmedi.",
    "olusturmaZamani": "2026-12-14T11:30:00+03:00"
  }
]
```

En yeni ceza önce gelir. Öğrencinin cezası yoksa `[]` döner.

## Yönetici raporu

`GET /api/raporlar/ozet`

Yönetici isteği, `200 OK`:

```json
{
  "makineRezervasyonSayilari": [
    { "makineId": 1, "aktifRezervasyonSayisi": 1 },
    { "makineId": 2, "aktifRezervasyonSayisi": 0 }
  ],
  "acikArizaSayisi": 1,
  "toplamCezaSayisi": 1
}
```

Aktif rezervasyonu olmayan makine de `0` ile listede yer alır. `acikArizaSayisi` kapatılmış arızaları saymaz.

Öğrenci isteği, `403 Forbidden`:

```json
{
  "timestamp": "2026-12-14T08:30:00.000Z",
  "status": 403,
  "error": "Forbidden",
  "path": "/api/raporlar/ozet"
}
```
