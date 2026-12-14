# TODO 18 — Arıza ve bakım API doğrulaması

## Uygulanan parçalar

- `ArizaController`, `POST /api/arizalar` (öğrenci, `201`) ve `POST /api/arizalar/{id}/bakim` (görevli veya yönetici, `204`) çağrılarını açar. Gövde `@Valid`, yol değişkeni `@Positive` ile controller'da doğrulanır; hatalı istek servise ulaşmadan `400` alır.
- `ArizaServisi` Spring'e kaydedildi (`@Service`). Rol kontrolü, arıza kaydı ve makine State geçişi aynı transaction'da çalışır.
- `JdbcArizaKayitlari`, `ArizaKayitlari` arayüzünü SQL 05 tablolarıyla uygular:
  - `arizaOlustur` arızayı `ACIK` olarak ekler.
  - `bakimKaydet` arıza satırını `for update` ile kilitler. Arıza yoksa `404`, kapalıysa boş sonuç döner; açıksa Beyza Mazıcı'nın `bakim_kaydet` prosedürünü çağırır. Prosedür olmayan arızada hata fırlattığı için varlık kontrolü prosedürden önce yapılır, böylece cevap `500` değil `404` olur.
  - `makineyiKilitle` makine satırını `for update` ile kilitler (aşağıdaki eşzamanlılık düzeltmesi).
- Büşra'nın `MakineDurumServisi.arizaAc` ve `bakimKapat` metotları kullanılır; bu sınıfta değişiklik yapılmadı.

## Kararlar

### `ariza.baslik` açıklamadan üretilir

SQL 05'te `ariza.baslik` zorunludur (`varchar(150) not null`, boş olamaz). API sözleşmesi (`arayuz/api/ariza.md`) ve Flutter ekranı (#39) yalnızca `makineId` ile `aciklama` gönderir. Başlık sunucuda açıklamadan üretilir: baştaki ve sondaki boşluklar atılır, 150 karakteri aşan kısım karakter sınırında kesilir. API ve Flutter değişmez.

### Aynı makineye eşzamanlı arıza bildirimi

`MakineDurumServisi.arizaAc` makineyi kilitlemeden okur. Kilit eklenmeden önce yapılan denemede, aynı makineye aynı anda gelen iki bildirimde 20 denemenin 20'sinde iki istek de `201` aldı ve iki açık arıza oluştu. Bu durumda ilk bakım makineyi `BOS` yapar; ikinci arızanın bakımı `ARIZALI → BOS` geçişinde `409` alıp geri alınır ve arıza API üzerinden kapatılamaz.

Düzeltme: `ArizaServisi.arizaAc`, durum geçişinden önce `ArizaKayitlari.makineyiKilitle` ile makine satırını kilitler. İkinci istek ilkinin commit'ini bekler, makineyi `ARIZALI` görür ve `409` alır. Kilit satırı kapatılınca kalıcı test ilk turda `[201, 201]` sonucuyla kırılır.

Kilit sırası: arıza bildirimi makine (`for update`); bakım önce arıza, sonra makine; rezervasyon önce slot, sonra makine (`for share`). Ters sırada bekleyen kilit yoktur.

## Öneriler (18. adımın kapsamı dışında)

1. **Veritabanında makine başına tek açık arıza.** Uygulama kilidi API üzerinden gelen istekleri korur; elle SQL ile eklenen kayıtları korumaz. SQL 05'e ve `schema.sql`'e kısmi benzersiz indeks eklenebilir. Karar Beyza Mazıcı'nındır:
   ```sql
   create unique index uq_ariza_acik_makine on public.ariza (makine_id) where durum = 'ACIK';
   ```
2. **Demo verisine görevli kullanıcı.** `ornek_veri.sql` görevli içermez. Testler geçici bir görevli oluşturup siler. Demoda görevliyle bakım gösterilecekse Emir demo verisine bir görevli ekleyebilir.
3. **Hata cevaplarının sırası.** Gövde hatalıysa token kontrol edilmeden `400` döner. Bu sıra ceza ve rezervasyon çağrılarıyla aynıdır ve `ariza.md` içinde belirtildi.
4. **JSON tip dönüşümü.** Jackson'ın varsayılan ayarıyla `"makineId": 439.7` değeri `439` olarak, `"makineId": "439"` sayı olarak, `"aciklama": 123` ise `"123"` olarak kabul edilir ve `201` döner. Projede bu ayarı değiştiren yapılandırma yoktur; rezervasyon, kuyruk ve ceza çağrıları da aynı davranır. Flutter tam sayı gönderdiği için etkisi yoktur. Değiştirmek bütün API'leri etkileyeceğinden ekip kararı gerektirir.
5. **Açıklama uzunluğu.** Arıza ve bakım açıklamasında üst sınır yoktur; 20.000 karakterlik açıklama kabul edildi. Sütunlar `text` türündedir, başlık 150 karakterde kesilir. Sözleşmede sınır olmadığı için eklenmedi; gerekirse `@Size(max = 1000)` ile tek satırda eklenebilir.
6. **Çamaşırhane kontrolü.** Öğrenci kendi çamaşırhanesinde olmayan makineye de arıza bildirebilir. Sözleşmede bu kural yoktur ve rezervasyon çağrıları da çamaşırhane kontrolü yapmaz. Demoda tek çamaşırhane olduğu için etkisi yoktur.

## Testler

| Sınıf | Test | Kapsam |
|---|---|---|
| `ArizaControllerTests` | 14 | Kurallar (`201`, `204`, `400`, `401`, `403`, `404`, `409`), görevli bakımı, tekrar bakımda tek kayıt, eşzamanlı iki bildirim, geçiş koşulunun uçtan uca akışı |
| `JdbcArizaKayitlariTests` | 7 | Arıza ekleme, başlık üretimi ve kesimi, bakım, tekrar bakım, olmayan arıza ve makine için `404` |
| `ArizaServisiTests` | 4 | Spring kaydı ve proxy, doğrulama, geçersiz oturum |

Kalıcı testlere ek olarak geçici bir testle aynı arızaya eşzamanlı iki bakım isteği 5 tur gönderildi. Her turda iki istek `204` aldı, tek bakım kaydı açıldı ve makine geçmişi tutarlı kaldı. Geçici test silindi.

`ArizaControllerTests` transaction içinde çalışmaz; servis transaction'ı gerçekten commit edilir. Her test kendi makinesini, slotunu ve görevlisini oluşturur ve sonunda siler. Ortak demo kayıtları (makine `1`, slot `1001`) değişmez.

Yerel sonuç: 75 backend testinin tamamı başarılı (0 hata, 0 başarısızlık). Java 25.0.2 (hedef 21), PostgreSQL 14.19, Spring Boot 4.2.0; `schema.sql` ve `ornek_veri.sql` yüklü yerel `camasirhane` veritabanı.

## Elle doğrulama (geçiş koşulu)

14.12.2026'da `mvnw spring-boot:run` ile çalışan uygulamada demo verisiyle `ariza.md` içindeki dört adım çalıştırıldı. Slot `1001`, 15.12.2026 10.00–11.00 (Türkiye saati).

| Adım | İstek | Sonuç |
|---|---|---|
| 0 | Makine listesi, makine `1` boş saatleri | `200`, makine `1` `BOS`, slot `1001` listede |
| 1 | A, makine `1` için arıza bildirir | `201`, makine listesinde `ARIZALI` |
| 2 | A, slot `1001` için rezervasyon ister | `409`, `{"kod":"MAKINE_ARIZALI"}`; boş saat listesi boş |
| 3 | A bakım kaydetmeye çalışır / yönetici bakım kaydeder | `403` / `204` |
| 4 | Makine listesi, boş saatler, rezervasyon | Makine `BOS`, slot `1001` listede, rezervasyon `201` ve `AKTIF` |

Veritabanında arıza `KAPALI` ve `kapanma_zamani` dolu, tek bakım kaydı `gorevli_id = 103`, makine geçmişi `BOS → ARIZALI` (101) ve `ARIZALI → BOS` (103). Yönetici raporunda `acikArizaSayisi` 0. Doğrulamadan sonra bu kayıtlar silindi; demo verisi ilk hâline döndü.
