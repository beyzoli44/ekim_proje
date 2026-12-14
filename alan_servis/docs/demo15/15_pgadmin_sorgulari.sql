-- pgAdmin Query Tool: kendi demo veritabaninizda tek tek calistirin.
-- Bu sorgular veriyi degistirmez.

-- A slotu aldiktan sonra tek satir, iptalden sonra bos sonuc beklenir.
SELECT id, slot_id, kullanici_id, durum
FROM public.rezervasyon
WHERE slot_id = 1001 AND durum = 'AKTIF';

-- Iptal edilmis rezervasyonlarin gecmisini ve islem zamanini gosterir.
-- Birden fazla deneme varsa her rezervasyon icin ayri satirlar gorunebilir.
SELECT r.id AS rezervasyon_id, r.slot_id, r.kullanici_id, r.durum,
       g.eski_durum, g.yeni_durum, g.islem_zamani
FROM public.rezervasyon r
JOIN public.rezervasyon_gecmisi g ON g.rezervasyon_id = r.id
WHERE r.slot_id = 1001
ORDER BY g.islem_zamani DESC, g.id DESC;

-- Rezervasyon sonrasi 1, iptal sonrasi 0 beklenir.
SELECT COUNT(*) AS aktif_rezervasyon_sayisi
FROM public.rezervasyon
WHERE slot_id = 1001 AND durum = 'AKTIF';
