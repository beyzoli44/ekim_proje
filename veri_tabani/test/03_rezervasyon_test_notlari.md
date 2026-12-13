# 03. adım — Yerel rezervasyon SQL doğrulaması

13 Aralık 2026 tarihinde PostgreSQL 17.10 üzerinde ayrı bir yerel test sunucusunda ve boş `camasirhane_rezervasyon_test` veritabanında çalıştırıldı. Mevcut uygulama veritabanları kullanılmadı. Test sunucusu işlem sonunda durduruldu.

## Çalıştırma sırası

Her dosyayı sırayla çalıştırın; hata olursa devam etmeyin:

1. `veri_tabani/sql/01_ortak_tablolar.sql`
2. `veri_tabani/sql/02_makine_tablolari.sql`
3. `veri_tabani/sql/03_rezervasyon_tablolari.sql`
4. `veri_tabani/ornek_ortak_veri.sql`
5. `veri_tabani/test/03_rezervasyon_test.sql`

Son dosya test verilerini transaction içinde oluşturur ve sonunda `ROLLBACK` yapar. Yalnızca ayrı bir test veritabanında kullanın. pgAdmin Query Tool üzerinden dosyalar bu sırayla açılıp çalıştırılabilir. Komut satırındaki doğrulamada `psql -X -v ON_ERROR_STOP=1` kullanıldı.

## Gözlenen sonuçlar

- SQL 01–03 hatasız kuruldu; üç rezervasyon tablosu, kısmi benzersiz indeks, fonksiyon ve trigger oluştu.
- Bitişi başlangıcından önce olan slot reddedildi.
- Öğrenci A (101), slot 1001 için aktif rezervasyon oluşturdu.
- Öğrenci B'nin (102) aynı slota aktif rezervasyon isteği `uq_rezervasyon_aktif_slot` indeksi nedeniyle reddedildi; A'nın kaydı korundu.
- A'nın rezervasyonu iptal edilince geçmişe rezervasyon kimliği, `AKTIF → IPTAL` değişimi ve işlem zamanı içeren tek satır eklendi.
- Aynı iptal durumu tekrar yazıldığında ek geçmiş oluşmadı.
- B iptalden sonra aynı slotu alabildi; slotta yalnızca bir aktif rezervasyon kaldı.

Ham çıktı: `03_rezervasyon_test_sonucu.txt`.

Bu kontroller TODO 03'ün SQL kabul senaryolarıdır; HTTP API veya iki ayrı bağlantıyla eşzamanlı istek testi yapılmadı. PR'ın incelenmesi ve birleştirilmesi ayrı bir ekip adımıdır.
