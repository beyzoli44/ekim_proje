# Veri Tabanı

[ER diyagramı](er_diyagrami.md) SQL parçalarındaki tablo ilişkilerini gösterir. [Demo verisi](ornek_veri.sql), çamaşırhane 1, iki makine, iki öğrenci, yönetici, slot 1001 ve bir ceza türü kurar. Slot, dosyanın çalıştırıldığı günü izleyen gün Türkiye saatiyle 10.00–11.00 arasındadır. Giriş bilgileri [oturum belgesinde](../arayuz/api/oturum.md) bulunur.

Birleşik şema hazırlanana kadar boş veritabanına önce [SQL 01–04 şema taslağını](schema_taslak.sql), ardından `ornek_veri.sql` dosyasını yükleyebilirsiniz. Taslak, `sql/` içindeki 01–04 dosyalarındaki 16 tabloyu tek transaction içinde kurar. Arıza, bakım ve bildirim nesneleri için SQL 05 teslimi gerekir.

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
