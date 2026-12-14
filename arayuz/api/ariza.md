# Arıza ve bakım API örnekleri

Bu sözleşme Flutter ekranı için hazırlanmıştır. İki çağrı `ArizaController` üzerinden açıktır. `ArizaServisi` oturum rolünü denetler, arıza ve bakım kayıtlarını makine State geçişiyle aynı transaction'da işler. Kayıtlar `JdbcArizaKayitlari` ile SQL 05 tablolarına yazılır, bakım `bakim_kaydet` prosedürüyle kapatılır. Ayrıntılı doğrulama: `alan_servis/docs/ariza_18_dogrulama.md`.

## Arıza bildir

```http
POST /api/arizalar HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_token>
Content-Type: application/json

{"makineId":1,"aciklama":"Makine su almıyor."}
```

Öğrenci kimliği token'dan okunur. İşlem başarılı olduğunda makine `ARIZALI` durumuna geçer. Veritabanındaki zorunlu `baslik` alanı açıklamadan üretilir: baştaki ve sondaki boşluklar atılır, ilk 150 karakter kullanılır. İstekte ayrıca başlık gönderilmez.

`201 Created`

```json
{
  "id": 1,
  "makineId": 1,
  "aciklama": "Makine su almıyor."
}
```

Aynı makine için aynı anda gelen iki bildirimden yalnızca biri kabul edilir; diğeri `409` alır.

## Bakım kaydet

```http
POST /api/arizalar/1/bakim HTTP/1.1
Host: localhost:8080
Authorization: Bearer <yonetici_token>
Content-Type: application/json

{"aciklama":"Su giriş filtresi değiştirildi."}
```

Yoldaki `1`, arıza bildirme yanıtındaki `id` değeridir. Görevli ve yönetici bu çağrıyı yapabilir. Başarılı işlem arızayı kapatır ve makineyi aynı transaction içinde `BOS` durumuna geçirir.

Yetkili kullanıcıya gövdesiz `204 No Content`, öğrenciye `403 Forbidden` döner. Arıza zaten kapalıysa çağrı yine `204` döner; ikinci bakım kaydı açılmaz ve makine durumu değişmez.

## Hata cevapları

| Kod | Arıza bildir | Bakım kaydet |
|---|---|---|
| `400 Bad Request` | `makineId` eksik, sıfır veya negatif; `aciklama` eksik veya boş; JSON bozuk | Yoldaki `id` sıfır, negatif veya sayı değil; `aciklama` eksik veya boş; JSON bozuk |
| `401 Unauthorized` | Token eksik veya geçersiz | Token eksik veya geçersiz |
| `403 Forbidden` | Görevli veya yönetici oturumu | Öğrenci oturumu |
| `404 Not Found` | Makine bulunamadı | Arıza bulunamadı |
| `409 Conflict` | Makine `ARIZALI` veya `CALISIYOR` | Arıza açık ama makine `ARIZALI` değil |

İstek gövdesi oturumdan önce doğrulanır. Gövde hatalıysa token eksik olsa bile `400` döner; gövde geçerliyse oturum kontrol edilir. Ceza ve rezervasyon çağrıları da bu sırayla çalışır.

Hata gövdesi Spring'in varsayılan biçimindedir:

```json
{
  "timestamp": "2026-12-14T12:03:35.386Z",
  "status": 404,
  "error": "Not Found",
  "path": "/api/arizalar/999999/bakim"
}
```

## Entegrasyon kontrolü

1. Boş slotu olan makine için öğrenci olarak arıza kaydedin.
2. Aynı makinenin boş slotunu rezerve etmeyi deneyin. `409 Conflict` ve `MAKINE_ARIZALI` hata kodunu bekleyin.
3. Öğrencinin bakım çağrısında `403`, yöneticinin çağrısında `204` aldığını doğrulayın.
4. Makinenin `BOS` göründüğünü ve aynı boş slota rezervasyon isteğinin `201 Created` döndüğünü kontrol edin.
