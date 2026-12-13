package com.camasirhane.rezervasyon;

import java.time.OffsetDateTime;
import com.camasirhane.common.SlotYapilandirmasi;
import jakarta.persistence.*;

@Entity
@Table(name = "slot")
public class Slot {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(name = "makine_id", nullable = false)
    private long makineId;
    @Column(nullable = false)
    private OffsetDateTime baslangic;
    @Column(nullable = false)
    private OffsetDateTime bitis;

    protected Slot() { }

    public Slot(long makineId, OffsetDateTime baslangic) {
        this.makineId = makineId;
        this.baslangic = baslangic;
        this.bitis = baslangic.plus(SlotYapilandirmasi.ornek().varsayilanSlotSuresi());
    }

    public Long getId() { return id; }
    public long getMakineId() { return makineId; }
    public OffsetDateTime getBaslangic() { return baslangic; }
    public OffsetDateTime getBitis() { return bitis; }
}
