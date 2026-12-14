# Arayüz (Flutter Mobil Uygulaması)

Yurt Çamaşırhane Sıra ve Rezervasyon Sistemi için Flutter arayüzü.

## Bağlı API Uç Noktaları

| Ekran / İşlem | Uç Nokta |
| --- | --- |
| Giriş | `POST /api/oturum` |
| Makine listesi | `GET /api/makineler?camasirhaneId={id}` |
| Boş saatler | `GET /api/makineler/{makineId}/slotlar?tarih=YYYY-MM-DD` |
| Rezervasyon oluşturma | `POST /api/rezervasyonlar` |
| Rezervasyonlarım | `GET /api/rezervasyonlarim` |
| Rezervasyon iptal | `DELETE /api/rezervasyonlar/{id}` |
| Kuyruğa katılma | `POST /api/kuyruk` |
| Kuyruğum | `GET /api/kuyrugum` |
| Kuyruktan ayrılma | `DELETE /api/kuyruk/{id}` |
| Bildirimlerim | `GET /api/bildirimlerim` |
| Arıza bildirme | `POST /api/arizalar` |
| Yönetici raporu | `GET /api/raporlar/ozet` |

## Sunucu Adresi Yapılandırması

Sunucu adresi `API_BASE_URL` yapılandırma değişkeninden okunur (`lib/yapilandirma/uygulama_yapilandirmasi.dart`).

- Parametre verilmezse Android emülatörü için `http://10.0.2.2:8080`, diğer platformlar için `http://localhost:8080` kullanılır.
- Farklı bir adres vermek için `--dart-define=API_BASE_URL=...` kullanın.

## Kurulum ve Çalıştırma

1. Platform klasörleri (`android/` vb.) yerel kopyanızda yoksa `arayuz/` dizininde bir kez oluşturun:

```bash
cd arayuz
flutter create . --platforms=android
```

2. Bağımlılıkları indirin:

```bash
flutter pub get
```

3. Android emülatöründe çalıştırın (Spring Boot yerel makinede `8080` portunda çalışıyor olmalıdır):

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

> Android'de `http://` bağlantısı engellenirse `android/app/src/main/AndroidManifest.xml` içindeki `<application>` etiketine `android:usesCleartextTraffic="true"` ekleyin.

## Yerel Demo Hesapları

| Kullanıcı | E-posta | Parola |
| --- | --- | --- |
| Öğrenci A (`101`) | `ogrenci.a@example.com` | `DemoOgrenciA2026!` |
| Öğrenci B (`102`) | `ogrenci.b@example.com` | `DemoOgrenciB2026!` |
| Yönetici (`103`) | `yonetici@example.com` | `DemoYonetici2026!` |
