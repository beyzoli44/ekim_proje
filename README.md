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
  - Beyza Mazıcı
- Arayüz
  - Beyza Mazıcı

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
- **`develop`** ana çalışma dalıdır. Bitmiş işler önce buraya birleşir.
- Her iş için `develop` dalından yeni bir dal açılır, iş bitince `develop`'a **Pull Request** açılır.

### Dal İsimlendirme

| Önek | Ne zaman kullanılır | Örnek |
|---|---|---|
| `feature/` | Yeni bir özellik | `feature/rezervasyon-olusturma` |
| `fix/` | Hata düzeltme | `fix/kuyruk-siralama-hatasi` |
| `docs/` | Sadece doküman değişikliği | `docs/readme-guncelleme` |

Dal isimlerinde Türkçe karakter ve boşluk kullanmayın; kelimeleri `-` ile ayırın.

### IntelliJ Üzerinden Adım Adım

1. **develop'ı güncelleyin:** Sağ alttaki dal adına tıklayın → **develop** → **Checkout**. Ardından **Git → Pull...** (veya `Ctrl+T`, **Update Project**) ile son hâli çekin.
2. **Yeni dal açın:** Sağ alttaki dal adına tıklayın → **+ New Branch** → isim olarak örneğin `feature/rezervasyon-olusturma` yazın → **Checkout branch** işaretli olarak **Create** deyin.
3. **Değişikliklerinizi yapın.**
4. **Commit atın:** Sol taraftaki **Commit** sekmesini açın (`Ctrl+K`), değiştirdiğiniz dosyaları işaretleyin, açıklayıcı bir mesaj yazın ve **Commit** deyin.
5. **Push edin:** **Git → Push...** (`Ctrl+Shift+K`) ile dalınızı GitHub'a gönderin.
6. **Pull Request açın:** GitHub'da repoya girin, çıkan **Compare & pull request** butonuna tıklayın. **base** olarak `develop`, **compare** olarak kendi dalınızı seçin, açıklama yazıp **Create pull request** deyin.
7. Bir ekip arkadaşınız inceleyip onayladıktan sonra PR `develop`'a birleştirilir. Ardından 1. adımdan devam ederek yeni işe geçebilirsiniz.
