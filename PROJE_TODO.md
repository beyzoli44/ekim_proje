# Proje yapılacaklar listesi

Bu liste [README'deki kişi bazlı görevleri](README.md#kişi-bazında-yapılacaklar) uygulama sırasına koyar. **01 ile başlayın ve numara sırasını izleyin.** Her adımın sonunda yazan çıktı hazır olduğunda sıradaki sorumlu işi devralır. İlk çalışan demo 15. adımda, tam demo 23. adımda, iki dersin teslimi 24–26. adımlardadır.

## Dallar, inceleme ve demo verisi

- Her yeni görev dalını güncel `origin/development` üzerinden açın. Örneğin ilk adımda Emir, `git fetch origin` ve ardından `git switch -c feature/ortak-tablolar origin/development` çalıştırsın. İlk push için `git push -u origin feature/ortak-tablolar` kullanılsın. Diğer adımlarda komutlardaki dal adını ilgili başlıktan alın.
- İşin PR hedefi `development` olsun. Her adımda belirtilen inceleyen kişi, beklenen çıktıyı PR üzerinden kontrol edip birleştirsin. PR açıklamasına çalıştırılan kontrolü ve gözlenen sonucu yazın. 05. adımda Ayşe Beyza aynı dalı 13. adımda devam ettirecek. 15. ve 23–25. adımlar doğrudan `development` üzerinde yapılan doğrulamalardır. 26. adımda PR hedefi `main` olur.
- Java paket yolları `alan_servis/src/main/java/com/camasirhane/` dizinine göredir. SQL parçaları `veri_tabani/sql/` altında tutulur. Emir 11. adımda bu parçalardan `veri_tabani/schema.sql` dosyasını hazırlar. 11. adımdan sonraki bir SQL düzeltmesi, ilgili parça ve birleşik dosyada aynı PR'da yer alır.
- İlk demoda çamaşırhane `1`, çamaşır makinesi `1`, kurutma makinesi `2`, öğrenciler A `101` ve B `102`, yönetici `103` kullanılır. Slot `1001`, makine `1` için **çalıştırıldığı günün ertesi günü 10.00–11.00** aralığıdır. Demo sorgularında o günün tarihini kullanın. API saatlerini ofsetli ISO 8601 biçiminde gönderin. İki kişinin beklediği kuyruk kontrolünde öğrenci C `104` eklenir.
- Yerel PostgreSQL bağlantısı ve JDK 21 için [README'deki kurulumu](README.md#kurulum-adımları) kullanın. API kontrollerinde `localhost:8080` kullanılır. Flutter doğrulamasında sunucu adresi yapılandırmadan verilir. Android emülatörü aynı bilgisayardaki API'ye `10.0.2.2:8080` üzerinden erişir.

## Temel şema ve ilk ekranlar

### 01. Emir — Ortak tabloları kur
**Dal:** `feature/ortak-tablolar` · **İnceleyen:** Büşra

- [x] `veri_tabani/sql/01_ortak_tablolar.sql` dosyasında `yurt`, `blok`, `oda`, `camasirhane`, `rol` ve `kullanici` tablolarını oluştur. Birincil anahtarlar `id bigint`, yabancı anahtarlar `<tablo>_id bigint` olsun. Bloku yurda, odayı ve çamaşırhaneyi bloka, kullanıcıyı role ve odasına bağla. Öğrenciye oda zorunlu olsun. Görevli ve yönetici odasız oluşturulabilsin.
- [x] Kullanıcı için benzersiz `eposta` alanı ve parola özetini tutacak `sifre_hash` alanı aç. `veri_tabani/ornek_ortak_veri.sql` içine ortak yurt, blok, oda, çamaşırhane, üç rol ve A/B/yönetici kayıtlarını koy. Baki, girişte kullanılacak demo parola özeti biçimini 10. adımda teslim edecek.
- [x] **Geçiş koşulu.** Boş PostgreSQL veritabanında altı tablo kuruluyor, geçersiz `rol_id` ile kullanıcı eklenemiyor ve PR birleşti. Büşra `camasirhane.id` alanını kendi yabancı anahtarında kullanır.

### 02. Büşra — Makine tablolarını ekle
**Dal:** `feature/makine-tablolari` · **İnceleyen:** Emir

- [x] `veri_tabani/sql/02_makine_tablolari.sql` dosyasına `makine_turu`, `makine`, `yikama_programi` ve `makine_durum_gecmisi` tablolarını ekle. Makineyi çamaşırhaneye ve türüne bağla. Makine durumu `BOS`, `CALISIYOR` veya `ARIZALI` olsun. Geçmiş satırı makine kimliği, önceki durum, yeni durum ve değişiklik zamanını tutsun.
- [x] **Geçiş koşulu.** SQL 01'den sonra SQL 02 çalışıyor, geçersiz makine durumu reddediliyor ve PR birleşti. Ayşe Beyza slotta `makine.id` değerini, Baki makine sorgusunda `camasirhane_id` alanını kullanır.

### 03. Ayşe Beyza — Slot ve rezervasyon şemasını hazırla
**Dal:** `feature/rezervasyon-tablolari` · **İnceleyen:** Emir

- [x] `veri_tabani/sql/03_rezervasyon_tablolari.sql` dosyasına `slot`, `rezervasyon` ve `rezervasyon_gecmisi` tablolarını ekle. Slotu makineye, rezervasyonu slota ve öğrenciye bağla. Bitiş başlangıçtan sonra olsun. `AKTIF` kayıtlar için `slot_id` üzerinde kısmi benzersiz indeks ekle.
- [x] İptal trigger'ı rezervasyon kimliğini, eski ve yeni durumu ve işlem zamanını geçmişe yazsın. SQL 01–03'ü sırayla çalıştır. İlk aktif kaydı ekle, ikinciyi dene, ilkini iptal et, ikinciyi tekrar ekle.
- [x] **Geçiş koşulu.** İlk ikinci-kayıt denemesi reddediliyor, iptalden sonraki deneme başarılı, iptal geçmişinde bir satır var ve PR birleşti.

### 04. Baki — Makine listeleme API'sini teslim et
**Dal:** `feature/makine-listeleme-api` · **İnceleyen:** Büşra

- [x] `makine/` paketinde JPA eşlemelerini, repository'yi ve `GET /api/makineler?camasirhaneId=1` çağrısını yaz. Sorgu seçilen çamaşırhaneye göre filtrelesin.
- [x] `arayuz/api/makineler.md` içinde çamaşır ve kurutma makinesini içeren cevap dizisini yaz. Her nesne `id`, `ad`, `tur` ve `durum` alanlarını içersin. SQL 01–03 üzerine yerel iki makine kaydıyla API'yi çalıştır.
- [x] **Geçiş koşulu.** Çamaşırhane `1` iki kayıt, makinesi olmayan çamaşırhane boş dizi dönüyor ve PR birleşti. Beyza Mazıcı örnek JSON'u kullanabilir.

### 05. Ayşe Beyza — Rezervasyon API örneklerini Flutter'a ver
**Dal:** `feature/rezervasyon-api` · **Teslim alan:** Beyza Mazıcı

- [x] `arayuz/api/rezervasyon.md` dosyasına dört örnek koy. `GET /api/makineler/1/slotlar?tarih=YYYY-MM-DD` için `id`, `baslangic`, `bitis` alanlarını göster. `POST /api/rezervasyonlar` için `{"slotId":1001}` isteğini, `201` cevabını ve dolu slot için `409` cevabını göster. `GET /api/rezervasyonlarim` için öğrencinin kayıt dizisini, `DELETE /api/rezervasyonlar/{id}` için `204` ve `403` örneklerini yaz.
- [x] Rezervasyon cevabındaki alanları `id`, `slotId`, `makineId`, `baslangic`, `bitis` ve `durum` olarak sabitle. Alanları uygularken değiştirmen gerekirse aynı PR'da örnekleri de güncelle ve Beyza Mazıcı'ya bildir.
- [x] **Geçiş koşulu.** Dal GitHub'a gönderildi, Beyza Mazıcı iki API örneğini okuyabiliyor ve dört çağrının örnekleri tamam. Bu dalın PR'ı 13. adımın sonunda birleşir.

### 06. Beyza Mazıcı — Flutter ekranlarını örnek cevaplarla çalıştır
**Dal:** `feature/flutter-rezervasyon-ekranlari` · **İnceleyen:** Ayşe Beyza

- [x] Flutter projesini `arayuz/` içinde oluştur. Makine listesi için `lib/makine/makine_listesi.dart`, saat seçimi için `lib/rezervasyon/bos_saatler.dart`, rezervasyonlar için `lib/rezervasyon/rezervasyonlarim.dart` dosyalarını aç.
- [x] 04 ve 05'teki örnek JSON'ları kullan. Makine `1` seçilince slot `1001` görünsün. Onaydan sonra kullanıcı rezervasyonlarım ekranında makineyi ve 10.00–11.00 aralığını görsün.
- [x] **Geçiş koşulu.** Üç ekran emülatörde açılıyor, seçimden onaya kadar akış tamamlanıyor ve PR birleşti.

### 07. Rana — Kuyruk, ceza ve rapor görünümünü hazırla
**Dal:** `feature/kuyruk-ceza-rapor-sql` · **İnceleyen:** Ayşe Beyza

- [x] `veri_tabani/sql/04_kuyruk_ceza_rapor.sql` dosyasına `bekleme_kaydi`, `ceza_turu` ve `ceza` tablolarını ekle. Bekleme kaydında `slot_id`, `kullanici_id`, `katilma_zamani`, `oncelik` ve `durum` alanları bulunsun. Aynı öğrenci ve slot için iki `BEKLIYOR` satırını engelle. Cezayı öğrenciye ve ceza türüne bağla.
- [x] `makine_rezervasyon_ozeti` view'ında her makine için aktif rezervasyon sayısını ver. Aktif rezervasyonu olmayan makineyi sıfırla göster.
- [x] **Geçiş koşulu.** SQL 01–04 sırayla çalışıyor, yinelenen bekleme kaydı reddediliyor, iki örnek makine için view sırasıyla 1 ve 0 dönüyor ve PR birleşti.

### 08. Beyza Mazıcı — Arıza, bakım ve bildirim şemasını bitir
**Dal:** `feature/ariza-bakim-bildirim-sql` · **İnceleyen:** Baki

- [x] `veri_tabani/sql/05_ariza_bakim_bildirim.sql` içine `ariza`, `bakim`, `bildirim` ve `bildirim_turu` tablolarını ekle. Arızayı makine ve bildiren kullanıcıya, bakımı arıza ve görevliye, bildirimi kullanıcı, slot ve bildirim türüne bağla. Aynı öğrenci ve slot için yinelenen sıra bildirimini engelle.
- [x] `bakim_kaydet(ariza_id, gorevli_id, aciklama)` prosedürü açık arızaya bakım kaydı ekleyip arızayı kapatsın. Kapalı arızada aynı çağrının tekrarı ikinci bakım satırı üretmesin. Baki'ye imzayı ve sonucu, Büşra'ya bildirim tablosu alanlarını PR üzerinden aktar.
- [x] `05_ariza_bakim_bildirim.sql` ve `schema.sql` içine `trg_arizali_makine_rezervasyon_engelle` trigger'ını ekle. Arızalı makinede yeni ve yeniden etkinleştirilen rezervasyonların reddedildiğini, iptalin geçmişe yazıldığını doğrula.
- [x] **Geçiş koşulu.** SQL 01–05 kuruluyor. pgAdmin'de ilk bakım çağrısı bir satır ekleyip arızayı kapatıyor, tekrar çağrıda bakım sayısı bir kalıyor ve PR birleşti.

## Rezervasyonu uçtan uca çalıştırın

### 09. Emir — Command, Proxy ve Singleton kodunu teslim et
**Dal:** `feature/rezervasyon-kaliplari` · **İnceleyen:** Ayşe Beyza

- [x] `rezervasyon/` altında `RezervasyonOlusturCommand`, `RezervasyonIptalCommand` ve çağıracakları servis arayüzünü yaz. Oluşturma girdileri `kullaniciId` ve `slotId`, iptal girdileri `kullaniciId` ve `rezervasyonId` olsun. Arayüzü Ayşe Beyza 13. adımda uygulayabilsin.
- [x] `RezervasyonYetkiProxy` oturum kimliği ile rezervasyon sahibinin kimliğini karşılaştırsın ve farklı kimlikte iptal komutunu çalıştırmasın. `common/` içinde 60 dakikalık varsayılan slot süresini sağlayan tek örnekli yapılandırmayı hazırla. Ayşe Beyza bu süreyi slot bitişi hesaplanırken kullanır.
- [x] `tasarim_kaliplari/command.md`, `proxy.md`, `singleton.md` dosyalarına gerçek sınıfları, UML diyagramını ve gösterim adımını yaz.
- [x] **Geçiş koşulu.** Java kodu derleniyor, yetkisiz iptal kontrolünde iptal işlemi çağrılmıyor, Ayşe Beyza arayüzü okuyabiliyor ve PR birleşti.

### 10. Baki — Giriş ve oturum kimliğini teslim et
**Dal:** `feature/kullanici-oturum-api` · **İnceleyen:** Emir

- [x] `POST /api/oturum` isteğinde `eposta` ve `sifre` kabul et. Başarıda `200` ve `token`, `kullaniciId`, `rol`, `camasirhaneId` alanlarını döndür. Hatalı parolada `401` ver. Öğrencinin çamaşırhanesini oda ve blok ilişkisinden bul. Yönetici için atama yoksa alan boş olabilir.
- [x] `arayuz/api/oturum.md` dosyasına istek, cevap ve `Authorization: Bearer <token>` örneği koy. Emir, Ayşe Beyza ve Rana'ya servis içinde kimlik ve rolün nasıl okunacağını göster. Emir'e örnek SQL için iki öğrencinin ve yöneticinin demo parola özetlerini ver.
- [x] **Geçiş koşulu.** A ve yönetici doğru rolle giriş yapabiliyor, yanlış parola `401` dönüyor, Emir demo özetlerini almış ve PR birleşti.

### 11. Emir — Birleşik şemayı ve demo verisini hazırla
**Dal:** `feature/sema-entegrasyonu` · **İnceleyen:** Beyza Mazıcı

- [x] SQL 01–04 dosyalarındaki 16 tabloyu `veri_tabani/schema_taslak.sql` dosyasında birleştir. Boş PostgreSQL'de taslağın aynı tabloları, yabancı anahtarları, iptal trigger'ını ve rapor view'ını kurduğunu doğrula. ER diyagramında taslak kapsamını güncelle.
- [x] SQL 01–05 dosyalarını bu sırayla `veri_tabani/schema.sql` içinde birleştir. `veri_tabani/er_diyagrami.md` dosyasında 20 tabloyu ve yabancı anahtarları göster.
- [x] `veri_tabani/ornek_veri.sql` dosyasında ortak yurt, iki makine, A, B, yönetici, slot `1001` ve manuel ceza için bir tür hazırla. Baki'nin 10. adımda teslim ettiği demo parola özetlerini kullan. Sabit kimliklerden sonra otomatik üretilecek kimlikler mevcut kayıtlarla çakışmasın. SQL 01–04 üzerinde doğrula.
- [x] SQL 05 eklendiğinde arıza ve sıra bildirimi demosu için gerekli tür kayıtlarını `veri_tabani/ornek_veri.sql` dosyasına ekle.
- [x] `veri_tabani/README.md` içinde boş veritabanında çalıştırılacak iki dosyanın sırasını yaz. Önce `schema.sql`, ardından `ornek_veri.sql`.
- [x] **Geçiş koşulu.** Boş `camasirhane` veritabanında iki dosya hatasız çalışıyor. 20 tablo, iptal trigger'ı, rapor view'ı, bakım prosedürü, iki makine ve slot `1001` görünüyor. A, B ve yönetici giriş yapabiliyor. PR birleşti.

### 12. Büşra — Makine kalıplarını ve Repository diyagramını teslim et
**Dal:** `feature/makine-kaliplari` · **İnceleyen:** Baki

- [x] `makine/` paketinde Factory Method ile çamaşır ve kurutma makinesi türlerini oluştur. State ile `BOS → CALISIYOR → BOS` ve `BOS → ARIZALI → BOS` geçişlerini uygula. Geçerli geçişte geçmişe bir kayıt yaz. `ARIZALI → CALISIYOR` isteğinde makineyi ve geçmişi aynı bırak.
- [x] Baki'ye arıza açma ve bakım kapatmada çağıracağı metot imzalarını ver. `tasarim_kaliplari/factory_method.md`, `state.md` ve `repository.md` dosyalarını yaz. Repository diyagramında 04'te birleşen API → repository → PostgreSQL çağrısı görünsün.
- [x] **Geçiş koşulu.** İki makine türü oluşturulabiliyor, geçerli ve geçersiz geçişler belirtilen sonucu veriyor, arıza metotları Baki'ye aktarılmış ve PR birleşti.

### 13. Ayşe Beyza — Rezervasyon API'sini tamamla
**Dal:** 05'te açılan `feature/rezervasyon-api` · **İnceleyen:** Emir

- [x] Dalı güncel `development` ile eşitle. `rezervasyon/` içinde entity, repository, servis ve controller kodunu yaz. 09'daki arayüzü uygula ve komutları controller'a bağla. Oturumdaki kullanıcıyı 10'daki kimlik mekanizmasından al. Slot oluştururken bitişi 09'daki süreyle hesapla.
- [x] 05'teki dört API çağrısını çalıştır. Liste yalnızca seçilen tarih ve makinenin boş saatlerini, rezervasyonlarım yalnızca oturum sahibinin kayıtlarını versin. Dolu slot için `409` gövdesinde `kod: SLOT_DOLU`, arızalı makine için `409` gövdesinde `kod: MAKINE_ARIZALI` dön. Başka öğrenciye ait rezervasyonu iptal `403` dönsün. İki `409` örneğini `arayuz/api/rezervasyon.md` dosyasına ekle.
- [x] İptal veritabanına başarıyla kaydedilince `slotId` içeren `SlotBosaldi` olayını yayımla. Olay tipini Rana'ya teslim et. Kuyruk dinleyicisi henüz eklenmemişken iptal `204` dönebilsin.
- [x] **Geçiş koşulu.** A ve B aynı slota eşzamanlı istek attığında tek `201`, tek `409` ve tek aktif kayıt var. B, A'nın kaydını iptal edemiyor. A iptal ettiğinde bir geçmiş satırı ekleniyor. Dört API örneği gerçek cevaplarla eşleşiyor ve PR birleşti.

### 14. Beyza Mazıcı — Flutter rezervasyon ekranlarını gerçek API'ye bağla
**Dal:** `feature/flutter-rezervasyon-entegrasyonu` · **İnceleyen:** Ayşe Beyza

- [x] Giriş ekranını ekle. Sunucu adresini yapılandırmadan al ve giriş sonrası token'ı isteklerde kullan. Makine listesi, boş saatler, rezervasyon oluşturma, rezervasyonlarım ve iptal işlemlerini 04, 10 ve 13'teki API'lere bağla.
- [x] Yükleme, boş liste, giriş hatası ve bağlantı hatası durumlarını ekranda göster. `SLOT_DOLU` cevabında “Bu saat dolu”, `MAKINE_ARIZALI` cevabında “Makine şu anda kullanılamıyor” mesajını göster ve boş saatleri yenile.
- [x] **Geçiş koşulu.** A emülatörden rezervasyon yapabiliyor ve ekran yeniden açılınca kayıt veritabanından geliyor. B'nin önceden açık tuttuğu boş saat ekranından gelen çakışan isteği `409` alıyor. PR birleşti.

### 15. Ayşe Beyza — İlk demoyu güncel development üzerinden doğrula

- [x] Ayşe Beyza, temiz demo verisiyle ekip demosu için Spring Boot'u çalıştırır.
- [x] Baki, güncel `development` ve temiz demo verisiyle `/api/health` cevabının `UP` olduğunu, iki öğrencinin giriş yapabildiğini ve iki makinenin listelendiğini gösterir.
- [x] Beyza Mazıcı iki oturum açar. B slota ait ekranı açık tutarken A, `1001` slotunu alır. A rezervasyonlarım ekranını yeniden açar. B eski ekrandan aynı saati onaylar ve dolu saat mesajını görür.
- [x] Ayşe Beyza pgAdmin'de `1001` için yalnız A'ya ait bir aktif kayıt olduğunu gösterir. B'nin iptal isteğinin `403` döndüğünü, A'nın iptalinden sonra geçmiş satırı oluştuğunu kontrol eder.
- [x] **Geçiş koşulu.** Ekip tek bir `development` commit'i üzerinden giriş, listeleme, rezervasyon, çakışma ve iptali gösterdi. Kuyruk demosu için slot ve kullanıcı verileri yeniden hazırlanabilir.

**Tamamlanma (14 Aralık 2026):** Flutter web ve Android emülatöründe iki öğrenciyle rezervasyon, eski ekrandan çakışma, yeniden listeleme ve iptal kontrolleri geçti. Ardından `camasirhane_demo` veritabanına bağlanan backend ile `201`, `409 SLOT_DOLU`, yetkisiz iptalde `403` ve başarılı iptalde `204` doğrulandı; tek aktif kayıt ve iptal geçmişi pgAdmin'de gösterildi. Ayşe Beyza, ekiple aynı `development` sürümünde giriş, listeleme, rezervasyon, dolu saat uyarısı ve iptal akışının tamamını gösterdiklerini teyit etti. Test edilen commit'ler ve ekip teyidi [doğrulama raporunda](alan_servis/docs/demo15/15_dogrulama.md), son veritabanı kontrolleri [pgAdmin raporunda](alan_servis/docs/demo15/15_pgadmin_dogrulama.md) kayıtlıdır.

## Kuyruk, bakım, cezalar ve yönetici ekranı

### 16. Büşra — Strategy ve Observer kalıplarını teslim et
**Dal:** `feature/kuyruk-bildirim-kaliplari` · **İnceleyen:** Rana

- [x] `kuyruk/` paketine geliş sırası ve öncelik stratejilerini yaz. Geliş sırası en eski kaydı seçsin. Öncelik stratejisi önce yüksek önceliği, sonra en eski kaydı seçsin. İki kuralda zaman eşitse küçük kayıt kimliği kazansın. Rana'ya üretimde kullanacağı geliş sırası stratejisinin çağrısını ver.
- [x] `bildirim/` paketinde `SiraGeldi(kullaniciId, slotId)` olayını dinle. Beyza Mazıcı'nın tablolarıyla eşleyip ilgili öğrenciye sıra bildirimi yaz. Aynı olayı tekrar işlediğinde öğrenci ve slot için tek bildirim kalsın.
- [x] `tasarim_kaliplari/strategy.md` ve `observer.md` dosyalarına UML ve demo adımlarını koy.
- [x] **Geçiş koşulu.** Üç örnek kayıtla iki stratejinin farklı öğrenci seçtiği, aynı bildirimin iki kez kaydedilmediği gösterildi. Olay tipi Rana'ya teslim edildi ve PR birleşti.

### 17. Rana — Kuyruk ve bildirim API'lerini bağla
**Dal:** `feature/kuyruk-bildirim-api` · **İnceleyen:** Büşra

- [x] `POST /api/kuyruk` çağrısında `slotId` al ve başarılı girişte `201` ile `id`, `slotId` ve `durum` alanlarını dön. Öğrenci kendi aktif kayıt isteğini tekrarlarsa `409` ver. `DELETE /api/kuyruk/{id}` çağrısında öğrenci kendi kaydından ayrılabilsin ve `204` alsın. Başka öğrencinin kaydı için `403` dön. `GET /api/kuyrugum` oturumdaki öğrencinin `BEKLIYOR` kayıtlarını aynı üç alanla versin. Flutter uygulamayı yeniden açtığında ayrılma düğmesi için bu cevaptaki `id` değerini kullanacak.
- [x] `SlotBosaldi` olayında o slotun `BEKLIYOR` kayıtlarından ilk öğrenciyi seç. Seçilen kaydı `BILDIRILDI` yap ve `SiraGeldi` olayını yayımla. Kuyruk boşsa olay yayımlama. Öğrenci bildirimden sonra rezervasyonu normal API ile yapabilsin.
- [x] `GET /api/bildirimlerim` oturum sahibinin bildirimlerini `id`, `slotId`, `mesaj`, `olusturmaZamani` alanlarıyla versin. İstekleri ve cevapları `arayuz/api/kuyruk_bildirim.md` dosyasına koy.
- [x] Kuyruk kontrolü için yerel demo veritabanına `104` kimlikli C'yi, B ile aynı öğrenci rolü ve oda bağlantısıyla, ayrı bir e-posta adresiyle ekle. Baki'nin demo parola özeti biçimini kullan.
- [x] **Geçiş koşulu.** A slot sahibiyken B ve C bu sırayla katıldığında A'nın iptali yalnız B için bildirim oluşturuyor. C kaydı `BEKLIYOR` kalıyor. C yeniden giriş yaptıktan sonra API üzerinden bu kaydı listeleyip iptal edebiliyor. Beyza Mazıcı API örneklerine erişebiliyor ve PR birleşti.

### 18. Baki — Arıza ve bakım API'lerini bağla
**Dal:** `feature/ariza-bakim-api` · **İnceleyen:** Beyza Mazıcı

- [x] Arıza ve bakım isteklerinin alan doğrulamasını ve oturum rolü kontrollerini hazırla. Makine State geçişlerini kayıt işlemleriyle aynı servis transaction'ında çalışacak şekilde bağla.
- [x] `POST /api/arizalar` çağrısında oturumdaki öğrencinin `makineId` ve `aciklama` alanlarını al. Arızayı ekle, State üzerinden makineyi `ARIZALI` yap ve `201` dön.
- [x] `POST /api/arizalar/{id}/bakim` çağrısında görevli veya yönetici için bakım prosedürünü çalıştır. Durumu `BOS` yapmayı aynı servis transaction'ında tamamla ve `204` dön. Öğrenci isteğinde `403` dön.
- [x] Arıza ve bakım API örneklerini `arayuz/api/ariza.md` dosyasına yaz.
- [x] **Geçiş koşulu.** Arıza açıldığında yeni rezervasyon `409` alıyor. Yönetici bakım kaydını tamamlayınca arıza kapanıyor, makine boş görünüyor ve yeni rezervasyon alınabiliyor. PR birleşti.

### 19. Rana — Ceza API'sini ve rapor sorgularını teslim et
**Dal:** `feature/ceza-rapor-api` · **İnceleyen:** Emir

- [x] Yönetici için `POST /api/cezalar` çağrısında `kullaniciId`, `cezaTuruId` ve `aciklama` al, `201` dön. `GET /api/cezalar?kullaniciId=101` yalnız ilgili öğrencinin cezalarını dönsün. API örneklerini `arayuz/api/ceza_rapor.md` dosyasına yaz.
- [x] View'dan makine bazında aktif rezervasyon sayılarını, arıza tablosundan açık arıza sayısını ve ceza tablosundan toplam ceza sayısını okuyan üç sorgu metodu yaz. Emir'e sınıf ve metot adlarını PR üzerinden teslim et.
- [x] **Geçiş koşulu.** Yönetici örnek cezayı oluşturup listeliyor, öğrenci yönetici çağrılarına erişemiyor, üç sorgu pgAdmin sonuçlarıyla eşleşiyor ve PR birleşti.

### 20. Emir — Rapor Facade'ını birleştir
**Dal:** `feature/rapor-facade` · **İnceleyen:** Rana

- [x] `rapor/RaporFacade.java` içinde `ozetGetir()` ile mevcut makine ve ceza sorgularını, dışarıdan sağlanan açık arıza sayısıyla birleştir. Sonuçta `makineRezervasyonSayilari`, `acikArizaSayisi` ve `toplamCezaSayisi` alanlarını doldur. Makine sayıları için her öğede `makineId` ve `aktifRezervasyonSayisi` kullan.
- [x] Rana'nın açık arıza sorgusunu `RaporFacade` sınıfına bağla ve özeti üç gerçek sorguyla doğrula.
- [x] `tasarim_kaliplari/facade.md` dosyasına UML diyagramını ve üç sorgudan tek sonucu üreten çağrıyı ekle.
- [x] **Geçiş koşulu.** Sınıf derleniyor, üç alan beklenen değerlerle dönüyor, Rana çağıracağı metodu biliyor ve PR birleşti.

### 21. Rana — Yönetici raporunu API'den aç
**Dal:** `feature/rapor-api-entegrasyonu` · **İnceleyen:** Emir

- [x] `GET /api/raporlar/ozet` çağrısını `RaporFacade.ozetGetir()` metoduna bağla. Öğrenciye `403`, yöneticiye üç alanı içeren `200` dön. `arayuz/api/ceza_rapor.md` içine yönetici ve öğrenci örneklerini ekle.
- [x] **Geçiş koşulu.** Üç alanın değerleri aynı veriyle pgAdmin'de hesaplanan sonuçlarla eşleşiyor. Beyza Mazıcı rapor örneğine erişebiliyor ve PR birleşti.

### 22. Beyza Mazıcı — Kuyruk, bildirim, arıza ve rapor ekranlarını bağla
**Dal:** `feature/flutter-kuyruk-ariza-rapor` · **İnceleyen:** Rana

- [x] Rezervasyon isteği `SLOT_DOLU` döndüğünde aynı slot için “Kuyruğa katıl” düğmesini göster. “Kuyruğum” ekranında `GET /api/kuyrugum` ile kayıtları yükle. “Ayrıl” düğmesi seçilen kaydın `id` değeriyle silme isteği atsın ve listeyi yenilesin. Bildirim ekranında mesajı ve oluşturulma zamanını göster. Slot açıldığı bildirildiğinde öğrenci boş saat ekranına dönüp rezervasyon yapabilsin.
- [x] Makine ekranına arıza bildirme işlemini ekle. Yönetici raporunda makine başına aktif rezervasyonları, açık arıza sayısını ve toplam ceza sayısını göster. Öğrenci oturumunda yönetici raporu bağlantısını gösterme.
- [x] **Geçiş koşulu.** Emülatörde A rezervasyonu iptal ettiğinde B bildirimini görebiliyor. Öğrenci arıza bildirebiliyor, yönetici üç sayıyı ekranda okuyabiliyor ve PR birleşti.

## Tam demo, ders sunumları ve teslim

### 23. Beyza Mazıcı ve Baki — Tam demoyu temiz kurulumdan doğrulayın

- [x] Emir güncel `development` commit'ini kaydeder, boş veritabanına `schema.sql` ve `ornek_veri.sql` dosyalarını yükler. Baki Spring Boot'u ve Beyza Mazıcı Flutter'ı bu commit'ten çalıştırır.
- [x] Beyza Mazıcı A ile slotu alır, B ile kuyruğa girer ve A ile iptal eder. Rana, B'nin tek bildirim aldığını doğrular. Beyza Mazıcı B ile açılan slotu alır.
- [x] Beyza Mazıcı önce B'nin rezervasyonunu iptal edip slotu boşaltır, ardından makine için uygulamadan arıza bildirir. Ayşe Beyza aynı boş slota istek atıp makine arızalıyken `409` aldığını gösterir. Baki API üzerinden yöneticiyle bakım kaydeder. Ayşe Beyza aynı slota yeniden istek atıp `201` aldığını gösterir.
- [x] Rana yöneticiyle bir ceza kaydeder. Beyza Mazıcı yönetici ekranını açar. Rana makine başına aktif rezervasyon sayıları, açık arıza sayısı ve ceza sayısının pgAdmin ile eşleştiğini gösterir.
- [x] **Geçiş koşulu.** Aynı commit'ten tüm akışlar geçti. Bir kontrol başarısızsa ilgili adımın sahibi düzeltme PR'ı açar. Birleştikten sonra etkilenen akışı temiz veriyle tekrar çalıştırın.

**Tamamlanma (14 Aralık 2026):** Tam demo temiz veritabanından iki kez çalıştırıldı: `85e06d8` ve demo sırasında gelen arayüz değişikliğinden sonra `7cb2831` (kodu güncel `development` ile aynı). İki çalıştırmada da kuyrukta tek bildirim, arızalı makinede `409 MAKINE_ARIZALI`, bakımda `204`, bakım sonrası `201`, cezada `201`, öğrenciye `403` ve yönetici raporunun pgAdmin sorgularıyla eşleşmesi doğrulandı; düzeltme PR'ı gerekmedi. Doğrulamayı Baki tek başına yaptı; diğer ekip üyelerinin adımları da aynı kişi tarafından yürütüldü ve kutular Emir'in onayıyla işaretlendi. Sonuçlar, kanıtlar ve gözlemler [doğrulama raporunda](alan_servis/docs/demo23/23_dogrulama.md) kayıtlıdır.

### 24. Emir — Veritabanı Yönetim Sistemleri sunum provasını yönet

- [x] Emir boş PostgreSQL'de SQL 01–04 taslağındaki 16 tabloyu doğrular. Yerel provada aynı slottaki ikinci aktif rezervasyonun reddedildiğini, iptal geçmişinin yazıldığını ve rapor view'ının iki makine için 1 ve 0 döndürdüğünü gösterir.
- [x] Emir boş veritabanına kurulumu, 20 tabloyu ve ER diyagramını gösterir.
- [ ] Büşra bir makine durum geçişini ve geçmiş kaydını gösterir.
- [ ] Ayşe Beyza aynı slotta ikinci aktif kaydın reddedildiğini, iptalden sonra trigger kaydını gösterir.
- [ ] Rana rapor view'ında biri dolu, biri boş iki makinenin sayılarını gösterir.
- [ ] Beyza Mazıcı pgAdmin'de bakım prosedürünü çağırır. Bakım kaydının oluştuğunu, arızanın kapandığını ve tekrar çağrının ikinci kayıt üretmediğini gösterir.
- [ ] **Geçiş koşulu.** Beş sorumlu kendi bölümünü aynı şema üzerinden sırayla çalıştırabildi.

### 25. Büşra — Yazılım Tasarımı ve Kalıpları sunum provasını yönet

- [x] Emir yerel provada Command ve Proxy için rezervasyon oluşturma, çakışma ve iptal akışını, Singleton için yeni slotun 60 dakikalık süre ayarını doğrular.
- [x] Emir Facade için yönetici raporunun üç gerçek sorgudan tek çağrıyla oluştuğunu gösterir.
- [ ] Büşra Factory Method için iki makine türünü, State için geçerli ve reddedilen durum geçişini, Strategy için iki farklı seçimi, Observer için sıra bildirimini ve Repository için makine sorgusunu gösterir.
- [ ] Ayşe Beyza, Rana ve Baki sırasıyla rezervasyon, kuyruk/rapor ve makine/arıza API'lerini çalıştırır. Beyza Mazıcı ekrandan kullanıcı akışını gösterir.
- [ ] **Geçiş koşulu.** Dokuz UML dosyasındaki sınıflar kaynak kodla eşleşiyor ve her kalıbın çalıştığı işlem gösterilebiliyor.

### 26. Emir — Sunuma hazır sürümü main'e birleştir

- [ ] Emir, 23–25'te doğrulanan `development` sürümü için hedefi `main` olan PR açar. Açıklamaya doğrulanan commit'i ve iki ders demosunun çalıştırma sırasını ekler.
- [ ] Büşra PR'daki şema, çalıştırma adımları ve UML belgelerinin provada kullanılan sürümle eşleştiğini inceler. Onaydan sonra PR birleştirilir.
- [ ] **Tamamlanma koşulu.** `main` üzerinden boş veritabanı kurulabiliyor, Spring Boot ve Flutter çalışıyor, iki dersin demo adımları bu dosyadan izlenebiliyor.
