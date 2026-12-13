# Proxy — Rezervasyon iptalinde sahiplik kontrolü

`RezervasyonYetkiProxy` ve koruduğu `RezervasyonIptalCommand`, `RezervasyonCommand<Void>` arayüzünü uygular. Proxy, komuttaki rezervasyon kimliğiyle kayıtlı sahibi sorgular. Kimlikler eşleşirse komutu çalıştırır. Farklıysa `403 Forbidden` taşıyan `ResponseStatusException` fırlatır ve iptal servisi çağrısına ulaşılmaz.

```mermaid
classDiagram
    class RezervasyonCommand~Sonuc~ {
        <<interface>>
        +calistir() Sonuc
    }
    class RezervasyonYetkiProxy {
        +calistir() Void
    }
    class RezervasyonIptalCommand {
        ~kullaniciId() long
        ~rezervasyonId() long
        +calistir() Void
    }
    class RezervasyonSahibiSorgusu {
        <<interface>>
        +sahipIdGetir(long rezervasyonId) long
    }

    RezervasyonCommand <|.. RezervasyonYetkiProxy
    RezervasyonCommand <|.. RezervasyonIptalCommand
    RezervasyonYetkiProxy --> RezervasyonIptalCommand
    RezervasyonYetkiProxy --> RezervasyonSahibiSorgusu
```

13. adımda `sahipSorgusu`, sahibin kimliğini rezervasyon kaydından okur. Controller, `kullaniciId` değerini doğrulanmış oturumdan alır ve iptal isteğini Proxy üzerinden yürütür.

```java
var iptalCommand = new RezervasyonIptalCommand(islemler, kullaniciId, rezervasyonId);
new RezervasyonYetkiProxy(iptalCommand, sahipSorgusu).calistir();
```

## Gösterim

1. Kayıtlı sahibi `101` olan bir rezervasyon için `102` kimliğiyle Proxy'yi çağırın. `ResponseStatusException` durumunun `403` olduğunu ve `RezervasyonIslemleri.iptalEt` çağrısına ulaşılmadığını gösterin.
2. Aynı rezervasyon için `101` kimliğiyle çağrıyı tekrarlayın. `iptalEt(101, rezervasyonId)` bir kez çağrılır. 13. adımda aynı iki çağrı API'de sırasıyla `403` ve `204` döner.
