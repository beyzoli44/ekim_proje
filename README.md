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

**İlk ortak hedef:** Bir öğrenci uygulamada yarın 10.00–11.00 için boş bir makine görsün, rezervasyon yapsın ve ekranı yeniden açtığında rezervasyonunu görebilsin. İkinci öğrenci aynı saati almaya çalıştığında ilk rezervasyon korunsun. Herkes aşağıdaki **İlk iş** maddesiyle paralel başlayabilir.

Mevcut iskelette Spring Boot'un `/api/health` uç noktası hazır. İş paketlerinde henüz uygulama kodu yok. [Veritabanı planı](veri_tabani/README.md) 20 tablo, trigger, view ve stored procedure öngörüyor. [Tasarım kalıpları planı](tasarim_kaliplari/README.md) dokuz kalıbı ilgili Java paketleriyle eşliyor. Aşağıdaki tablo adları, API yolları ve iş kuralları ekip için önerilen başlangıç tasarımıdır.

### Emir — Ortak tablolar, rezervasyon komutları ve yetki kontrolü

- [ ] **İlk iş:** `yurt → blok → çamaşırhane`, `blok → oda` ve `kullanıcı → rol` ilişkilerini çiz. Altı tablonun (`yurt`, `blok`, `oda`, `camasirhane`, `kullanici`, `rol`) anahtarlarını belirle. Kullanıcı ve çamaşırhane kimliklerinin adını ve tipini bugün ekiple paylaş.
- [ ] Bu altı tablonun SQL'ini yaz. Diğer dört veritabanı sorumlusunun bölümlerini bağımlılık sırasıyla `veri_tabani/schema.sql` içinde birleştir. Tüm ilişkileri gösteren ER diyagramını son şemayla karşılaştır.
- [ ] Ayşe Beyza ile oluşturma ve iptal metotlarını belirle. `rezervasyon` paketinde iki işlemi **Command** ile kapsülle. **Proxy** ile oturumdaki öğrencinin yalnızca kendi rezervasyonunu iptal edebilmesini sağla. `common` içinde rezervasyon ayarlarını tutan **Singleton** örneğini gerçek işlemde kullan.
- [ ] `rapor` paketinde Rana'nın makine, arıza ve ceza sorgularını tek metotta birleştiren **Facade** sınıfını yaz. Rana'ya rapor API'sinden çağıracağı metodu teslim et.
- [ ] **Tamamlanma kontrolü:** Boş bir `camasirhane` veritabanına şemayı pgAdmin'den kur ve 20 tabloyu göster. İki öğrenciyle iptal dene. Sahibi iptal edebilmeli, diğer öğrencinin isteğinde kayıt korunmalı.

### Büşra — Makine verisi, makine davranışı ve sıra seçimi

- [ ] **İlk iş:** Bir çamaşır ve bir kurutma makinesi örneği hazırla. `makine_turu`, `makine`, `yikama_programi` ve `makine_durum_gecmisi` tablolarının alanlarını yaz. Makinenin kimliğini, çamaşırhane bağlantısını ve durum değerlerini Baki ile Ayşe Beyza'ya ver.
- [ ] Dört tablonun SQL'ini yaz. `makine` paketinde **Factory Method** ile iki makine türünü oluştur. **State** ile “boş → çalışıyor → boş” ve “boş → arızalı → boş” geçişlerini uygula. Her geçişi makine durum geçmişine kaydet. Baki'nin arıza servisinden çağıracağı metodu birlikte belirleyin.
- [ ] `kuyruk` paketinde **Strategy** ile sıradakini seç. İlk demo için geliş sırasını kullan. İkinci bir seçim kuralını örnek veriler üzerinde göster. Rana'ya iki kuralın da kullandığı metodu teslim et.
- [ ] `bildirim` paketinde **Observer** ile Rana'nın yayımladığı “sıran geldi” olayını dinle ve Beyza Mazıcı'nın bildirim tablolarına ilgili öğrenci için kayıt ekle. **Repository** kalıbının UML diyagramını Baki'nin çalışan makine sorgusu üzerinden çiz.
- [ ] **Tamamlanma kontrolü:** Arızalı makineyi başlatma girişimi reddedilmeli. Aynı üç bekleme kaydında iki stratejinin kimi seçtiğini ve nedenini gösterebilmelisin.

### Ayşe Beyza — Zaman dilimleri ve rezervasyon

- [ ] **İlk iş:** Bir makine, bir saat dilimi ve iki öğrenci için örnek hazırla. Baki ve Beyza Mazıcı ile boş saat listeleme, rezervasyon oluşturma, öğrencinin rezervasyonlarını görme ve iptal işlemlerinin istek/cevap örneklerini paylaş.
- [ ] `slot`, `rezervasyon` ve `rezervasyon_gecmisi` tablolarını yaz. Bitiş saatinin başlangıçtan sonra olmasını ve bir slotta en fazla bir aktif rezervasyon bulunmasını PostgreSQL kısıtlarıyla güvenceye al. Durum değişiminde geçmiş satırı ekleyen **trigger**'ı yaz.
- [ ] `rezervasyon` paketinde listeleme, oluşturma, geçmişi görme ve iptal API'lerini yaz. Oluşturma ve iptali Emir'in komutlarına bağla. Dolu slot isteğine `409 Conflict` döndür. İptal edilen slotu Rana'nın kuyruk işlemine bildir.
- [ ] **Tamamlanma kontrolü:** İki öğrenci son boş saati aynı anda istediğinde tek aktif kayıt kalmalı. İptalden sonra geçmiş tablosunda değişiklik görünmeli ve bekleyen yoksa saat yeniden alınabilmeli.

### Rana — Bekleme kuyruğu, cezalar ve yönetici raporu

- [ ] **İlk iş:** Aynı slotu bekleyen iki öğrenci için katılma sırasını ve biri ayrıldığında ne olacağını yaz. `bekleme_kaydi`, `ceza_turu` ve `ceza` tablolarının alanlarını çıkar. Ayşe Beyza ile iptal edilen slotun hangi bilgiyle kuyruğa iletileceğini belirle.
- [ ] Üç tablonun SQL'ini yaz. Aynı öğrencinin aynı slotta iki aktif sıra kaydı açmasını engelle. Kuyruğa katılma ve ayrılma API'lerini yaz. Yer açılınca Büşra'nın seçim kuralını çağır ve seçilen öğrenci için Büşra'nın bildirim kodunun dinleyeceği “sıran geldi” olayını yayımla.
- [ ] Yöneticinin ceza kaydetmesi ve listelemesi için servis yaz. Makine başına aktif rezervasyon sayısını veren SQL **view**'ını oluştur. Emir'e bu görünümü okuyan sorguyu ve arıza/ceza sayısı sorgularını teslim et. Yönetici raporu API'sinden Emir'in **Facade** sınıfını çağır.
- [ ] **Tamamlanma kontrolü:** İki öğrenci beklerken iptal edilen slot için ilk öğrenciye bir bildirim ulaşmalı. Yönetici raporundaki sayılar aynı örnek verilerle pgAdmin'de aldığın sonuçlarla eşleşmeli.

### Baki — Kullanıcı, yurt, makine ve arıza servisleri

- [ ] **İlk iş:** İlk demo için `GET /api/makineler` cevabını iki örnek makineyle yaz. Beyza Mazıcı bu örnekle ekranı kurarken sen Emir ve Büşra'nın tablo alanlarına göre Java sınıflarını hazırlayabilirsin. Makine listesini çamaşırhane kimliğine göre okuyan Spring Data JPA repository'sini yaz.
- [ ] `kullanici` ve `yurt` paketlerinde öğrenci, görevli ve yönetici rollerini, giriş işlemini ve kullanıcının yurt bağlantısını uygula. Giriş yapan kullanıcının kimliğinin ve rolünün servislere nasıl aktarılacağını Emir ve Beyza Mazıcı'ya göster.
- [ ] `makine` ve `ariza` paketlerinde çamaşırhaneye göre makine listeleme, arıza bildirme ve bakım sonrası arızayı kapatma işlemlerini yaz. Durum değişimini Büşra'nın State koduna, bakım kaydını Beyza Mazıcı'nın SQL prosedürüne bağla. Arızalı makineyi rezervasyona kapatmak için Ayşe Beyza ile aynı durum bilgisini kullan.
- [ ] **Tamamlanma kontrolü:** Öğrenci arıza bildirdiğinde makine arızalı görünmeli ve yeni rezervasyon alamamalı. Görevli bakım kaydıyla arızayı kapattığında makine tekrar kullanılabilmeli.

### Beyza Mazıcı — Flutter arayüzü ve veritabanı

- [ ] **İlk iş:** `arayuz/` içinde Flutter projesini oluştur. Baki ve Ayşe Beyza'nın örnek cevaplarıyla önce üç ekranı hazırla: makine listesi, makinenin boş saatleri ve rezervasyonlarım. Öğrenci bir saate dokunup onay verdikten sonra rezervasyonunu listede görebilmeli.
- [ ] `ariza`, `bakim`, `bildirim` ve `bildirim_turu` tablolarını yaz. Bakım kaydı açıp ilgili arızayı tek işlemde kapatan PostgreSQL **stored procedure**'ünün parametrelerini Baki'ye ver.
- [ ] Bildirim tablolarının alanlarını Büşra ile paylaş. pgAdmin'de bir öğrenci için örnek sıra bildirimi ekle. Açık bir arıza üzerinde bakım prosedürünü çalıştırıp bakım kaydının oluştuğunu ve arızanın kapandığını doğrula.
- [ ] **Tamamlanma kontrolü:** İlk üç ekranı gerçek API'ye bağla. Ardından giriş, kuyruğa katılma, bildirimleri görme, arıza bildirme ve yönetici raporu akışlarını bağla. İki öğrenci ve bir yöneticiyle rezervasyon, sıra bildirimi ve rapor akışını cihazda veya emülatörde göster.

### İki ders için teslim sırası

1. **İlk buluşma:** Yukarıdaki ilk işleri yan yana koyun. Tek bir makine, slot ve öğrenci örneği üzerinde anlaşın. SQL sütunları, Java alanları ve Flutter'ın okuyacağı JSON alanları için aynı örneği kullanın.
2. **İlk çalışan sürüm:** Önce yalnızca öğrenci → boş saat → rezervasyon → rezervasyonlarım akışını PostgreSQL'den Flutter'a kadar çalıştırın. Sonra iptal ve kuyruk bildirimini, ardından arıza, bakım, ceza ve raporları birleştirin.
3. **Veritabanı Yönetim Sistemleri sunumu:** Emir şemayı ve ER diyagramını, Ayşe Beyza çakışma kısıtını ve trigger'ı, Beyza Mazıcı bakım prosedürünü, Rana rapor görünümünü, Büşra da makine durum geçmişini aynı örnek veriler üzerinde göstersin.
4. **Yazılım Tasarımı ve Kalıpları sunumu:** Emir ve Büşra, sahip oldukları her kalıp için `tasarim_kaliplari/` altında çözülen problemi, gerçek sınıfların UML diyagramını ve kalıbı çalıştıran kullanıcı işlemini belgelendirsin. Ayşe Beyza, Rana ve Baki bu işlemleri ilgili API'den çalıştırabilsin.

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
