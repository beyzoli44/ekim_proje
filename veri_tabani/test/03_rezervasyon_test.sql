-- Yalnizca ayri, bos bir test veritabaninda calistirin.
-- Once SQL 01, 02, 03 ve ornek_ortak_veri.sql calistirilmalidir.
BEGIN;

INSERT INTO makine_turu
    (id, ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
VALUES (1, 'CAMASIR', 8, 60, 60);

INSERT INTO makine (id, camasirhane_id, makine_turu_id, kod)
VALUES (1, 1, 1, 'TEST-01');

INSERT INTO slot (id, makine_id, baslangic, bitis)
VALUES (1001, 1,
    ((CURRENT_DATE + 1) + TIME '10:00') AT TIME ZONE 'Europe/Istanbul',
    ((CURRENT_DATE + 1) + TIME '11:00') AT TIME ZONE 'Europe/Istanbul');

DO $$
BEGIN
    BEGIN
        INSERT INTO slot (makine_id, baslangic, bitis)
        VALUES (1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP - INTERVAL '1 hour');
        RAISE EXCEPTION 'FAIL: Gecersiz saat araligi kabul edildi';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'PASS: Bitis baslangictan once olamaz';
    END;
END;
$$;

INSERT INTO rezervasyon (id, slot_id, kullanici_id)
VALUES (2001, 1001, 101);

DO $$
DECLARE
    engelleyen_kisit TEXT;
BEGIN
    BEGIN
        INSERT INTO rezervasyon (id, slot_id, kullanici_id)
        VALUES (2002, 1001, 102);
        RAISE EXCEPTION 'FAIL: Ikinci aktif rezervasyon kabul edildi';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS engelleyen_kisit = CONSTRAINT_NAME;
        IF engelleyen_kisit <> 'uq_rezervasyon_aktif_slot' THEN
            RAISE EXCEPTION 'FAIL: Beklenmeyen kisit: %', engelleyen_kisit;
        END IF;
        RAISE NOTICE 'PASS: Ikinci aktif rezervasyon dogru indeksle reddedildi';
    END;

    IF (SELECT COUNT(*) FROM rezervasyon WHERE slot_id = 1001 AND durum = 'AKTIF') <> 1
       OR NOT EXISTS (SELECT 1 FROM rezervasyon WHERE id = 2001 AND kullanici_id = 101 AND durum = 'AKTIF') THEN
        RAISE EXCEPTION 'FAIL: Ilk rezervasyon korunmadi';
    END IF;
    RAISE NOTICE 'PASS: Ilk ogrencinin aktif rezervasyonu korundu';
END;
$$;

UPDATE rezervasyon SET durum = 'IPTAL' WHERE id = 2001;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM rezervasyon_gecmisi
        WHERE rezervasyon_id = 2001 AND eski_durum = 'AKTIF'
          AND yeni_durum = 'IPTAL' AND islem_zamani IS NOT NULL) <> 1 THEN
        RAISE EXCEPTION 'FAIL: Iptal gecmisi eksik veya yinelenmis';
    END IF;
    RAISE NOTICE 'PASS: Iptal triggeri kimlik, eski/yeni durum ve zamani kaydetti';
END;
$$;

-- Durumu degistirmeyen tekrar istegi yeni gecmis uretmemeli.
UPDATE rezervasyon SET durum = 'IPTAL' WHERE id = 2001;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM rezervasyon_gecmisi WHERE rezervasyon_id = 2001) <> 1 THEN
        RAISE EXCEPTION 'FAIL: Ayni durum icin fazladan gecmis olustu';
    END IF;
    RAISE NOTICE 'PASS: Tekrar iptal gecmisi cogaltmadi';
END;
$$;

INSERT INTO rezervasyon (id, slot_id, kullanici_id)
VALUES (2002, 1001, 102);

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM rezervasyon WHERE slot_id = 1001 AND durum = 'AKTIF') <> 1
       OR NOT EXISTS (SELECT 1 FROM rezervasyon WHERE id = 2002 AND kullanici_id = 102 AND durum = 'AKTIF') THEN
        RAISE EXCEPTION 'FAIL: Iptal sonrasi yeniden rezervasyon basarisiz';
    END IF;
    RAISE NOTICE 'PASS: Iptal sonrasi ikinci ogrenci slotu alabildi';
END;
$$;

SELECT id, slot_id, kullanici_id, durum FROM rezervasyon ORDER BY id;
SELECT rezervasyon_id, eski_durum, yeni_durum, islem_zamani
FROM rezervasyon_gecmisi ORDER BY id;

-- Test verilerini kalici hale getirme.
ROLLBACK;
