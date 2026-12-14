# 15. adım — pgAdmin ve backend doğrulaması

Tarih: 14 Aralık 2026. Backend kaynak sürümü: `development`, **d07b216c7682256d2eec45b3bcaf6dc1b99bed0e**.

Kullanıcının proje SQL dosyalarıyla kurduğu `camasirhane_demo` veritabanı kullanıldı. PostgreSQL 15 `localhost:5432`, backend `127.0.0.1:8080` üzerinde çalıştı. Backend JDK 21 ile başarıyla derlendi. Bu aşamada birim testleri yeniden çalıştırılmadı; gerçek HTTP istekleri ve SQL sorguları kullanıldı.

Yerel bağlantı `application-local.yml` ile sağlandı. Bu dosya Git tarafından yok sayılır; parola, token, APK, JAR ve bağlantı dosyası rapora veya teslim dosyalarına eklenmedi.

## Doğrulanan sonuçlar

| Kontrol | Sonuç |
| --- | --- |
| pgAdmin bağlantısı | `camasirhane_demo`, port `5432` |
| Şema ve demo verileri | 20 tablo, 3 demo kullanıcısı, 2 makine, slot `1001` |
| İptal trigger'ı | `trg_rezervasyon_iptal_gecmisi` etkin |
| Backend sağlık kontrolü | `UP` |
| Öğrenci A ve B girişi | Başarılı |
| B'nin ilk slot listesi | Slot `1001` boş |
| A'nın rezervasyonu | `201`, rezervasyon `1`, slot `1001`, kullanıcı `101` |
| A'nın rezervasyonlarını yeniden istemesi | Yeni kayıt listede bulundu |
| B'nin aynı slot isteği | `409`, `SLOT_DOLU` |
| B'nin A'nın kaydına iptal isteği | `403`; kayıt `AKTIF` kaldı |
| İptalden önce pgAdmin sorgusu | Yalnız A'ya ait tek aktif satır görüldü |
| A'nın kendi kaydını iptali | `204`; kayıt `IPTAL` |
| İptalden sonra pgAdmin sorgusu | Tek `AKTIF → IPTAL` geçmiş satırı ve işlem zamanı görüldü |
| İptal sonrası aktif kayıt sayısı | `0` |
| B'nin son slot listesi | Slot `1001` yeniden boş |

Rezervasyon kimliği `1`, bu veritabanındaki bu denemeye aittir. Başka bir gösterimde oluşan gerçek kimlik kullanılmalıdır. İptal edilmiş test rezervasyonu ve geçmişi pgAdmin'de incelemek için bırakıldı.

Bu son akış API ve pgAdmin üzerinden yapıldı. Önceki web ve Android emülatör kontrolleri [ilk raporda](15_dogrulama.md) belirtilen ayrı test ortamına aittir. Android uygulamasının bu son veritabanına yönlendirildiği veya fiziksel telefonda denendiği iddia edilmez.

## pgAdmin'de tekrar inceleme

`camasirhane_demo` üzerinde Query Tool açıp [salt okunur sorguları](15_pgadmin_sorgulari.sql) tek tek çalıştırın. İptal sonrası ilk sorgunun boş sonuç vermesi beklenir; geçmiş sorgusu iptal kaydını gösterir.

Ekip demosunda aynı sürümle tüm akışın gösterildiği Ayşe Beyza tarafından ayrıca teyit edildi. Bu kullanıcı teyidi, bu rapordaki doğrudan gözlenen teknik sonuçlardan ayrıdır.
