# Tasarım Kalıpları

Bu klasör, projede kullanılan tasarım desenlerinin **diyagramları** (UML, sınıf diyagramı vb.) ve **açıklamaları** içindir.

Desenlerin **kodu** bu klasörde değil, `alan_servis` içindeki ilgili paketlerde bulunur. Örneğin State deseninin kodu `alan_servis/src/main/java/com/camasirhane/makine` paketindedir.

## Desen → Paket Eşlemesi

| Desen          | Paket (`com.camasirhane.` altında)   | Kullanım yeri                                   |
|----------------|--------------------------------------|-------------------------------------------------|
| Singleton      | `common`                             | Ortak yapılandırma / tek örnek gereken sınıflar |
| Factory Method | `makine`                             | Makine türüne göre nesne üretimi                |
| State          | `makine`                             | Makine durumları (boş, çalışıyor, arızalı vb.)  |
| Strategy       | `kuyruk`                             | Bekleme kuyruğunda sıradakini seçme kuralları   |
| Observer       | `bildirim`                           | Olaylarda kullanıcılara bildirim gönderme       |
| Command        | `rezervasyon`                        | Rezervasyon oluşturma / iptal işlemleri         |
| Proxy          | `rezervasyon`                        | Rezervasyon işlemlerine erişim kontrolü         |
| Repository     | Her özelliğin kendi paketi           | Veritabanı erişimi (ör. `kullanici`, `makine`)  |
| Facade         | `rapor`                              | Yönetici raporlarını tek arayüzden sunma        |
