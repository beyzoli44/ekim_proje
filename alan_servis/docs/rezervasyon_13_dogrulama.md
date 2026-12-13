# TODO 13 — Yerel rezervasyon API doğrulaması

## Uygulanan parçalar

- `Slot`, `Rezervasyon`, `RezervasyonGecmisi` entity'leri ve repository'leri SQL 03 ile eşlenir. Geçmişi PostgreSQL trigger'ı yazar; Java geçmiş repository'si yalnızca okur.
- `RezervasyonServisi`, Emir'in `RezervasyonIslemleri` ve `RezervasyonSahibiSorgusu` arayüzlerini uygular.
- Controller oluşturmayı `RezervasyonOlusturCommand`, iptali `RezervasyonYetkiProxy → RezervasyonIptalCommand` üzerinden çalıştırır.
- Baki'nin `OturumServisi.kimlikGetir` ve `OturumKimligi.rolDogrula` metotları kullanılır. Kullanıcı kimliği istek gövdesinden alınmaz.
- `slotOlustur(makineId, baslangic)`, bitişi `SlotYapilandirmasi.ornek().varsayilanSlotSuresi()` ile 60 dakika ileri hesaplar. Bu, demo/ekip kodunun kullanacağı servis metodudur; görevin dört HTTP ucuna yeni bir uç eklenmedi.
- Oluşturma slot satırında `PESSIMISTIC_WRITE` kilidi alır. Aynı slota ikinci istek ilk transaction'ın bitmesini bekler ve ardından `409 / SLOT_DOLU` alır. SQL'deki kısmi benzersiz indeks de korunur.
- Makine durumunu okurken `FOR SHARE` kilidi alınır; bu kontrol sırasında makinenin arıza durumu değiştirilerek rezervasyon kontrolü aşılamaz. `ARIZALI` için `409 / MAKINE_ARIZALI` döner.
- İptalde kayıt silinmez. Trigger durum değişimini kaydeder; commit sonrasında `SlotBosaldi(slotId)` yayımlanır. Rollback ve tekrar iptalde ek olay yoktur.

## Kurulum ve test

Java 21 ve PostgreSQL gerekir. Yalnızca ayrı bir test veritabanında sırasıyla SQL 01, 02, 03, 04 ve güncel `ornek_ortak_veri.sql` çalıştırılmalıdır. SQL 04 mevcut kuyruk/ceza testlerinin ve uygulama bileşenlerinin kullandığı tablolardır. Test bağlantısı ortam değişkenlerinden verilir:

```powershell
$env:SPRING_DATASOURCE_URL = 'jdbc:postgresql://localhost:5432/camasirhane_api13_test'
$env:SPRING_DATASOURCE_USERNAME = '<test_kullanicisi>'
$env:SPRING_DATASOURCE_PASSWORD = '<test_sifresi>'
.\mvnw.cmd -Dtest=RezervasyonApiTests test
```

Komut `alan_servis` klasöründen çalıştırılır. Java 21 `JAVA_HOME` üzerinden seçilmelidir. Gerçek sunucu portunu ve test bağlantısını kullanın. Demo giriş bilgileri `arayuz/api/oturum.md` içindedir; gerçek hesap kullanılmaz.

`RezervasyonApiTests` her test için ayrı makine ve slot hazırlar, yalnızca kendi kayıtlarını sonunda temizler. Ana uygulama veritabanında çalıştırılmamalıdır.

## Kabul senaryoları

1. Boş slot listeleme, `201` ile rezervasyon, rezervasyonlarım, sahibin gövdesiz `204` iptali ve trigger geçmişi.
2. B'nin A'nın kaydını iptal etmesinin `403` vermesi ve A'nın kaydının korunması.
3. Tarih ve makineye göre boş slot filtreleri; dolu slotun listeden çıkması.
4. Cevap alanları ve varsayılan 60 dakikalık slot süresi.
5. Dolu slot ve arızalı makine için ayrı `409` hata kodları.
6. İki ayrı thread ve veritabanı transaction'ıyla aynı slota gelen A/B isteklerinden tek `201`, tek `409` ve tek aktif kayıt.
7. İptal transaction'ı rollback olursa kayıt ve geçmiş geri alınır; olay yayımlanmaz.
8. Tekrar iptal tek geçmiş ve tek olay bırakır; kuyruk dinleyicisi gerekmez.
9. Oturumsuz/yetkisiz/eksik/geçersiz istek ve bulunamayan kayıt kontrolleri.

API alanları ve Rana için olay sözleşmesi: `arayuz/api/rezervasyon.md`.

Yerel doğrulamada 9 rezervasyon entegrasyon testi dahil toplam 36 backend testi başarılıdır (0 hata, 0 başarısızlık). Özet: `rezervasyon_13_test_sonuclari.txt`.

TODO 13'ün kod ve test maddeleri tamamlandı. Son geçiş koşulu PR'ın incelenip birleştirilmesini de içerdiğinden henüz işaretlenmedi. Ekiple gerçek Flutter demosu ve PR incelemesi/birleştirmesi bu yerel doğrulamadan ayrıdır.
