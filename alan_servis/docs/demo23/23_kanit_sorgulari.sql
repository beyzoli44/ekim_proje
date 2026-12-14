\pset pager off
\pset footer off
\echo '== rezervasyon'
select r.id, r.slot_id, r.kullanici_id, r.durum, r.olusturma_zamani from rezervasyon r order by r.id;
\echo '== rezervasyon_gecmisi'
select rezervasyon_id, eski_durum, yeni_durum, islem_zamani from rezervasyon_gecmisi order by id;
\echo '== bekleme_kaydi'
select id, slot_id, kullanici_id, durum, katilma_zamani from bekleme_kaydi order by id;
\echo '== bildirim'
select id, kullanici_id, slot_id, mesaj, okundu, olusturma_zamani from bildirim order by id;
\echo '== ariza'
select id, makine_id, bildiren_kullanici_id, baslik, durum, olusturma_zamani, kapanma_zamani from ariza order by id;
\echo '== bakim'
select id, ariza_id, gorevli_id, aciklama, bakim_zamani from bakim order by id;
\echo '== makine_durum_gecmisi'
select makine_id, onceki_durum, yeni_durum, degistiren_id, degisiklik_zamani from makine_durum_gecmisi order by id;
\echo '== makine'
select id, durum from makine order by id;
\echo '== ceza'
select id, kullanici_id, ceza_turu_id, aciklama, olusturma_zamani from ceza order by id;
\echo '== rapor: makine_rezervasyon_ozeti'
select * from makine_rezervasyon_ozeti order by makine_id;
\echo '== rapor: acik ariza / toplam ceza'
select (select count(*) from ariza where durum='ACIK') acik_ariza, (select count(*) from ceza) toplam_ceza;
