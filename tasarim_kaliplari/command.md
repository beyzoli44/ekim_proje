# Command — Rezervasyon oluşturma ve iptal

`RezervasyonCommand<Sonuc>` komutların ortak arayüzüdür. `RezervasyonOlusturCommand` ve `RezervasyonIptalCommand`, oturumdaki kullanıcının kimliğini ve ilgili kaydın kimliğini taşıyan somut komutlardır. İşlemi 13. adımda `RezervasyonIslemleri` arayüzünü uygulayacak rezervasyon servisi gerçekleştirir.

## Kaynak kodda kullanım

- Oluşturma isteğinde controller komutu kurup `calistir()` metodunu çağırır. [RezervasyonController.java:42](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonController.java#L42)
- İptal isteğinde controller komutu oluşturur ve Proxy üzerinden çalıştırır. [RezervasyonController.java:56–57](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonController.java#L56-L57)
- Ortak `calistir()` sözleşmesi ve somut komutların `RezervasyonIslemleri` arayüzüne yaptığı çağrılar bu satırlardadır. [RezervasyonCommand.java:4–6](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonCommand.java#L4-L6), [RezervasyonOlusturCommand.java:16–17](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonOlusturCommand.java#L16-L17), [RezervasyonIptalCommand.java:16–17](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonIptalCommand.java#L16-L17)
- `RezervasyonServisi` oluşturma ve iptal işlemlerini yürütür. [RezervasyonServisi.java:61](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonServisi.java#L61), [RezervasyonServisi.java:98](../alan_servis/src/main/java/com/camasirhane/rezervasyon/RezervasyonServisi.java#L98)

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
