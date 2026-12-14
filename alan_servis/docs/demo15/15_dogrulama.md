# 15. adım — İlk demo yerel doğrulama sonuçları

14 Aralık 2026 tarihinde ilk backend ve Flutter kontrolleri, `development` dalının **aee2f376347720f037b970634d4c3c97391ddf95** commit'inden alınan aynı kaynak kopyasıyla yapıldı. Aşağıdaki web ve Android sonuçları bu sürüme aittir. Sonraki API ve pgAdmin doğrulaması **d07b216c7682256d2eec45b3bcaf6dc1b99bed0e** kaynak sürümüyle tamamlandı; ayrıntıları [pgAdmin raporunda](15_pgadmin_dogrulama.md) bulunur.

## Ortam

- JDK 21, Spring Boot ve PostgreSQL 17.
- Ayrı demo veritabanı `camasirhane_demo15_20261214`, yerel PostgreSQL portu `55433`, API portu `58080`.
- Başlangıçta `veri_tabani/schema.sql` ve `veri_tabani/ornek_veri.sql` ile 20 tablo ve temiz demo verileri kuruldu.
- Öğrenciler A `101`, B `102`; çamaşırhane `1`, makineler `1` ve `2`, slot `1001`.
- Test slotu 15 Aralık 2026 İstanbul saatiyle 10.00–11.00 idi. Tekrar kurulumda örnek verinin oluşturulduğu günün ertesi günü kullanılmalıdır.
- Web: Chrome'da iki bağımsız oturum. Android: tek emülatörde aynı Dart kodunu kullanan iki ayrı test uygulaması paketi; A ve B oturumları birbirinden bağımsızdır. Gerçek telefon ve iOS testi yapılmadı.
- Android derlemesi ayrı geçici kopyada üretildi. Yerel API adresi `http://10.0.2.2:58080` olarak verildi. Geçici Android debug yapılandırması yerel HTTP erişimine izin verdi. APK ve geçici platform dosyaları bu teslimin parçası değildir.

## Sonuçlar

| Kontrol | Gözlenen sonuç |
| --- | --- |
| `/api/health`, öğrenci girişleri ve listeleme | `UP`, iki başarılı giriş ve iki makine |
| B boş slotu açık tutarken A onaylar | A'ya rezervasyon oluştu; web kaydı `4`, Android kaydı `6` |
| A rezervasyonlarım ekranından çıkıp tekrar açar | Aktif rezervasyon yeniden listelendi |
| B eski ekrandan slot `1001` için onaylar | Web isteği `409`; hem web hem Android ekranında “Bu saat dolu” mesajı |
| Çakışmadan sonra SQL kontrolü | Yalnız A'ya (`101`) ait bir aktif rezervasyon |
| B, A'nın rezervasyonunu iptal etmeye çalışır | API üzerinden `403`; A'nın kaydı aktif kaldı |
| A kendi rezervasyonunu arayüzden iptal eder | Kayıt `IPTAL`; web isteği gövdesiz `204` |
| İptal geçmişi | Her test rezervasyonu için bir `AKTIF → IPTAL` geçmiş satırı |
| B listeyi iptalden sonra yeniler | Slot yeniden boş ve onaylanabilir göründü |

Android rezervasyonu `6` için geçmiş zamanı `2026-12-14 15:50:29.352008+03` olarak okundu. Son durumda slot `1001` için aktif kayıt sayısı `0` oldu. Emülatör UTC saat diliminde olduğundan aynı aralık ekranda 07.00–08.00 göründü.

Yetkisiz iptal kontrolü doğrudan yerel API üzerinden yapıldı; B'nin arayüzü A'nın rezervasyonunu zaten listelemez. SQL kontrolleri psql ile yapıldı.

## Kaydedilen kanıtlar

- [Bağımsız HTTP/SQL kontrol sonuçları](api_test_sonuclari.json)
- [Web ekran akışındaki HTTP durumları](web_http_istekleri.txt) — isteklerin saatleri UTC'dir; token/parola içermez.
- [Web iptali öncesinde tek aktif kayıt](web_aktif_kayit.txt)
- [Web iptali sonrası kayıt ve geçmiş](web_iptal_gecmisi.txt)

JSON sonuçları bağımsız API kontrolüne, HTTP kayıtları web ekran akışına aittir. Android sonuçları yukarıdaki gözlem tablosunda ayrıca belirtilmiştir.

## Tamamlanma ve ekip demosu teyidi

Yerel teknik kontroller ve pgAdmin gösterimi tamamlandı. Son kontrolde `camasirhane_demo` veritabanında A'ya ait tek aktif rezervasyon pgAdmin'de görüldü; B'nin iptal isteği `403` döndü, A'nın iptali `204` ile tamamlandı ve tek `AKTIF → IPTAL` geçmiş satırı pgAdmin'de gösterildi. Slot yeniden boş kaldı.

Ayşe Beyza, ekiple aynı `development` sürümünde giriş, makine listesi, rezervasyon, dolu saat uyarısı ve iptal akışının tamamını gösterdiklerini teyit etti. Bu bilgi ekip demosuna ilişkin kullanıcı teyididir; yukarıdaki teknik kontrollerden ayrı değerlendirilir. Ekip demosunun commit kimliği ayrıca kaydedilmediğinden belirli bir commit'e bağlanmaz. TODO 15'in tüm kutuları bu teyit ve tamamlanan kontroller doğrultusunda işaretlendi.

## Aynı gösterimi tekrar yapmak için

1. Ekip aynı `development` commit'ini seçer. API ve Flutter bu commit'ten çalıştırılır. Yeni, ayrı bir demo veritabanına `schema.sql` ve `ornek_veri.sql` uygulanır; mevcut çalışma veritabanı sıfırlanmaz.
2. Sağlık kontrolü, iki öğrenci girişi ve iki makine gösterilir. B boş slot ekranını açık tutar; A slotu alır ve rezervasyonlarım ekranını yeniden açar.
3. B eski ekrandan aynı slotu onaylar; dolu saat mesajı gösterilir.
4. A iptal etmeden önce pgAdmin'de aşağıdaki ilk iki sorgu gösterilir. Tek aktif kayıt bulunmalı ve `kullanici_id = 101` olmalıdır.
5. B'nin oturumuyla A'nın **o gösterimde oluşan** rezervasyon kimliğine `DELETE /api/rezervasyonlar/{id}` isteği gönderilir. `403` beklenir; kayıt aktif kalmalıdır. Kanıtlardaki `4` veya `6` kimlikleri yeni gösterimde sabit kullanılmaz.
6. A uygulamadan iptal eder. pgAdmin'de geçmiş sorgusu gösterilir; ilgili rezervasyon için tek `AKTIF → IPTAL` satırı beklenir. Aktif kayıt sayısı `0` olmalı ve B yenileyince slot yeniden görünmelidir.
7. Kuyruk demosu için gerekli slot ve kullanıcı verileri ayrıca hazırlanır. Bu doğrulama sonunda slot boş bırakıldı; kuyruk için ek kayıtlar bu adımda oluşturulmadı.

```sql
-- A rezervasyon aldıktan sonra, iptalden önce:
SELECT id, slot_id, kullanici_id, durum
FROM rezervasyon
WHERE slot_id = 1001 AND durum = 'AKTIF';

-- İptalden önce 1; iptalden sonra 0 beklenir:
SELECT COUNT(*) AS aktif_kayit
FROM rezervasyon
WHERE slot_id = 1001 AND durum = 'AKTIF';

-- A iptal ettikten sonra, o gösterimdeki rezervasyon kimliğiyle:
-- pgAdmin Query Tool'da :rezervasyon_id yerine gerçek sayıyı yazın.
SELECT rezervasyon_id, eski_durum, yeni_durum, islem_zamani
FROM rezervasyon_gecmisi
WHERE rezervasyon_id = :rezervasyon_id;
```

Normal kurulumda README'deki API portu `8080`, Android adresi `10.0.2.2:8080` kullanılır. Bu rapordaki farklı portlar yalnızca ayrı yerel test ortamına aittir.
