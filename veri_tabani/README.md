# Çamaşırhane veritabanı

Uygulama PostgreSQL kullanır. Spring Boot tabloları otomatik oluşturmaz (`ddl-auto: none`). İlk kurulumda [schema.sql](schema.sql) dosyasını çalıştırın. Bu dosya [sql/](sql/) klasöründeki 01–05 betiklerini birleştirir ve 20 tablo, 3 tetikleyici, 2 prosedür, 1 görünüm ve 1 materyalize görünüm oluşturur.

Tabloların ilişkilerini [ER diyagramında](er_diyagrami.md), demo hesaplarının giriş bilgilerini [oturum belgesinde](../arayuz/api/oturum.md) bulabilirsiniz.

## pgAdmin ile ilk kurulum

1. pgAdmin'de **Servers** altında PostgreSQL sunucunuza bağlanın.
2. **Databases** üzerine sağ tıklayın ve **Create → Database...** seçeneğini açın. **Database** alanına `camasirhane` yazın ve **Save** düğmesine basın.
3. Yeni veritabanına sağ tıklayın ve **Query Tool** seçeneğini açın.
4. **Open File** ile [schema.sql](schema.sql) dosyasını açın. **Execute** (▶) düğmesine veya **F5** tuşuna basın. **Messages** sekmesinde hata olmadığını kontrol edin.
5. Aynı veritabanında [ornek_veri.sql](ornek_veri.sql) dosyasını açıp çalıştırın. **Messages** sekmesini tekrar kontrol edin.

Her dosyayı bir kez çalıştırın. Mevcut bir kurulumda yalnızca günlük raporu eklemek için [güncelleme adımlarını](#mevcut-veritabanına-günlük-raporu-ekleme) izleyin.

### Kurulumu kontrol etme

Demo verisi bir çamaşırhane, iki makine, iki öğrenci, bir yönetici, bir ceza türü ve `SIRA_GELDI` bildirim türünü ekler. İlk makine için 1001 numaralı slotu, dosyayı çalıştırdığınız günün ertesi günü Türkiye saatiyle 10.00–11.00 arasına açar.

Query Tool'da aşağıdaki sorguyu çalıştırın. Sonuçta iki makine görmelisiniz. Demo verisi rezervasyon içermediği için her iki makinenin aktif rezervasyon sayısı 0 olmalıdır.

```sql
SELECT makine_id, aktif_rezervasyon_sayisi
FROM public.makine_rezervasyon_ozeti
ORDER BY makine_id;
```

## Veritabanı nesneleri

### Tetikleyiciler (Triggers)

Tetikleyiciler, ilgili satır eklendiğinde veya güncellendiğinde otomatik çalışır.

- [`trg_rezervasyon_iptal_gecmisi`](sql/03_rezervasyon_tablolari.sql#L64) — Bir rezervasyonun durumu `IPTAL` olarak değiştiğinde, güncellemeden sonra rezervasyon kimliğini ve durum değişikliğini `rezervasyon_gecmisi` tablosuna kaydeder. Zaten iptal edilmiş bir rezervasyon için ikinci kayıt oluşturmaz.
- [`trg_ariza_kapanma_zamani`](sql/05_ariza_bakim_bildirim.sql#L41) — Bir arıza `ACIK` durumundan `KAPALI` durumuna geçtiğinde, satır kaydedilmeden önce boş olan `kapanma_zamani` alanını `now()` ile doldurur. Girilmiş bir zamanı korur. Hem doğrudan SQL güncellemelerinde hem de `bakim_kaydet` çağrısında çalışır.
- [`trg_arizali_makine_rezervasyon_engelle`](sql/05_ariza_bakim_bildirim.sql#L75) — Aktif bir rezervasyon oluşturulurken, yeniden etkinleştirilirken veya başka bir slota taşınırken hedef makinenin durumunu kontrol eder. Makine `ARIZALI` ise işlemi reddeder. Mevcut rezervasyonlar korunur ve iptal edilebilir.

Mevcut bir kurulumda bu son tetikleyiciyi eklemek için PostgreSQL 14 ve üzeri sürümlerde [SQL 05 dosyasının 47–79. satırlarını](sql/05_ariza_bakim_bildirim.sql#L47-L79) Query Tool içinde çalıştırın.

### Prosedürler (Procedures)

- [`bakim_kaydet`](sql/05_ariza_bakim_bildirim.sql#L114) — [Arıza servisi](../alan_servis/src/main/java/com/camasirhane/ariza/JdbcArizaKayitlari.java#L67) bu prosedüre arıza kimliğini, görevli kimliğini ve bakım açıklamasını iletir. Prosedür açık arıza için bir bakım kaydı ekler ve arızayı kapatır. Arıza zaten kapalıysa işlem yapmadan döner.
- [`gunluk_makine_rezervasyon_ozeti_yenile()`](sql/04_kuyruk_ceza_rapor.sql#L63) — Günlük rezervasyon raporunu yeniden hesaplar. Yenileme sırasında önceki sonuçlar okunabilir.

### Görünüm (View)

[Yönetici raporu](../alan_servis/src/main/java/com/camasirhane/rapor/RaporSorgulari.java#L26), [`makine_rezervasyon_ozeti`](sql/04_kuyruk_ceza_rapor.sql#L40) görünümünü kullanır. Görünüm her sorguda makine başına `AKTIF` durumundaki rezervasyonları sayar. Aktif rezervasyonu olmayan makineler de 0 ile listelenir.

### Materyalize görünüm (Materialized View)

[`gunluk_makine_rezervasyon_ozeti`](sql/04_kuyruk_ceza_rapor.sql#L50) her makine ve gün için aktif ve iptal edilmiş rezervasyon sayılarını ayrı ayrı saklar. Gün, slotun Türkiye saatiyle başladığı tarihtir. Yalnızca rezervasyon bulunan günler listelenir. Bu yüzden ilk kurulumda günlük rapor boştur.

## Günlük raporu yenileme ve görüntüleme

Günlük rapor son yenilemedeki sonuçları gösterir. Yeni rezervasyonları ve iptalleri görmek için Query Tool'da önce `CALL`, ardından `SELECT` komutunu çalıştırın.

```sql
CALL public.gunluk_makine_rezervasyon_ozeti_yenile();

SELECT slot_tarihi, makine_id, aktif_rezervasyon_sayisi, iptal_rezervasyon_sayisi
FROM public.gunluk_makine_rezervasyon_ozeti
ORDER BY slot_tarihi, makine_id;
```

## Mevcut veritabanına günlük raporu ekleme

Daha önce kurulmuş bir veritabanında günlük rapor eksikse [SQL 04 dosyasının 49–70. satırlarını](sql/04_kuyruk_ceza_rapor.sql#L49) Query Tool'da bir kez çalıştırın. Bu bölüm sırasıyla materyalize görünümü, benzersiz indeksi ve yenileme prosedürünü oluşturur.
