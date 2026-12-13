# Command — Rezervasyon oluşturma ve iptal

`RezervasyonCommand<Sonuc>` komutların ortak arayüzüdür. `RezervasyonOlusturCommand` ve `RezervasyonIptalCommand`, oturumdaki kullanıcının kimliğini ve ilgili kaydın kimliğini taşıyan somut komutlardır. İşlemi 13. adımda `RezervasyonIslemleri` arayüzünü uygulayacak rezervasyon servisi gerçekleştirir.

```mermaid
classDiagram
    class RezervasyonCommand~Sonuc~ {
        <<interface>>
        +calistir() Sonuc
    }
    class RezervasyonOlusturCommand {
        -long kullaniciId
        -long slotId
        +calistir() RezervasyonCevabi
    }
    class RezervasyonIptalCommand {
        -long kullaniciId
        -long rezervasyonId
        +calistir() Void
    }
    class RezervasyonIslemleri {
        <<interface>>
        +olustur(long kullaniciId, long slotId) RezervasyonCevabi
        +iptalEt(long kullaniciId, long rezervasyonId) void
    }

    RezervasyonCommand <|.. RezervasyonOlusturCommand
    RezervasyonCommand <|.. RezervasyonIptalCommand
    RezervasyonOlusturCommand --> RezervasyonIslemleri
    RezervasyonIptalCommand --> RezervasyonIslemleri
```

## Gösterim

1. 13. adımda `POST /api/rezervasyonlar` için controller, oturumdaki kullanıcı kimliği ve istekten aldığı `slotId` ile `new RezervasyonOlusturCommand(islemler, kullaniciId, slotId).calistir()` çağrısını yapar. Öğrenci A, `1001` slotunu aldığında `201` ile `RezervasyonCevabi` döner.
2. A dönen `id` ile `DELETE /api/rezervasyonlar/{id}` çağrısını yapar. Controller, `RezervasyonIptalCommand` örneğini [Proxy üzerinden](proxy.md) çalıştırır. Servis iptali tamamladığında controller `204` döner.
