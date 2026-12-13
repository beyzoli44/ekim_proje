# Giriş ve oturum API'si

## Giriş

```http
POST /api/oturum HTTP/1.1
Host: localhost:8080
Content-Type: application/json

{"eposta":"ogrenci.a@example.com","sifre":"DemoOgrenciA2026!"}
```

`200 OK`

```json
{
  "token": "<token>",
  "kullaniciId": 101,
  "rol": "OGRENCI",
  "camasirhaneId": 1
}
```

E-posta büyük ve küçük harf ayrımı olmadan aranır. Hatalı parola, bulunamayan hesap veya parola özeti olmayan hesap için `401 Unauthorized` döner. İstek alanları eksikse veya biçim doğrulamasından geçmezse `400 Bad Request` döner.

`rol` değeri `OGRENCI`, `GOREVLI` veya `YONETICI` olabilir. Çamaşırhane, kullanıcının odasının bulunduğu bloktan gelir. Blokta birden fazla çamaşırhane varsa en küçük kimlik seçilir. Çamaşırhane bulunamazsa `camasirhaneId` değeri `null` olur. Örnek yönetici `103` odasızdır.

## Kimliği kullanma

Oturum isteyen API çağrılarında giriş yanıtındaki token'ı başlığa ekleyin.

```http
Authorization: Bearer <token>
```

Token, API sürecinin belleğinde sekiz saate kadar geçerlidir. Uygulama yeniden başlatıldığında tekrar giriş gerekir.

Java tarafında controller'a `OturumServisi` enjekte edin ve isteğin başlığını `@RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String authorization` ile alın. Rezervasyon ve kuyruk işlemleri örneği:

```java
OturumKimligi kimlik = oturumServisi.kimlikGetir(authorization);
kimlik.rolDogrula(KullaniciRolu.OGRENCI);
long kullaniciId = kimlik.kullaniciId();
```

`kimlik.rol()` oturum sahibinin rolünü verir. Yöneticiye özel işlerde `rolDogrula(KullaniciRolu.YONETICI)`, bakımda `rolDogrula(KullaniciRolu.GOREVLI, KullaniciRolu.YONETICI)` çağırın. `kimlikGetir` geçersiz, eksik veya süresi dolmuş token için `401`, `rolDogrula` yetkisiz rol için `403` üretir.

## Yerel demo kullanıcıları

SQL 01'in ardından [ornek_ortak_veri.sql](../../veri_tabani/ornek_ortak_veri.sql) dosyasını yükleyin. Birleşik demo verisinde `101`, `102` ve `103` için aynı `sifre_hash` değerlerini kullanın.

| Kimlik | E-posta | Yerel demo parolası | Rol |
| --- | --- | --- | --- |
| 101 | `ogrenci.a@example.com` | `DemoOgrenciA2026!` | `OGRENCI` |
| 102 | `ogrenci.b@example.com` | `DemoOgrenciB2026!` | `OGRENCI` |
| 103 | `yonetici@example.com` | `DemoYonetici2026!` | `YONETICI` |

Yeni bir örnek hesap için `Pbkdf2PasswordEncoder.defaultsForSpringSecurity_v5_8().encode(parola)` çıktısını `sifre_hash` alanına yazın. Biçim, 16 bayt rastgele tuz ve 32 bayt PBKDF2-HMAC-SHA256 özetini bu sırayla içeren 96 karakterlik küçük harfli onaltılık dizidir. Türetme 310.000 yineleme kullanır.
