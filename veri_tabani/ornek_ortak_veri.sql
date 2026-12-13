-- Boş şemada sql/01_ortak_tablolar.sql dosyasından sonra çalıştırılır.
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
values
    (1, 'OGRENCI'),
    (2, 'GOREVLI'),
    (3, 'YONETICI');

-- Demo parola özetleri 10. adımda teslim edilene kadar sifre_hash boş kalır.
insert into public.kullanici (id, rol_id, oda_id, ad, soyad, eposta)
values
    (101, 1, 1, 'Öğrenci', 'A', 'ogrenci.a@example.com'),
    (102, 1, 1, 'Öğrenci', 'B', 'ogrenci.b@example.com'),
    (103, 3, null, 'Demo', 'Yönetici', 'yonetici@example.com');

-- Sabit demo kimliklerinden sonra otomatik kimlikler çakışmasın.
alter table public.yurt alter column id restart with 2;
alter table public.blok alter column id restart with 2;
alter table public.oda alter column id restart with 2;
alter table public.camasirhane alter column id restart with 2;
alter table public.kullanici alter column id restart with 104;

commit;
