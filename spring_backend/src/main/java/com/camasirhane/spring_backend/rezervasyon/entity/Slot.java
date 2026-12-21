package com.camasirhane.spring_backend.rezervasyon.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.OffsetDateTime;

@Entity
@Table(name = "slot")
public class Slot {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "makine_id", nullable = false)
  private Long makineId;

  @Column(nullable = false)
  private OffsetDateTime baslangic;

  @Column(nullable = false)
  private OffsetDateTime bitis;

  protected Slot() {}

  public Long getId() {
    return id;
  }

  public OffsetDateTime getBaslangic() {
    return baslangic;
  }

  public OffsetDateTime getBitis() {
    return bitis;
  }
}
