# Repository — Makine listeleme veri erişimi

`MakineRepository`, Spring Data JPA'nın `JpaRepository<Makine, Long>` arayüzünü genişleterek veritabanı erişimini iş ve API katmanından ayırır. `MakineController`, doğrudan SQL veya `EntityManager` kullanmadan `camasirhaneyeGoreListele(camasirhaneId)` çağrısıyla seçilen çamaşırhanedeki makineleri `MakineCevabi` projeksiyonu olarak okur.

## Sınıf diyagramı

```mermaid
classDiagram
    class MakineController {
        -MakineRepository makineler
        +listele(Long camasirhaneId) List~MakineCevabi~
    }
    class MakineRepository {
        <<interface>>
        +camasirhaneyeGoreListele(Long camasirhaneId) List~MakineCevabi~
    }
    class JpaRepository~Makine, Long~ {
        <<interface>>
    }
    class Makine {
        -Long id
        -Long camasirhaneId
        -MakineTuru tur
        -String kod
        -MakineDurumu durum
    }
    class MakineTuru {
        -Long id
        -String ad
    }
    class MakineCevabi {
        +id() Long
        +ad() String
        +tur() String
        +durum() MakineDurumu
    }

    MakineController --> MakineRepository
    JpaRepository <|-- MakineRepository
    MakineRepository ..> Makine : sorgular
    Makine --> MakineTuru
    MakineRepository ..> MakineCevabi : döndürür
```

## Çağrı akışı (API → Repository → PostgreSQL)

```mermaid
sequenceDiagram
    participant Istemci as İstemci (Flutter / curl)
    participant Controller as MakineController
    participant Repo as MakineRepository
    participant DB as PostgreSQL (makine, makine_turu)

    Istemci->>Controller: GET /api/makineler?camasirhaneId=1
    Controller->>Repo: camasirhaneyeGoreListele(1)
    Repo->>DB: SELECT m.id, m.kod, t.ad, m.durum FROM makine m JOIN makine_turu t ON t.id = m.makine_turu_id WHERE m.camasirhane_id = 1 ORDER BY m.id
    DB-->>Repo: 2 satır (CAMASIR, KURUTMA)
    Repo-->>Controller: List<MakineCevabi>
    Controller-->>Istemci: 200 OK (JSON dizi)
```

## Gösterim

1. Spring Boot uygulamasını demo verisi yüklü PostgreSQL veritabanıyla çalıştırın.
2. `GET http://localhost:8080/api/makineler?camasirhaneId=1` isteğini gönderin. Çamaşırhane `1` içindeki çamaşır ve kurutma makinelerinin (`id`, `ad`, `tur`, `durum`) döndüğünü gösterin.
3. Makinesi olmayan bir çamaşırhane için `GET http://localhost:8080/api/makineler?camasirhaneId=999` isteğini gönderin ve boş dizi (`[]`) döndüğünü gösterin.
