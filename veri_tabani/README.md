# Veri Tabanı

Birleşik şema ve demo verisi 11. adımda bu klasöre eklenecek. [ER diyagramı](er_diyagrami.md) SQL parçalarındaki tablo ilişkilerini gösterir.

> Not: Backend (Spring Boot) tablo oluşturmaz (`ddl-auto: none`). Tabloların oluşması için bu klasördeki `.sql` dosyasının pgAdmin'de çalıştırılması gerekir.

## pgAdmin'de `camasirhane` veritabanını oluşturma

1. pgAdmin'i açın ve sol taraftaki **Servers** altında PostgreSQL sunucunuza tıklayın (şifre isterse PostgreSQL kurarken belirlediğiniz şifreyi girin).
2. Sunucunun altındaki **Databases** üzerine sağ tıklayın.
3. **Create → Database...** seçeneğine tıklayın.
4. Açılan pencerede **Database** alanına `camasirhane` yazın (Owner `postgres` kalabilir).
5. **Save** butonuna tıklayın. Sol tarafta `camasirhane` veritabanı görünür.

## Query Tool ile `.sql` dosyasını çalıştırma

1. Sol taraftaki ağaçta `camasirhane` veritabanına tıklayarak seçin.
2. Üst menüden **Tools → Query Tool** seçeneğine tıklayın (veya veritabanına sağ tıklayıp **Query Tool** seçin).
3. Açılan Query Tool penceresinde **Open File** (klasör simgesi) butonuna tıklayın.
4. Boş veritabanında önce `schema.sql` dosyasını seçin. Şema ve veritabanı nesneleri bu dosyada oluşturulur.
5. **Execute** (▶ simgesi) butonuna basın veya **F5** tuşuna basın.
6. Alttaki **Messages** sekmesinde hata olmadığını kontrol edin.
7. Aynı veritabanında `ornek_veri.sql` dosyasını açıp çalıştırın. Demo kayıtları bu dosyada eklenir. **Messages** sekmesinde hata olmadığını kontrol edin.
8. Sol tarafta `camasirhane → Schemas → public → Tables` üzerine sağ tıklayıp **Refresh** deyin. Tabloları açarak demo kayıtlarını kontrol edin.
