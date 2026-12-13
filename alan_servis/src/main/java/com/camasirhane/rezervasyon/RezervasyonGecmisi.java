package com.camasirhane.rezervasyon;

import java.time.OffsetDateTime;
import jakarta.persistence.*;

/** Kayıtlar PostgreSQL iptal trigger'ı tarafından oluşturulur. */
@Entity
@Table(name = "rezervasyon_gecmisi")
public class RezervasyonGecmisi {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(name = "rezervasyon_id", nullable = false)
    private long rezervasyonId;
    @Column(name = "eski_durum", nullable = false, length = 20)
    private String eskiDurum;
    @Column(name = "yeni_durum", nullable = false, length = 20)
    private String yeniDurum;
    @Column(name = "islem_zamani", nullable = false)
    private OffsetDateTime islemZamani;

    protected RezervasyonGecmisi() { }
    public Long getId() { return id; }
    public long getRezervasyonId() { return rezervasyonId; }
    public String getEskiDurum() { return eskiDurum; }
    public String getYeniDurum() { return yeniDurum; }
    public OffsetDateTime getIslemZamani() { return islemZamani; }
}
