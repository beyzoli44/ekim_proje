# Tasarım Kalıpları

Bu klasör, projede kullanılan tasarım desenlerinin **diyagramları** (UML, sınıf diyagramı vb.) ve **açıklamaları** içindir.

Desenlerin **kodu** bu klasörde değil, `alan_servis` içindeki ilgili paketlerde bulunur. Örneğin State deseninin kodu `alan_servis/src/main/java/com/camasirhane/makine` paketindedir.

## Desen → Paket Eşlemesi

| Desen          | Paket (`com.camasirhane.` altında)   | Kullanım yeri                                   |
|----------------|--------------------------------------|-------------------------------------------------|
| [Singleton](singleton.md)           | `common`                   | Ortak yapılandırma / tek örnek gereken sınıflar |
| [Factory Method](factory_method.md) | `makine`                   | Makine türüne göre nesne üretimi                |
| [State](state.md)                   | `makine`                   | Makine durumları (boş, çalışıyor, arızalı vb.)   |
| [Strategy](strategy.md)             | `kuyruk`                   | Bekleme kuyruğunda sıradakini seçme kuralları    |
| [Observer](observer.md)             | `bildirim`                 | Olaylarda kullanıcılara bildirim gönderme       |
| [Command](command.md)               | `rezervasyon`              | Rezervasyon oluşturma / iptal işlemleri         |
| [Proxy](proxy.md)                   | `rezervasyon`              | Rezervasyon işlemlerine erişim kontrolü         |
| [Repository](repository.md)         | Her özelliğin kendi paketi | Veritabanı erişimi (ör. `kullanici`, `makine`)   |
| [Facade](facade.md)                 | `rapor`                    | Yönetici raporlarını tek arayüzden sunma        |
