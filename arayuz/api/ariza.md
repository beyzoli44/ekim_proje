# Arıza ve bakım API örnekleri

Bu sözleşme Flutter ekranı için hazırlanmıştır. `ArizaServisi`, istek doğrulamasını, oturum rolünü ve makine State geçişlerini uygular. SQL 05 hazır olduğunda gerçek kayıt işlemleri `ArizaKayitlari` üzerinden bağlanacak, servis Spring'e kaydedilecek ve HTTP çağrıları açılacaktır.

## Arıza bildir

```http
POST /api/arizalar HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_token>
Content-Type: application/json

{"makineId":1,"aciklama":"Makine su almıyor."}
```

Öğrenci kimliği token'dan okunur. İşlem başarılı olduğunda makine `ARIZALI` durumuna geçer.

`201 Created`

```json
{
  "id": 1,
  "makineId": 1,
  "aciklama": "Makine su almıyor."
}
```

## Bakım kaydet

```http
POST /api/arizalar/1/bakim HTTP/1.1
Host: localhost:8080
Authorization: Bearer <yonetici_token>
Content-Type: application/json

{"aciklama":"Su giriş filtresi değiştirildi."}
```

Yoldaki `1`, arıza bildirme yanıtındaki `id` değeridir. Görevli ve yönetici bu çağrıyı yapabilir. Başarılı işlem arızayı kapatır ve makineyi aynı transaction içinde `BOS` durumuna geçirir.

Yetkili kullanıcıya gövdesiz `204 No Content`, öğrenciye `403 Forbidden` döner. Oturum bilgisi eksik veya geçersizse iki çağrı da `401 Unauthorized` döner.

## Entegrasyon kontrolü

1. Boş slotu olan makine için öğrenci olarak arıza kaydedin.
2. Aynı makinenin boş slotunu rezerve etmeyi deneyin. `409 Conflict` ve `MAKINE_ARIZALI` hata kodunu bekleyin.
3. Öğrencinin bakım çağrısında `403`, yöneticinin çağrısında `204` aldığını doğrulayın.
4. Makinenin `BOS` göründüğünü ve aynı boş slota rezervasyon isteğinin `201 Created` döndüğünü kontrol edin.
