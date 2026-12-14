# 23. adım — Tam demo doğrulaması (temiz kurulum)

14 Aralık 2026'da tam demo, temiz veritabanından başlayarak iki kez çalıştırıldı. Birinci çalıştırma `85e06d8` kodu ile yapıldı. Demo sırasında `development` dalına `7cb2831` ("Arayüzü iyileştir") commit'i geldi. Bu commit yalnızca Flutter ekranlarını değiştirdiği için veritabanı sıfırlandı ve bütün akışlar `7cb2831` ile yeniden çalıştırıldı. İki çalıştırmada da bütün kontroller geçti. Hiçbir akışta düzeltme PR'ı gerektiren bir hata bulunmadı.

Doğrulamayı Baki kendi bilgisayarında tek başına yaptı. TODO'daki görev dağılımında adı geçen ekip üyelerinin adımları da aynı kişi tarafından yürütüldü. Bu yüzden 23. adımın kutuları bu belgeyle işaretlenmedi. Ekip onay verirse ayrı bir PR ile işaretlenecek.

## Sürümler

| Çalıştırma | Çalışan kod | Açıklama |
| --- | --- | --- |
| 1 | `85e06d8` | Yerel dal `81fc86b` idi. `85e06d8..81fc86b` farkı yalnızca `PROJE_TODO.md` ve `alan_servis/docs/demo15/` belgeleridir; uygulama ve backend kodu aynıdır. |
| 2 | `7cb2831` | Rapor yazılırken `development` ucu `41c8640` oldu. `7cb2831..41c8640` farkı yalnızca `README.md` dosyasıdır (PR #42), kod aynıdır. |

`85e06d8..7cb2831` arasında `alan_servis/src`, `veri_tabani`, `arayuz/api` ve `arayuz/pubspec.yaml` dosyalarında değişiklik yoktur. Backend, şema ve API sözleşmesi iki çalıştırmada aynıdır. Değişen yalnızca `arayuz/lib` altındaki ekranlardır.

## Ortam

- Windows 11; PostgreSQL 14.19, veritabanı `camasirhane`.
- Spring Boot 4.2.0, `mvn spring-boot:run` (JDK 25.0.2 ile, proje hedefi Java 21), port `8080`.
- Flutter 3.50.3 / Dart 3.14.3, Android emülatörü Pixel 9 (Android 15, 2 GB bellek). Uygulamada API adresi `--dart-define=API_BASE_URL=http://10.0.2.2:8080` ile verildi.
- Android platform klasörü yalnızca yerelde `flutter create . --platforms=android` ile üretildi. Emülatörden yerel HTTP erişimi için üretilen manifeste `android:usesCleartextTraffic="true"` eklendi. Bu dosyalar ve yeni Flutter sürümünün güncellediği `pubspec.lock` teslimin parçası değildir.
- Demo hesapları: öğrenci A `101`, öğrenci B `102`, yönetici `103`; makineler `1` (CM-01) ve `2`; slot `1001` = 15.12.2026 10.00–11.00 (İstanbul).
- Tek emülatör kullanıldı. A, B ve yönetici arasında çıkış yapılıp yeniden giriş yapılarak geçildi.

### Temiz kurulum

- Çalıştırma 1: `camasirhane` veritabanına `schema.sql` ve `ornek_veri.sql` yüklendi. Başlangıçta 20 tablo, 3 kullanıcı, 2 `BOS` makine ve 1 slot vardı; rezervasyon, kuyruk, bildirim, arıza, bakım ve ceza tabloları boştu.
- Çalıştırma 2: pgAdmin'de açık bir oturum olduğu için veritabanı silinmedi. `public` şeması silinip yeniden oluşturuldu, ardından `schema.sql` ve `ornek_veri.sql` yüklendi. Sonuç boş veritabanına kurulumla aynıdır: tablolar ve kimlik sayaçları sıfırdan başladı, bu yüzden çalıştırma 2'deki kayıt kimlikleri `1`'den başlar.

## Sonuçlar

Kimlik sütunlarındaki değerler `çalıştırma 1 / çalıştırma 2` biçimindedir. "API" ile işaretli adımlar uygulamadan değil, doğrudan HTTP isteğiyle yapıldı; nedenleri [gözlemler](#gözlemler) bölümündedir.

### Kuyruk akışı

| Adım | Nasıl | Sonuç | Kayıt |
| --- | --- | --- | --- |
| A slotu alır ve iptal eder | Uygulama | Rezervasyon oluştu, sonra `IPTAL` oldu | `160` / `1` |
| B slot ekranını açık tutar, A slotu alır | A için API | `201` | `162` / `3` |
| B eski ekrandan aynı slotu onaylar | Uygulama | "Bu saat dolu" ve "Kuyruğa katıl" düğmesi; B için rezervasyon oluşmadı, A'nın kaydı aktif kaldı | — |
| B kuyruğa katılır | Uygulama | "Slot #1001 için kuyruğa katıldınız." | Kuyruk `181` / `1`, `BEKLIYOR` |
| A iptal eder | Uygulama | Rezervasyon `IPTAL`, tek `AKTIF → IPTAL` geçmiş satırı | `162` / `3` |
| B'ye bildirim gider | — | **Tek** bildirim: "Beklediğiniz saat boşaldı." Kuyruk kaydı `BILDIRILDI`. Bildirim, iptal ile aynı işlemde oluştu (~0,03 sn sonra) | Bildirim `82` / `1` |
| B bildirimi görür ve slotu alır | Uygulama | Bildirimler ekranında tek kayıt; yeni rezervasyon `AKTIF` | `163` / `4` |

### Arıza akışı

| Adım | Nasıl | Sonuç | Kayıt |
| --- | --- | --- | --- |
| B rezervasyonunu iptal eder | Uygulama | `IPTAL`, tek geçmiş satırı | `163` / `4` |
| B arıza bildirir | Uygulama | Arıza `ACIK`; makine 1 `BOS → ARIZALI`, durum geçmişinde değiştiren `102` | Arıza `178` / `1` |
| B arızalı makinenin saatlerini açar | Uygulama | "Boş saat bulunamadı, Makine şu anda kullanılamıyor." | — |
| Aynı slota rezervasyon isteği | B için API | `GET .../slotlar` → `[]`; `POST /api/rezervasyonlar` → **`409 {"kod":"MAKINE_ARIZALI"}`**; aktif rezervasyon `0` | — |
| Yönetici bakım kaydeder | Yönetici için API | `POST /api/arizalar/{id}/bakim` → **`204`**; arıza `KAPALI`; makine `ARIZALI → BOS`, değiştiren `103` | Bakım `47` / `1` |
| B aynı slotu yeniden alır | Uygulama | Rezervasyon `AKTIF` (sunucu `201` döndürmeden uygulama kayıt göstermez; kayıt veritabanında doğrulandı) | `164` / `5` |

### Ceza ve yönetici raporu

| Adım | Nasıl | Sonuç |
| --- | --- | --- |
| Yönetici A'ya ceza ekler | Yönetici için API | `POST /api/cezalar` → **`201`** (ceza `100` / `1`) |
| Yönetici A'nın cezalarını listeler | Yönetici için API | `200`, yalnız eklenen ceza |
| Öğrenci ceza eklemeye veya raporu açmaya çalışır | B için API | İkisi de **`403`** |
| Yönetici raporu | Uygulama ve API | Uygulama ekranı, `GET /api/raporlar/ozet` ve veritabanı aynı değerleri verdi |

| Rapor alanı | Uygulama | API | Veritabanı |
| --- | --- | --- | --- |
| Makine 1 aktif rezervasyon | 1 | 1 | 1 (`makine_rezervasyon_ozeti`) |
| Makine 2 aktif rezervasyon | 0 | 0 | 0 |
| Açık arıza | 0 | 0 | 0 (`ariza.durum = 'ACIK'`) |
| Toplam ceza | 1 | 1 | 1 (`ceza`) |

Değerler iki çalıştırmada da aynıdır.

## Gözlemler

Aşağıdakiler hata değildir, akışları engellemedi. Ekip isterse ayrı iş olarak ele alınabilir.

1. **Kuyruğa katılma yalnızca yarış anında mümkün.** Boş saatler ekranı yalnızca boş slotları gösterir. "Kuyruğa katıl" düğmesi, B eski ekrandan dolu slotu onaylayıp "Bu saat dolu" (`409 SLOT_DOLU`) aldığında çıkar (`arayuz/lib/rezervasyon/bos_saatler.dart`). Tek emülatörde hesap değiştirilince B'nin ekranı A'nın rezervasyonundan önce açık kalamadığı için A'nın bu rezervasyonu API ile yapıldı. A'nın uygulamadan rezervasyon alması ve iptali ayrıca gösterildi.
2. **Bakım ve ceza için uygulamada ekran yok.** TODO bu adımları zaten API üzerinden tarif ediyor; ikisi de yönetici token'ıyla API'den yapıldı.
3. **Bildirimin `okundu` alanı değişmiyor.** B bildirimi ekranda gördükten sonra da `false` kaldı. API'de bildirimi okundu işaretleyen bir çağrı yok.
4. **Ceza zamanı iki biçimde dönüyor.** Ekleme cevabı `+03:00`, listeleme `Z` ofsetiyle geliyor. Aynı ana karşılık gelir; `arayuz/api/ceza_rapor.md` iki biçime de izin veriyor.
5. **Emülatör saati UTC.** Slot ekranda 07.00–08.00, bildirim saati de 3 saat geri görünüyor. Veritabanı ve API'de saatler doğru (10.00–11.00 İstanbul). 15. adım raporunda da aynı durum not edilmişti.
6. **Emülatör klavyesi.** Çalıştırma 1'de arıza açıklaması "Makine su almıyor." yazılmak istendi, ancak kayıt `Makine su almyor` olarak oluştu: bilgisayar klavyesinden emülatöre "ı" harfi iletilmedi. Sunucu Türkçe karakterleri doğru saklıyor; aynı veritabanındaki bildirim ve bakım metinlerindeki "ğ, ş, ı" doğru.

### Plan dışı kayıtlar

- Çalıştırma 1: B, kuyruk adımından önce slotu bir kez alıp hemen iptal etti (rezervasyon `161`). Kayıt ve geçmiş satırı kurallara uygun oluştu.
- Çalıştırma 2: A için API ile alınan ilk rezervasyon (`2`), B kuyruğa katılmadan iptal edildi; bu yüzden bildirim oluşmadı. Kuyruk adımı rezervasyon `3` ile baştan tekrarlandı.

## Kanıtlar

- [Kanıt sorguları](23_kanit_sorgulari.sql): iki çalıştırmanın sonunda psql ile çalıştırıldı.
- Çalıştırma 1 (`85e06d8`): [veritabanı dökümü](kosu1_85e06d8/veritabani.txt), [rapor API cevabı](kosu1_85e06d8/rapor_api.json) ve ekran görüntüleri:
  [dolu saat](kosu1_85e06d8/01_dolu_saat_kuyruga_katil.png) ·
  [kuyruğa katıldı](kosu1_85e06d8/02_kuyruga_katildi.png) ·
  [tek bildirim](kosu1_85e06d8/03_tek_bildirim.png) ·
  [arızalı makine](kosu1_85e06d8/04_arizali_makine_saat_yok.png) ·
  [yönetici raporu](kosu1_85e06d8/05_yonetici_raporu.png)
- Çalıştırma 2 (`7cb2831`): [veritabanı dökümü](kosu2_7cb2831/veritabani.txt), [rapor API cevabı](kosu2_7cb2831/rapor_api.json) ve ekran görüntüleri:
  [dolu saat](kosu2_7cb2831/01_dolu_saat_kuyruga_katil.png) ·
  [kuyruğa katıldı](kosu2_7cb2831/02_kuyruga_katildi.png) ·
  [tek bildirim](kosu2_7cb2831/03_tek_bildirim.png) ·
  [B'nin rezervasyonu](kosu2_7cb2831/04_b_rezervasyonu_aktif.png) ·
  [yönetici raporu](kosu2_7cb2831/05_yonetici_raporu.png)

Kanıt dosyalarında token veya parola yoktur. Veritabanı dökümlerindeki saatler `+03` ofsetlidir, ekran görüntülerindeki saatler UTC'dir.

## Tekrar çalıştırmak için

1. `development` ucundaki commit'i not edin. Spring Boot'u ve Flutter'ı bu commit'ten çalıştırın. Boş veritabanına `schema.sql` ve `ornek_veri.sql` yükleyin.
2. A ile slotu alıp iptal edin. B ile giriş yapıp makine 1'in 15.12.2026 saatlerini açık bırakın. A'nın rezervasyonunu API ile yapın (`POST /api/rezervasyonlar`, `{"slotId":1001}`). İki ayrı cihaz veya uygulama kopyası kullanılıyorsa bu adım da uygulamadan yapılabilir.
3. B slotu onaylar, "Bu saat dolu" uyarısından sonra kuyruğa katılır. **Kuyruk kaydını veritabanında görmeden A'nın iptaline geçmeyin.**
4. A uygulamadan iptal eder; `bildirim` tablosunda B için tek kayıt olmalı. B bildirimi görür ve slotu alır.
5. B iptal eder ve uygulamadan arıza bildirir. B'nin token'ıyla aynı slota istek `409 MAKINE_ARIZALI` dönmeli. Yönetici `POST /api/arizalar/{id}/bakim` ile `204` alır; B slotu uygulamadan tekrar alır.
6. Yönetici `POST /api/cezalar` ile ceza ekler. Yönetici ekranındaki dört değer `23_kanit_sorgulari.sql` sonuçlarıyla karşılaştırılır.
