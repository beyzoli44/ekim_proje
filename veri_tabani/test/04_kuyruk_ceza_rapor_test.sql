-- Yalnızca ayrı, boş bir test veritabanında çalıştırın.
-- Önce SQL 01, 02, 03, 04 ve ornek_ortak_veri.sql çalıştırılmalıdır.
BEGIN;

INSERT INTO makine_turu (id, ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
VALUES (1, 'CAMASIR', 8, 60, 60), (2, 'KURUTMA', 8, 60, 60);

INSERT INTO makine (id, camasirhane_id, makine_turu_id, kod)
VALUES (1, 1, 1, 'TEST-01'), (2, 1, 2, 'TEST-02');

-- Makine 1'in iki, makine 2'nin bir slotu var.
INSERT INTO slot (id, makine_id, baslangic, bitis)
VALUES
    (1001, 1, now() + INTERVAL '24 hours', now() + INTERVAL '25 hours'),
    (1002, 1, now() + INTERVAL '25 hours', now() + INTERVAL '26 hours'),
    (1003, 2, now() + INTERVAL '24 hours', now() + INTERVAL '25 hours');

-- Makine 1: bir iptal, bir aktif. Makine 2: yalnız iptal.
INSERT INTO rezervasyon (slot_id, kullanici_id, durum)
VALUES (1001, 102, 'IPTAL'), (1001, 101, 'AKTIF'), (1003, 102, 'IPTAL');

DO $$
BEGIN
    IF (SELECT array_agg(aktif_rezervasyon_sayisi ORDER BY makine_id) FROM makine_rezervasyon_ozeti)
       IS DISTINCT FROM ARRAY[1, 0]::bigint[] THEN
        RAISE EXCEPTION 'FAIL: View 1 ve 0 dönmedi';
    END IF;
    RAISE NOTICE 'PASS: View makine 1 için 1, makine 2 için 0 döndü';
END;
$$;

INSERT INTO bekleme_kaydi (slot_id, kullanici_id) VALUES (1001, 102);

DO $$
DECLARE
    engelleyen_kisit TEXT;
BEGIN
    BEGIN
        INSERT INTO bekleme_kaydi (slot_id, kullanici_id) VALUES (1001, 102);
        RAISE EXCEPTION 'FAIL: Yinelenen bekleme kaydı kabul edildi';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS engelleyen_kisit = CONSTRAINT_NAME;
        IF engelleyen_kisit <> 'uq_bekleme_kaydi_bekleyen' THEN
            RAISE EXCEPTION 'FAIL: Beklenmeyen kısıt: %', engelleyen_kisit;
        END IF;
        RAISE NOTICE 'PASS: Yinelenen bekleme kaydı reddedildi';
    END;
END;
$$;

-- Başka slot, başka öğrenci ve ayrıldıktan sonra yeniden katılma serbesttir.
INSERT INTO bekleme_kaydi (slot_id, kullanici_id) VALUES (1002, 102), (1001, 101);
UPDATE bekleme_kaydi SET durum = 'IPTAL' WHERE slot_id = 1001 AND kullanici_id = 102;
INSERT INTO bekleme_kaydi (slot_id, kullanici_id) VALUES (1001, 102);

DO $$
BEGIN
    IF (SELECT count(*) FROM bekleme_kaydi WHERE durum = 'BEKLIYOR') <> 3 THEN
        RAISE EXCEPTION 'FAIL: Geçerli bekleme kayıtları eksik';
    END IF;
    RAISE NOTICE 'PASS: Ayrılan öğrenci yeniden katıldı, diğer kayıtlar kabul edildi';

    BEGIN
        UPDATE bekleme_kaydi SET durum = 'YANLIS';
        RAISE EXCEPTION 'FAIL: Geçersiz durum kabul edildi';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'PASS: Geçersiz bekleme durumu reddedildi';
    END;
END;
$$;

INSERT INTO ceza_turu (id, ad) VALUES (1, 'Rezervasyona gelmeme');
INSERT INTO ceza (kullanici_id, ceza_turu_id, aciklama) VALUES (101, 1, 'Gelmedi');

DO $$
BEGIN
    RAISE NOTICE 'PASS: Ceza eklendi';

    BEGIN
        INSERT INTO ceza (kullanici_id, ceza_turu_id, aciklama) VALUES (-1, 1, 'Gelmedi');
        RAISE EXCEPTION 'FAIL: Olmayan öğrenciye ceza eklendi';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'PASS: Olmayan öğrenciye ceza reddedildi';
    END;

    BEGIN
        INSERT INTO ceza (kullanici_id, ceza_turu_id, aciklama) VALUES (101, -1, 'Gelmedi');
        RAISE EXCEPTION 'FAIL: Olmayan türle ceza eklendi';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'PASS: Olmayan ceza türü reddedildi';
    END;
END;
$$;

-- Test verilerini kalıcı hale getirme.
ROLLBACK;
