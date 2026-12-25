# Yazılım Tasarımı ve Veritabanı projesi

## Görev Dağılımı
- Veritabanı
  - Emir
  - Büşra
  - Ayşe Beyza
  - Rana
  - Beyza Mazıcı
- Alan ve servis
  - Ayşe Beyza
  - Rana
  - Baki
- Tasarım kalıpları
  - Emir
  - Büşra
- Arayüz
  - Beyza Mazıcı

## Kişi Bazında Yapılacaklar

**İlk demo hedefi.** Öğrenci A, Flutter'da yarın 10.00–11.00 için boş bir makine bulur, rezervasyon yapar ve uygulamayı yeniden açtığında kaydını görür. Öğrenci B aynı saati almaya çalıştığında API `409 Conflict` döndürür ve A'nın kaydı korunur. 
**Test kodu yazmayın. Bu proje için test koduna gerek yok.**

### Dal açma ve PR sırası

Herkes bugün kendi başlığının altındaki **1 numaralı dalı** güncel `development` üzerinden açsın. Her PR'ın hedefi `development` olsun. Sonraki dalı, önceki PR'ınız birleştikten sonra güncel `development` üzerinden açın. Bir adımın başka bir PR'a ihtiyacı varsa ilgili maddede belirtilmiştir. Önce o adımdaki dosya veya sözleşme taslağını hazırlayabilir, birleştirmeyi bağımlılık geldikten sonra yapabilirsiniz.

İlk dalını açmak için Emir'in örneği:

```bash
git fetch origin
git switch -c feature/ortak-tablolar origin/development
git push -u origin feature/ortak-tablolar
```

Diğer kişiler komutlardaki dal adını kendi ilk dalıyla değiştirsin. Her PR açıklamasına çalıştırdığınız adımları, beklenen sonucu ve gördüğünüz sonucu yazın. Örneğin “A için rezervasyon oluşturuldu. B aynı slotu isteyince 409 döndü. Veritabanında bir aktif kayıt kaldı.”

### Ortak dosyalar ve demo verisi

- Beş veritabanı sorumlusu SQL parçalarını kendi dosyasında geliştirir. Çalıştırma sırası `01_ortak_tablolar.sql` → `02_makine_tablolari.sql` → `03_rezervasyon_tablolari.sql` → `04_kuyruk_ceza_rapor.sql` → `05_ariza_bakim_bildirim.sql` şeklindedir. Yollar aşağıdaki görevlerde yazılıdır. Emir bu beş parçadan pgAdmin'de tek seferde çalıştırılacak `veri_tabani/schema.sql` dosyasını hazırlar. Sonraki şema değişikliğini önce sahibinin SQL parçasında yapın ve `schema.sql` dosyasını aynı değişiklikle güncelleyin.
- Demoda bir çamaşırhane, bir çamaşır makinesi, bir kurutma makinesi, iki öğrenci ve bir yönetici kullanın. Makine örnek kimlikleri `1` ve `2`, öğrenci kimlikleri `101` ve `102`, yönetici kimliği `103`, yarın 10.00–11.00 için slot kimliği `1001` olsun. Tarihi demo günü için güncelleyin. API'de tarih-saat değerlerini saat dilimi ofseti içeren ISO 8601 biçiminde gönderin.
- Java paketlerine verilen yollar `alan_servis/src/main/java/com/camasirhane/` altındadır. API örneklerini ilgili sahibin `arayuz/api/` altındaki Markdown dosyasına yazın. Her örnekte HTTP metodu, yol, istek gövdesi, başarı cevabı ve varsa hata cevabı bulunsun.

### Emir — Ortak tablolar, rezervasyon kalıpları ve rapor Facade

1. **`feature/ortak-tablolar`**
   - [ ] `veri_tabani/sql/01_ortak_tablolar.sql` dosyasında `yurt`, `blok`, `oda`, `camasirhane`, `rol` ve `kullanici` tablolarını oluştur. Birincil anahtarları `id bigint`, yabancı anahtarları `<tablo>_id bigint` olarak tanımla. Bloku yurda, odayı ve çamaşırhaneyi bloka, kullanıcıyı rolüne ve odasına bağla. Öğrenci için oda zorunlu olsun. Görevli ve yönetici kaydı oda olmadan açılabilsin.
   - [ ] `veri_tabani/ornek_ortak_veri.sql` dosyasına bir yurt, bir blok, bir oda, bir çamaşırhane ve üç rol ekle. İki öğrenci ve bir yönetici için ortak demo kimliklerini kullan. Dosyaları boş bir veritabanında sırayla çalıştır. Geçersiz `rol_id` ile kullanıcı eklemeyi dene. PostgreSQL kaydı reddetmeli.
2. **`feature/rezervasyon-kaliplari`**
   - [ ] `rezervasyon/` paketinde oluşturma ve iptal için `RezervasyonOlusturCommand` ile `RezervasyonIptalCommand` sınıflarını yaz. Komutların çağıracağı işlemleri bir arayüzde tanımla. Oluşturma işlemi `kullaniciId` ve `slotId`, iptal işlemi `kullaniciId` ve `rezervasyonId` alsın. Ayşe Beyza kendi PR'ında arayüzü servisle uygulasın ve controller'ı komutlara bağlasın. Emir'in PR'ı arayüz ve komutlarla önce birleşebilsin.
   - [ ] `RezervasyonYetkiProxy` üzerinden iptal isteğindeki oturum kimliğini rezervasyon sahibinin kimliğiyle karşılaştır. Başka öğrencinin isteği `403 Forbidden` ile sonuçlansın. `common/` içinde varsayılan slot süresini 60 dakika olarak veren tek örnekli yapılandırmayı kullan ve ilk slotu oluştururken bu ayarı okut.
   - [ ] `tasarim_kaliplari/` altında `command.md`, `proxy.md` ve `singleton.md` dosyalarına gerçek Java sınıflarını, UML diyagramını ve kalıbı çalıştıracak işlemi yaz. Proxy'ye farklı oturum ve sahip kimlikleri verildiğinde iptal işleminin çağrılmadığını doğrula. API üzerinden doğrulamayı Ayşe Beyza'nın PR'ında yapın.
3. **`feature/sema-entegrasyonu`**
   - [ ] Beş SQL parçası birleştikten sonra `veri_tabani/schema.sql` dosyasını hazırla. `veri_tabani/er_diyagrami.md` içinde 20 tabloyu ve yabancı anahtar ilişkilerini göster. `veri_tabani/ornek_veri.sql` ile ortak demo kayıtlarını, iki makineyi ve slotu hazırla. Tam şemayı ve örnek veriyi boş bir veritabanında çalıştır. Tabloları, trigger'ı, view'ı ve prosedürü pgAdmin'de göster.
4. **`feature/rapor-facade`**
   - [ ] Rana'nın `feature/ceza-rapor-api` dalındaki sorgu metotları hazır olduğunda `rapor/RaporFacade.java` içinde `ozetGetir()` metoduyla üç sonucu birleştir. API cevabında `makineRezervasyonSayilari`, `acikArizaSayisi` ve `toplamCezaSayisi` alanlarını döndür. `tasarim_kaliplari/facade.md` dosyasında çağrı zincirini ve UML diyagramını göster.

### Büşra — Makine şeması, State, Factory Method, Strategy ve Observer

1. **`feature/makine-tablolari`**
   - [ ] `veri_tabani/sql/02_makine_tablolari.sql` içine `makine_turu`, `makine`, `yikama_programi` ve `makine_durum_gecmisi` tablolarını yaz. Makineyi `camasirhane_id` ve `makine_turu_id` ile bağla. Durum değerleri `BOS`, `CALISIYOR` ve `ARIZALI` olsun. Geçmiş kaydında makine kimliği, önceki durum, yeni durum ve değişiklik zamanı bulunsun. Emir'in SQL'iyle birlikte çalıştır ve geçersiz durum değeri girilemediğini göster.
2. **`feature/makine-kaliplari`**
   - [ ] `makine/` paketinde Factory Method ile çamaşır ve kurutma makinesi türlerini oluştur. State ile `BOS → CALISIYOR → BOS` ve `BOS → ARIZALI → BOS` geçişlerini uygula. Geçerli geçişte geçmişe bir satır yaz. `ARIZALI → CALISIYOR` isteğinde durumu ve geçmişi koru. Baki'ye arıza açma ve kapatma işlemlerinde çağıracağı metotları ver.
   - [ ] `tasarim_kaliplari/` altında `factory_method.md` ve `state.md` dosyalarını yaz. Baki'nin makine listeleme repository'si birleştikten sonra `repository.md` içinde API'den PostgreSQL'e giden gerçek çağrıyı göster.
3. **`feature/kuyruk-bildirim-kaliplari`**
   - [ ] `kuyruk/` paketinde Strategy ile iki seçim kuralı yaz. İlk kural kayıt zamanına göre en erken geleni seçsin. İkinci kural önceliği yüksek kaydı, öncelik eşitse en erken geleni seçsin. Kayıt zamanı da eşitse küçük kayıt kimliği kazansın. Rana'nın API'sinde ilk kuralı kullanın. Üç örnek kayıtla iki stratejinin farklı seçim yaptığını göster.
   - [ ] Beyza Mazıcı'nın bildirim tabloları geldikten sonra `bildirim/` paketinde `SiraGeldi` olayından `kullaniciId` ve `slotId` okuyup ilgili öğrenci için tek bildirim kaydeden Observer'ı yaz. Olayın adını ve alanlarını Rana ile paylaş. `tasarim_kaliplari/strategy.md` ve `observer.md` dosyalarına UML ve demo adımlarını koy.

### Ayşe Beyza — Slot ve rezervasyon

1. **`feature/rezervasyon-tablolari`**
   - [ ] `veri_tabani/sql/03_rezervasyon_tablolari.sql` içine `slot`, `rezervasyon` ve `rezervasyon_gecmisi` tablolarını yaz. Slotu makineye, rezervasyonu slota ve öğrenciye bağla. Slot bitişi başlangıcından sonra olsun. `AKTIF` rezervasyonlar için `slot_id` üzerinde kısmi benzersiz indeks oluştur. Rezervasyon `IPTAL` olduğunda trigger ile eski ve yeni durumu, rezervasyon kimliğini ve işlem zamanını geçmişe yaz.
   - [ ] Emir ve Büşra'nın SQL dosyalarından sonra kendi dosyanı çalıştır. Aynı slotta ikinci aktif kaydın reddedildiğini, ilk kayıt iptal edilince yeni aktif kayıt açılabildiğini ve iptal geçmişinin oluştuğunu pgAdmin'de göster.
2. **`feature/rezervasyon-api`**
   - [ ] `arayuz/api/rezervasyon.md` dosyasına dört çağrıyı yaz. `GET /api/makineler/{makineId}/slotlar?tarih=YYYY-MM-DD` boş slotları `id`, `baslangic` ve `bitis` alanlarıyla versin. `POST /api/rezervasyonlar` gövdesinde `slotId` alsın ve `201 Created` ile oluşturulan kaydı dönsün. `GET /api/rezervasyonlarim` oturumdaki öğrencinin kayıtlarını dönsün. `DELETE /api/rezervasyonlar/{id}` başarılı iptalde `204 No Content` dönsün. Flutter örnekleri için rezervasyon cevabında `id`, `slotId`, `makineId`, `baslangic`, `bitis` ve `durum` alanlarını kullan.
   - [ ] `rezervasyon/` içinde entity, repository, servis ve controller kodunu yaz. Emir'in komutlarını ve yetki kontrolünü bağla. Kullanıcı kimliğini Baki'nin oturum bilgisinden al. Aynı slot için iki eşzamanlı istekten biri `201`, diğeri `409` almalı. Arızalı makineye yeni rezervasyon isteği `409` dönmeli. Öğrenci B, A'nın rezervasyonunu iptal etmeye çalıştığında `403` almalı.
   - [ ] İptal işlemi veritabanına başarıyla kaydedildiğinde `slotId` içeren `SlotBosaldi` olayını yayımla. Rana'nın kuyruk servisi bu olayı dinleyecek. İptal API'sini kuyruk servisi eklenmeden de çalıştırabilmelisin.

### Rana — Kuyruk, ceza ve rapor API'si

1. **`feature/kuyruk-ceza-rapor-sql`**
   - [ ] `veri_tabani/sql/04_kuyruk_ceza_rapor.sql` içine `bekleme_kaydi`, `ceza_turu` ve `ceza` tablolarını yaz. Bekleme kaydında `slot_id`, `kullanici_id`, `katilma_zamani`, `oncelik` ve `durum` bulunsun. Aynı öğrencinin aynı slotta ikinci `BEKLIYOR` kaydını engelle. Cezayı öğrenciye ve ceza türüne bağla.
   - [ ] `makine_rezervasyon_ozeti` view'ında makine kimliği ve aktif rezervasyon sayısı yer alsın. Aktif rezervasyonu olmayan makineyi de sıfırla göster. Biri dolu, biri boş iki makineyle sonucu doğrula.
2. **`feature/kuyruk-bildirim-api`**
   - [ ] Öğrencinin kuyruk kaydı için `POST /api/kuyruk` çağrısı `slotId` alsın ve `201` dönsün. Tekrar katılma isteği `409` dönsün. `DELETE /api/kuyruk/{id}` kendi kaydından ayrılan öğrenciye `204` dönsün. Ayrıca `GET /api/bildirimlerim` oturumdaki öğrencinin bildirimlerini `id`, `slotId`, `mesaj` ve `olusturmaZamani` alanlarıyla listelesin. İstek ve cevapları `arayuz/api/kuyruk_bildirim.md` dosyasına yaz.
   - [ ] Ayşe Beyza'nın `SlotBosaldi` olayını dinle. Büşra'nın Strategy ve Observer kodu birleştikten sonra açılan slot için ilk bekleyeni seç. Kayıt durumunu `BILDIRILDI` yap ve `kullaniciId` ile `slotId` içeren `SiraGeldi` olayını yayımla. Kuyruk boşsa olay yayımlama. Bildirim boşalan saatin haberini versin. Öğrenci rezervasyonu normal API'den oluştursun. İki bekleyenden yalnız ilkine bildirim kaydedildiğini göster.
3. **`feature/ceza-rapor-api`**
   - [ ] Yönetici için `POST /api/cezalar` çağrısında `kullaniciId`, `cezaTuruId` ve `aciklama` alıp `201` dön. `GET /api/cezalar?kullaniciId=101` ile öğrencinin cezalarını listele. View'ı okuyan sorguyu, açık arıza sayısı sorgusunu ve toplam ceza sayısı sorgusunu Emir'e ver.
   - [ ] Emir Facade'ı birleştirdikten sonra `feature/rapor-api-entegrasyonu` dalını aç. `GET /api/raporlar/ozet` çağrısını `RaporFacade.ozetGetir()` metoduna bağla. Öğrenci isteği `403`, yönetici isteği `200` dönsün. Üç sonucu pgAdmin ile karşılaştır. Cevapları `arayuz/api/ceza_rapor.md` içinde Beyza Mazıcı'ya teslim et.

### Baki — Makine listeleme, oturum, kullanıcı ve arıza servisleri

1. **`feature/makine-listeleme-api`**
   - [x] `arayuz/api/makineler.md` içine `GET /api/makineler?camasirhaneId=1` için çamaşır ve kurutma makinesi örneklerini yaz. Her kayıtta `id`, `ad`, `tur` ve `durum` bulunsun. Beyza Mazıcı ekranı bu örnekle kurabilir.
   - [x] Emir ve Büşra'nın tablolarıyla eşlenen Java sınıflarını ve Spring Data JPA repository'sini hazırla. Sorgu yalnızca parametredeki çamaşırhanenin makinelerini dönsün. Ortak demo verisiyle iki kayıt, makinesi olmayan çamaşırhane için boş liste bekle.
2. **`feature/kullanici-oturum-api`**
   - [x] `POST /api/oturum` çağrısı `eposta` ve `sifre` alsın. Başarıda `200` ile `token`, `kullaniciId`, `rol` ve `camasirhaneId` alanlarını dönsün. Geçersiz bilgilerde `401` dönsün. Çamaşırhane bilgisi öğrencinin oda ve blok ilişkisinden gelsin. Çamaşırhane ataması olmayan yönetici için alan boş olabilir.
   - [x] `arayuz/api/oturum.md` dosyasında `Authorization: Bearer <token>` örneğini yaz. Öğrenci, görevli ve yönetici kimliğine servis içinden erişim biçimini Emir, Ayşe Beyza ve Rana'ya teslim et.
3. **`feature/ariza-bakim-api`**
   - [x] `POST /api/arizalar` çağrısı oturumdaki öğrenciden `makineId` ve `aciklama` alıp `201` ile arıza kaydını dönsün. Büşra'nın State kodunu kullanarak makineyi `ARIZALI` yap. `POST /api/arizalar/{id}/bakim` görevli veya yöneticiden `aciklama` alsın ve Beyza Mazıcı'nın bakım prosedürünü çağırıp `204` dönsün.
   - [x] Bakım prosedürü ve State ile makineyi `BOS` durumuna alma işlemini aynı servis transaction'ında çalıştır. İstek ve cevapları `arayuz/api/ariza.md` dosyasına yaz. Öğrenci bakım açmaya çalışınca `403` bekle. Bir arıza aç, rezervasyonun reddedildiğini gör, ardından yetkili kullanıcıyla bakım kaydedip makinenin yeniden `BOS` olduğunu doğrula.

### Beyza Mazıcı — Flutter arayüzü ve veritabanı

1. **`feature/flutter-rezervasyon-ekranlari`**
   - [ ] Flutter projesini `arayuz/` içinde oluştur. `arayuz/lib/makine/makine_listesi.dart`, `arayuz/lib/rezervasyon/bos_saatler.dart` ve `arayuz/lib/rezervasyon/rezervasyonlarim.dart` ekranlarını oluştur. Baki ve Ayşe Beyza'nın örnek cevaplarıyla iki makineyi ve yarın 10.00 slotunu göster. Makine → saat → onay → rezervasyonlarım akışını emülatörde tamamla.
2. **`feature/ariza-bakim-bildirim-sql`**
   - [ ] `veri_tabani/sql/05_ariza_bakim_bildirim.sql` içine `ariza`, `bakim`, `bildirim` ve `bildirim_turu` tablolarını yaz. Arızayı makineye ve bildiren kullanıcıya, bakımı arızaya ve görevliye, bildirimi öğrenciye, slota ve bildirim türüne bağla. Sıra bildirimi için aynı öğrenci ve slotta yinelenen kayıtları önle.
   - [ ] `bakim_kaydet(ariza_id, gorevli_id, aciklama)` prosedürü açık arızaya bir bakım kaydı açıp aynı işlemde arızayı kapatsın. Kapalı arıza için tekrar çağrıldığında ikinci bakım kaydı oluşmasın. Parametreleri Baki'ye, bildirim tablosu alanlarını Büşra'ya ver. pgAdmin'de bakım, arıza durumu ve örnek bildirim satırını göster.
   - [x] `trg_arizali_makine_rezervasyon_engelle` trigger'ı ile arızalı makineye yeni rezervasyon yapılmasını engelle. Makine arızalansa bile öğrencinin mevcut rezervasyonunu iptal edebildiğini doğrula.
3. **`feature/flutter-rezervasyon-entegrasyonu`**
   - [ ] Makine, rezervasyon ve oturum API'leri birleştikten sonra giriş ekranını ekle ve ilk üç ekranı gerçek API'lere bağla. Yükleme, boş liste ve hata durumlarını ekranda göster. `409` gelirse “Bu saat dolu” mesajı ver ve boş saatleri yenile. Öğrenci A ile rezervasyon yap, uygulamayı yeniden açıp kaydı doğrula. Öğrenci B ile aynı saati almaya çalış ve A'nın kaydının korunduğunu göster.
4. **`feature/flutter-kuyruk-ariza-rapor`**
   - [ ] Rana'nın API'leriyle kuyruğa katılma, ayrılma ve bildirim listesini bağla. Baki'nin API'siyle arıza bildirme ekranını bağla. Yönetici raporunda makine başına aktif rezervasyonu, açık arıza sayısını ve ceza sayısını göster. Öğrenci A rezervasyonu iptal ettiğinde sıradaki öğrenci B'nin bildirimi gördüğünü ve yöneticinin raporu açabildiğini emülatörde doğrula.

### İki ders için teslim sırası

1. **İlk birleşen sürüm.** Beş SQL parçası, örnek veri, oturum, makine listeleme ve rezervasyon API'leri üzerinde ilk demo akışını `development` dalından çalıştırın. Sonraki demoya iptal, kuyruk ve bildirimi, son demoya arıza, bakım, ceza ve raporu ekleyin.
2. **Veritabanı Yönetim Sistemleri.** Emir boş veritabanına şema kurulumunu ve ER diyagramını, Büşra makine durum geçmişini, Ayşe Beyza çakışma kısıtını ve trigger'ı, Rana rapor view'ını, Beyza Mazıcı arızalı makineye rezervasyonu engelleyen trigger'ı ve bakım prosedürünü aynı veriler üzerinde göstersin.
3. **Yazılım Tasarımı ve Kalıpları.** Emir Command, Proxy, Singleton ve Facade'ı göstersin. Büşra Factory Method, State, Strategy, Observer ve Repository'yi göstersin. Her kalıp için ilgili UML dosyasını açın ve kalıbı kullanan API çağrısını veya kullanıcı işlemini çalıştırın.

---

## Proje Özeti

**Yurt Çamaşırhane Sıra ve Rezervasyon Sistemi**, yurtta kalan öğrencilerin çamaşır makinelerini önceden rezerve edebildiği, boş makine yoksa bekleme kuyruğuna girebildiği bir sistemdir. Yöneticiler makineleri, arızaları ve cezaları takip edip raporlar alabilir. Proje; bir Spring Boot backend, bir Flutter mobil uygulama ve bir PostgreSQL veritabanından oluşur.

## Teknolojiler

- **Java 21** – backend dili
- **Spring Boot** – backend çatısı (sürümü `alan_servis/pom.xml` içinde)
- **PostgreSQL** – veritabanı
- **Flutter** – mobil uygulama

## Klasör Yapısı

```
ekim_proje/
├── alan_servis/        Spring Boot backend (Java kodu, REST API)
├── arayuz/             Flutter mobil uygulaması (henüz oluşturulmadı)
├── tasarim_kaliplari/  Tasarım desenlerinin diyagramları ve açıklamaları
├── veri_tabani/        schema.sql ve veritabanı dokümanları
└── README.md           Bu dosya
```

| Klasör | Görevi |
|---|---|
| `alan_servis/` | Backend uygulaması. İş kuralları, REST endpoint'leri ve tasarım desenlerinin kodu burada. Paketler `com.camasirhane` altında özellik bazlı ayrılmıştır (`kullanici`, `makine`, `rezervasyon` vb.). |
| `arayuz/` | Flutter ile yazılacak mobil uygulama. |
| `tasarim_kaliplari/` | Desen diyagramları ve açıklamaları. Desen → paket eşlemesi bu klasörün README'sindedir. |
| `veri_tabani/` | Veritabanı ekibinin `schema.sql` dosyası. pgAdmin üzerinden elle çalıştırılır. |

## Gereksinimler

Bilgisayarınızda şunlar kurulu olmalı:

- **JDK 21** – Komut satırında `java -version` yazınca `21` görmelisiniz.
- **PostgreSQL + pgAdmin** – PostgreSQL kurulumu sırasında `postgres` kullanıcısı için belirlediğiniz şifreyi unutmayın.
- **IntelliJ IDEA** (Community sürümü yeterli)
- **Git**

> **Spring Boot ve Maven'ı ayrıca kurmanıza gerek yok.** Gerekli tüm kütüphaneler `alan_servis/pom.xml` dosyasına göre otomatik indirilir. Maven da proje içindeki Maven Wrapper (`mvnw`) sayesinde kendiliğinden gelir. Bu yüzden projeyi **ilk açtığınızda internet bağlantısı gerekir**; indirme birkaç dakika sürebilir.

## Kurulum Adımları

### 1. Repoyu klonlayın
IntelliJ açılış ekranında **Clone Repository** (veya **File → New → Project from Version Control**) seçin, repo adresini yapıştırın ve **Clone** deyin.

### 2. pgAdmin'de `camasirhane` veritabanını oluşturun
pgAdmin'de **Servers → PostgreSQL → Databases** üzerine sağ tıklayın, **Create → Database...** seçin, isim olarak `camasirhane` yazıp **Save** deyin. Tabloların nasıl oluşturulacağı `veri_tabani/README.md` dosyasında anlatılıyor.

### 3. `application-local.yml` dosyasını oluşturun
1. `alan_servis/src/main/resources/` klasörüne gidin.
2. `application-local.example.yml` dosyasını kopyalayın (IntelliJ'de dosyaya sağ tık → **Copy**, klasöre sağ tık → **Paste**).
3. Yeni dosyanın adını `application-local.yml` yapın.
4. İçindeki `SIFRENIZI_YAZIN` yazan yere kendi PostgreSQL şifrenizi yazın.

> Bu dosya `.gitignore` içinde olduğu için **asla commitlenmez**. Herkesin kendi bilgisayarında kendi dosyası olur.

### 4. IntelliJ'de backend'i Maven projesi olarak açın
- **Yöntem A:** **File → Open** ile `alan_servis/pom.xml` dosyasını seçin, **Open as Project** deyin.
- **Yöntem B:** Repoyu kök klasörden açtıysanız, `alan_servis/pom.xml` dosyasına sağ tıklayıp **Add as Maven Project** seçin.

Ardından **File → Project Structure → Project** bölümünde **SDK** olarak **21** seçili olduğundan emin olun. Sağ alttaki indirme işlemleri bitene kadar bekleyin.

### 5. Uygulamayı çalıştırın
`alan_servis/src/main/java/com/camasirhane/CamasirhaneApplication.java` dosyasını açın ve `main` metodunun yanındaki yeşil ▶ butonuna tıklayıp **Run** deyin. Konsolda `Started CamasirhaneApplication` yazısını görmelisiniz.

### 6. Kurulumu kontrol edin
Tarayıcıda şu adresi açın:

```
http://localhost:8080/api/health
```

Ekranda şunu görüyorsanız kurulum tamamdır:

```json
{"status":"UP"}
```

## Sık Karşılaşılan Hatalar

| Hata | Çözüm |
|---|---|
| **JDK sürümü yanlış** (`invalid target release: 21`, `Unsupported class file major version`) | **File → Project Structure → Project → SDK** kısmından JDK 21'i seçin. Ayrıca **Settings → Build, Execution, Deployment → Build Tools → Maven → Runner → JRE** ayarının da 21 olduğunu kontrol edin. |
| **PostgreSQL çalışmıyor** (`Connection to localhost:5432 refused`) | PostgreSQL servisi kapalıdır. Windows'ta **Hizmetler (services.msc)** içinden `postgresql-x64-...` servisini başlatın veya pgAdmin'den sunucuya bağlanmayı deneyin. |
| **Şifre yanlış** (`password authentication failed for user "postgres"`) | `application-local.yml` içindeki `username` ve `password` değerlerini kontrol edin. pgAdmin'e hangi şifreyle giriyorsanız o şifre yazılmalıdır. |
| **8080 portu dolu** (`Port 8080 was already in use`) | Büyük ihtimalle uygulama zaten başka bir pencerede çalışıyordur; IntelliJ'deki kırmızı ■ butonuyla durdurun. Başka bir program kullanıyorsa o programı kapatın. |
| **`application-local.yml` oluşturulmamış** (`Failed to configure a DataSource: 'url' attribute is not specified`) | Kurulum adımlarındaki 3. adımı yapın: `application-local.example.yml` dosyasını kopyalayıp adını `application-local.yml` yapın. |
| **Veritabanı yok** (`database "camasirhane" does not exist`) | pgAdmin'de `camasirhane` adında veritabanı oluşturun (2. adım). |

## Git Çalışma Akışı

- **`main`** dalı korumalıdır; doğrudan bu dala commit atılmaz.
- **`development`** ana çalışma dalıdır. Bitmiş işler önce burada birleştirilir.
- Her iş için `development` dalından yeni bir dal açılır. İş bitince hedefi `development` olan bir **Pull Request** açılır.

### Dal İsimlendirme

| Önek | Ne zaman kullanılır | Örnek |
|---|---|---|
| `feature/` | Yeni bir özellik | `feature/rezervasyon-olusturma` |
| `fix/` | Hata düzeltme | `fix/kuyruk-siralama-hatasi` |
| `docs/` | Sadece doküman değişikliği | `docs/readme-guncelleme` |

Dal isimlerinde Türkçe karakter ve boşluk kullanmayın; kelimeleri `-` ile ayırın.

### IntelliJ Üzerinden Adım Adım

1. **`development` dalını güncelleyin.** Sağ alttaki dal adına tıklayın → **development** → **Checkout**. Ardından **Git → Pull...** (veya `Ctrl+T`, **Update Project**) ile son hâli çekin.
2. **Yeni dal açın:** Sağ alttaki dal adına tıklayın → **+ New Branch** → isim olarak örneğin `feature/rezervasyon-olusturma` yazın → **Checkout branch** işaretli olarak **Create** deyin.
3. **Değişikliklerinizi yapın.**
4. **Commit atın:** Sol taraftaki **Commit** sekmesini açın (`Ctrl+K`), değiştirdiğiniz dosyaları işaretleyin, açıklayıcı bir mesaj yazın ve **Commit** deyin.
5. **Push edin:** **Git → Push...** (`Ctrl+Shift+K`) ile dalınızı GitHub'a gönderin.
6. **Pull Request açın.** GitHub'da repoya girin ve **Compare & pull request** butonuna tıklayın. **base** olarak `development`, **compare** olarak kendi dalınızı seçin. Açıklamayı yazıp **Create pull request** deyin.
7. Bir ekip arkadaşınız inceleyip onayladıktan sonra PR'ı `development` dalına birleştirin. Yeni işe başlarken 1. adımdan devam edin.
