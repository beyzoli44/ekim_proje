package com.camasirhane.makine;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "makine")
public class Makine {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "camasirhane_id", nullable = false)
    private Long camasirhaneId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "makine_turu_id", nullable = false)
    private MakineTuru tur;

    @Column(nullable = false, length = 20)
    private String kod;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 15)
    private MakineDurumu durum;

    protected Makine() {
    }
}
