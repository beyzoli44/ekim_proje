# Rezervasyon API örnekleri

Bu belge TODO 05 için hazırlanan ve TODO 13'te yerel API uygulamasıyla doğrulanan istek ve cevap sözleşmesini tanımlar. Dört uç nokta, gerçek PostgreSQL üzerinde Spring MVC entegrasyon testleriyle kontrol edilmiştir. Aşağıdaki kimlikler ve tarihler okunabilir demo örnekleridir; yeni kayıtlardaki kimlikler değişebilir. Bir alan değişirse bu belge aynı PR'da güncellenmeli ve Beyza Mazıcı'ya bildirilmelidir.

## Ortak kurallar ve demo verisi

- Yerel API adresi: `http://localhost:8080`.
- Bütün çağrılar `Authorization: Bearer <token>` başlığını ister. Öğrenci kimliği oturumdan alınır; gövdede `kullaniciId` gönderilmez. Aşağıdaki token adları yer tutucudur.
- Tarih-saat değerleri ofsetli ISO 8601 biçimindedir. Örneklerde Türkiye saati için `+03:00` kullanılır.
- PostgreSQL'den okunan cevaplar UTC (`Z`) ofsetiyle de dönebilir. `2026-12-14T07:00:00Z` ile `2026-12-14T10:00:00+03:00` aynı anı gösterir. Flutter, saati yerel gösterime çevirmelidir.
- Demo: makine `1`, slot `1001`, öğrenci A `101`, öğrenci B `102`, oluşturulan rezervasyon `2001`.
- Örnek gün `2026-12-14`, saat `10:00–11:00` olarak seçilmiştir. Demoda tarihi çalıştırılan günün ertesi günüyle, sorguyu ve cevapları birlikte güncelleyin.
- GET ve DELETE isteklerinde gövde yoktur. POST isteği `Content-Type: application/json` kullanır. JSON cevaplar `application/json` biçimindedir; `204` cevabının gövdesi yoktur.

| Çağrı | İşlem | Başarı |
|---|---|---|
| `GET /api/makineler/{makineId}/slotlar?tarih=YYYY-MM-DD` | Makinenin seçilen gündeki boş saatleri | `200 OK` |
| `POST /api/rezervasyonlar` | Slotu rezerve et | `201 Created` |
| `GET /api/rezervasyonlarim` | Oturumdaki öğrencinin rezervasyonları | `200 OK` |
| `DELETE /api/rezervasyonlar/{id}` | Kendi rezervasyonunu iptal et | `204 No Content` |

## 1. Makinenin boş saatlerini listele

### İstek

```http
GET /api/makineler/1/slotlar?tarih=2026-12-14 HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_A_token>
Accept: application/json
```

İstek gövdesi yoktur. Liste yalnızca seçilen makinenin ve günün boş slotlarını içerir. Tarih Türkiye'nin yerel takvim günü olarak yorumlanır.

### Cevap: `200 OK`

```json
[
  {
    "id": 1001,
    "baslangic": "2026-12-14T10:00:00+03:00",
    "bitis": "2026-12-14T11:00:00+03:00"
  }
]
```

Boş slot bulunmadığında `200 OK` ile şu gövde döner:

```json
[]
```

Slot listesindeki `id`, rezervasyon oluşturma isteğinin `slotId` alanına aktarılır. Slotun listede görünmesi geçici olarak ayrıldığı anlamına gelmez; oluşturma isteği yine `409` alabilir.

## 2. Rezervasyon oluştur

### İstek

```http
POST /api/rezervasyonlar HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_A_token>
Content-Type: application/json
Accept: application/json

{"slotId": 1001}
```

İstek yalnızca seçilen slotun kimliğini alır.

### Cevap: `201 Created`

```json
{
  "id": 2001,
  "slotId": 1001,
  "makineId": 1,
  "baslangic": "2026-12-14T10:00:00+03:00",
  "bitis": "2026-12-14T11:00:00+03:00",
  "durum": "AKTIF"
}
```

### Dolu slot: `409 Conflict`

A aynı slotu aldıktan sonra B kendi token'ıyla aynı `{"slotId":1001}` gövdesini gönderirse:

```json
{
  "kod": "SLOT_DOLU"
}
```

A'nın rezervasyonu korunur. Flutter “Bu saat dolu” mesajını gösterir ve boş saatleri yeniden yükler. Kuyruk API'si hazır olduğunda bu kod için aynı `slotId` ile kuyruğa katılma seçeneği sunulabilir.

### Arızalı makine: `409 Conflict`

Seçilen slotun makinesi `ARIZALI` durumundaysa:

```json
{
  "kod": "MAKINE_ARIZALI"
}
```

Yeni rezervasyon oluşturulmaz. Flutter “Makine şu anda kullanılamıyor” mesajını gösterir ve boş saatleri yeniler. Bu hata, dolu slot hatasından `kod` alanıyla ayrılır.

## 3. Rezervasyonlarımı listele

### İstek

```http
GET /api/rezervasyonlarim HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_A_token>
Accept: application/json
```

İstek gövdesi yoktur. Kullanıcı kimliği parametre olarak verilmez; yalnızca oturum sahibinin kayıtları döner.

### Cevap: `200 OK`

```json
[
  {
    "id": 2001,
    "slotId": 1001,
    "makineId": 1,
    "baslangic": "2026-12-14T10:00:00+03:00",
    "bitis": "2026-12-14T11:00:00+03:00",
    "durum": "AKTIF"
  }
]
```

Öğrencinin rezervasyonu yoksa `200 OK` ile `[]` döner. İptal edilen kayıt listelendiğinde aynı alanlarla `durum: "IPTAL"` olarak gösterilir. Başka bir öğrencinin kayıtları dönmez.

## 4. Rezervasyonu iptal et

### İstek

```http
DELETE /api/rezervasyonlar/2001 HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_A_token>
```

İstek gövdesi yoktur. Yoldaki `2001`, rezervasyon cevabındaki `id` değeridir; `slotId` değildir.

### Cevap: `204 No Content`

```http
HTTP/1.1 204 No Content
```

Cevap gövdesi tamamen boştur; JSON veya `{}` gönderilmez. Rezervasyon `IPTAL` olur ve veritabanındaki trigger iptal geçmişini kaydeder. Flutter rezervasyonlarım ve boş saatler listelerini yeniden yükler.

### Başkasının rezervasyonunu iptal: `403 Forbidden`

B, A'nın `2001` numaralı rezervasyonunu kendi token'ıyla silmeye çalışırsa:

```http
DELETE /api/rezervasyonlar/2001 HTTP/1.1
Host: localhost:8080
Authorization: Bearer <ogrenci_B_token>
```

```http
HTTP/1.1 403 Forbidden
```

A'nın rezervasyonu korunur. Bu sözleşme `403` için bir hata gövdesi alanı sabitlemez; Flutter HTTP durum kodunu kullanır.

## Rezervasyon cevap alanları

Bu alanlar POST başarı cevabında ve rezervasyonlarım listesinin her öğesinde aynıdır. Mevcut `RezervasyonCevabi` Java record'u ile eşleşir.

| Alan | JSON türü | Anlamı |
|---|---|---|
| `id` | number | Rezervasyon kimliği; iptal yolunda kullanılır |
| `slotId` | number | Rezerve edilen zaman diliminin kimliği |
| `makineId` | number | Slotun bağlı olduğu makinenin kimliği |
| `baslangic` | string | Ofsetli ISO 8601 başlangıç zamanı |
| `bitis` | string | Ofsetli ISO 8601 bitiş zamanı |
| `durum` | string | İlk sürümde `AKTIF` veya `IPTAL` |

## İlk ekranlar için örnek akış

1. Makine `1` için boş slotları yükle; `1001` numaralı saat ekranda görünür.
2. A saati onayladığında `POST` gövdesinde `slotId: 1001` gönder.
3. `201` sonrasında rezervasyonlarımı yükle; rezervasyon `2001` görünür.
4. B aynı slotu onaylarsa `409 / SLOT_DOLU` göster; A'nın kaydını koru.
5. B, A'nın rezervasyonunu iptal etmeye çalışırsa `403` göster.
6. A kendi rezervasyonunu iptal ederse gövdesiz `204` al; listeleri yenile.

Bu akış TODO 05'te örnek cevaplarla hazırlanmıştır. TODO 13'ün yerel entegrasyon testlerinde gerçek PostgreSQL, giriş token'ları ve eşzamanlı iki istek kullanılarak doğrulanmıştır.

## Oturum ve bulunamayan kayıtlar

Eksik veya geçersiz token `401 Unauthorized`, öğrenci olmayan rol `403 Forbidden` alır. Eksik/negatif `slotId` ve geçersiz tarih biçimi `400 Bad Request` verir. Bulunamayan makine, slot veya iptal edilecek rezervasyon için `404 Not Found` döner.

## Rana için iptal olayı sözleşmesi

- Java tipi: `com.camasirhane.rezervasyon.SlotBosaldi`
- Alan: `long slotId`; erişim: `olay.slotId()`.
- Yalnızca `AKTIF → IPTAL` geçişinin veritabanı transaction'ı commit edildikten sonra Spring `ApplicationEventPublisher` ile yayımlanır.
- Rollback veya aynı kayda tekrar iptal isteği yeni olay üretmez.
- Kuyruk dinleyicisi kurulu değilken de iptal `204` döner.
- Dinlemek için `@EventListener` kullanılabilir. Dinleyici veritabanına yazacaksa kendi metodunda `@Transactional(propagation = Propagation.REQUIRES_NEW)` kullanmalıdır; iptal transaction'ı zaten commit edilmiştir. Varsayılan bir `@TransactionalEventListener` ile ikinci bir commit beklenmemelidir.

Bu belge olayın teknik teslimidir; Rana'ya ayrıca mesaj gönderilmemiştir.
