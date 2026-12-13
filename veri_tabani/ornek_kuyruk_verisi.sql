-- Kuyruk demosu için üçüncü öğrenci (C). Ortak demo verisinden sonra bir kez çalıştırılır.
-- Parola biçimi: arayuz/api/oturum.md. Demo parolası: arayuz/api/kuyruk_bildirim.md.
begin;

-- Rol ve oda, öğrenci B (102) ile aynıdır.
insert into public.kullanici (id, rol_id, oda_id, ad, soyad, eposta, sifre_hash)
select 104, rol_id, oda_id, 'Öğrenci', 'C', 'ogrenci.c@example.com',
    'ce95632f57abcf5fd10412efdedf812ad1f5255674fcb623df898f1ed9dc9b2b4eb4ad61757ccf56a2108fd68ffb44f6'
from public.kullanici
where id = 102;

-- Otomatik kimlikler 104 ile çakışmasın.
select setval(pg_get_serial_sequence('public.kullanici', 'id'), (select max(id) from public.kullanici));

commit;
