# Veri Tabanı

Veritabanı ekibinin `schema.sql` dosyası (20 tablo, trigger, view, stored procedure) bu klasöre eklenecek. Şema pgAdmin üzerinden elle çalıştırılır.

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
4. Bu klasördeki `schema.sql` dosyasını seçin. Dosyanın içeriği editöre yüklenir.
5. **Execute** (▶ simgesi) butonuna basın veya **F5** tuşuna basın.
6. Alttaki **Messages** sekmesinde hata olmadığını kontrol edin.
7. Sol tarafta `camasirhane → Schemas → public → Tables` üzerine sağ tıklayıp **Refresh** deyin; tablolar görünmelidir.
