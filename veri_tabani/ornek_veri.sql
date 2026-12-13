-- Boş veritabanında şema kurulduktan sonra bir kez çalıştırılır.
-- Bu dosya ortak demo kayıtlarını da içerir.
begin;

insert into public.yurt (id, ad, adres, kapasite)
values (1, 'Örnek Öğrenci Yurdu', 'Örnek Kampüs', 120);

insert into public.blok (id, yurt_id, ad, kat_sayisi)
values (1, 1, 'A Blok', 3);

insert into public.oda (id, blok_id, oda_no, kat, kapasite)
values (1, 1, '101', 1, 2);

insert into public.camasirhane (id, blok_id, ad, kat, acilis_saati, kapanis_saati)
values (1, 1, 'A Blok Çamaşırhanesi', 0, '08:00', '22:00');

insert into public.rol (id, ad)
values (1, 'OGRENCI'), (2, 'GOREVLI'), (3, 'YONETICI');

-- ornek_ortak_veri.sql ile aynı hesaplar. Parolalar arayuz/api/oturum.md dosyasındadır.
insert into public.kullanici (id, rol_id, oda_id, ad, soyad, eposta, sifre_hash)
values
    (101, 1, 1, 'Öğrenci', 'A', 'ogrenci.a@example.com',
     '4dafb123f4d95a2008525ea2bf8686c63f7a652de40d3aa0a5c806c3c49de7070da3d69d64d9e6807c1f1a8ea28ef67a'),
    (102, 1, 1, 'Öğrenci', 'B', 'ogrenci.b@example.com',
     'b576d699c6150d95ae72d32430050584a0a5701c04c518fbba74436252de16b659aae8d0f4341cbcca0370b0d01917fa'),
    (103, 3, null, 'Demo', 'Yönetici', 'yonetici@example.com',
     '47b939ed78acfd688fb7aa701751c2e012d20d751b5ee3b8ffaa0f3c7e0ffa20e20d2dbd0839b221eb600f8ec7acc9d7');

insert into public.makine_turu (id, ad, kapasite_kg, varsayilan_sure_dk, slot_suresi_dk)
values (1, 'CAMASIR', 8, 45, 60), (2, 'KURUTMA', 8, 40, 60);

insert into public.makine (id, camasirhane_id, makine_turu_id, kod)
values (1, 1, 1, 'CM-01'), (2, 1, 2, 'KM-01');

with demo_gunu as (
    select (current_timestamp at time zone 'Europe/Istanbul')::date + 1 as tarih
)
insert into public.slot (id, makine_id, baslangic, bitis)
select 1001, 1,
       (tarih + time '10:00') at time zone 'Europe/Istanbul',
       (tarih + time '11:00') at time zone 'Europe/Istanbul'
from demo_gunu;

insert into public.ceza_turu (ad)
values ('Manuel Ceza');

insert into public.bildirim_turu (kod, ad)
values ('SIRA_GELDI', 'Sıra Geldi');

-- Bir sonraki üretilen kimlik, sabit demo kimliklerinden sonra gelir.
alter table public.yurt alter column id restart with 2;
alter table public.blok alter column id restart with 2;
alter table public.oda alter column id restart with 2;
alter table public.camasirhane alter column id restart with 2;
alter table public.kullanici alter column id restart with 104;
alter table public.makine_turu alter column id restart with 3;
alter table public.makine alter column id restart with 3;
alter table public.slot alter column id restart with 1002;

commit;
