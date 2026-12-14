-- KUTUPHANE KITAP ODUNC TAKIP SISTEMI
-- Bu dosya bos/yeni bir Supabase projesinde ilk kurulum icindir.
-- Mevcut ve calisan projenizde tekrar calistirmayin; CREATE TABLE komutlari
-- mevcut tablolarla cakisma olusturabilir.

create table public.kategoriler (
  id bigint generated always as identity primary key,
  ad text not null unique
);

create table public.yazarlar (
  id bigint generated always as identity primary key,
  ad_soyad text not null,
  ulke text
);

create table public.uyeler (
  id bigint generated always as identity primary key,
  ad_soyad text not null,
  email text not null unique,
  kayit_tarihi date default current_date,
  durum text default 'aktif' check (durum in ('aktif','pasif'))
);

create table public.kitaplar (
  id bigint generated always as identity primary key,
  kitap_adi text not null,
  isbn text unique,
  yazar_id bigint not null references public.yazarlar(id),
  kategori_id bigint not null references public.kategoriler(id),
  yayin_yili int check (yayin_yili between 1450 and 2100),
  toplam_adet int not null check (toplam_adet > 0),
  mevcut_adet int not null check (mevcut_adet >= 0 and mevcut_adet <= toplam_adet)
);

create table public.odunc_islemleri (
  id bigint generated always as identity primary key,
  kitap_id bigint not null references public.kitaplar(id),
  uye_id bigint not null references public.uyeler(id),
  odunc_tarihi date default current_date,
  son_teslim_tarihi date not null,
  iade_tarihi date,
  durum text default 'oduncte' check (durum in ('oduncte','iade_edildi','gecikti')),
  check (son_teslim_tarihi >= odunc_tarihi)
);

-- Ornek kategoriler
insert into public.kategoriler(ad) values
('Roman'),('Bilim'),('Tarih'),('Yazilim'),('Kisisel Gelisim'),
('Felsefe'),('Tiyatro');

-- Ornek yazarlar
insert into public.yazarlar(ad_soyad, ulke) values
('Sabahattin Ali','Turkiye'),
('George Orwell','Birlesik Krallik'),
('Stefan Zweig','Avusturya'),
('Yuval Noah Harari','Israil'),
('Richard Feynman','ABD'),
('Robert C. Martin','ABD'),
('Marcus Aurelius','Roma'),
('Alexandre Dumas','Fransa'),
('Fyodor Dostoyevski','Rusya'),
('William Shakespeare','Ingiltere');

-- Ornek uyeler
insert into public.uyeler(ad_soyad,email) values
('Deniz Yilmaz','deniz@example.com'),
('Ece Demir','ece@example.com'),
('Mert Kaya','mert@example.com'),
('Zeynep Aydin','zeynep@example.com'),
('Can Arslan','can@example.com'),
('Elif Sahin','elif@example.com');

-- Ornek kitaplar: kullanicinin sectigi bes kitap listenin basinda olacak sekilde eklenmistir.
insert into public.kitaplar
(kitap_adi,isbn,yazar_id,kategori_id,yayin_yili,toplam_adet,mevcut_adet)
select v.kitap_adi, null, y.id, k.id, v.yayin_yili, v.adet, v.adet
from (values
 ('Kendime Dusunceler','Marcus Aurelius','Felsefe',180,4),
 ('Monte Kristo Kontu','Alexandre Dumas','Roman',1844,3),
 ('Kumarbaz','Fyodor Dostoyevski','Roman',1866,5),
 ('Hamlet','William Shakespeare','Tiyatro',1603,4),
 ('Bilinmeyen Bir Kadinin Mektubu','Stefan Zweig','Roman',1922,3),
 ('Sapiens','Yuval Noah Harari','Tarih',2011,3),
 ('Homo Deus','Yuval Noah Harari','Tarih',2015,2),
 ('Feynman Fizik Dersleri','Richard Feynman','Bilim',1964,2),
 ('Clean Code','Robert C. Martin','Yazilim',2008,3),
 ('Kurk Mantolu Madonna','Sabahattin Ali','Roman',1943,4)
) as v(kitap_adi,yazar,kategori,yayin_yili,adet)
join public.yazarlar y on y.ad_soyad = v.yazar
join public.kategoriler k on k.ad = v.kategori;

-- Ornek odunc islemleri
insert into public.odunc_islemleri
(kitap_id,uye_id,odunc_tarihi,son_teslim_tarihi,iade_tarihi,durum)
select b.id,u.id,current_date - v.gun,
       current_date - v.gun + 14,
       case when v.durum = 'iade_edildi' then current_date - v.gun + 10 else null end,
       v.durum
from (values
 (1,1,10,'oduncte'),
 (2,2,20,'gecikti'),
 (3,3,5,'oduncte'),
 (4,4,15,'gecikti'),
 (5,5,2,'oduncte')
) as v(kitap_no,uye_no,gun,durum)
join public.kitaplar b on b.id = v.kitap_no
join public.uyeler u on u.id = v.uye_no;

-- Rapor View'lari
create view public.v_kitap_ozet with (security_invoker = true) as
select b.id,b.kitap_adi,y.ad_soyad as yazar,k.ad as kategori,
       b.toplam_adet,b.mevcut_adet
from public.kitaplar b
join public.yazarlar y on y.id=b.yazar_id
join public.kategoriler k on k.id=b.kategori_id;

create view public.v_odunc_raporu with (security_invoker = true) as
select o.id,b.kitap_adi,u.ad_soyad as uye,o.odunc_tarihi,
       o.son_teslim_tarihi,o.durum
from public.odunc_islemleri o
join public.kitaplar b on b.id=o.kitap_id
join public.uyeler u on u.id=o.uye_id;

-- RLS: her tabloda etkin ve temel okuma/yazma politikalari.
alter table public.kategoriler enable row level security;
alter table public.yazarlar enable row level security;
alter table public.uyeler enable row level security;
alter table public.kitaplar enable row level security;
alter table public.odunc_islemleri enable row level security;

create policy "Kategoriler okunabilir" on public.kategoriler
for select to anon, authenticated using (true);
create policy "Yazarlar okunabilir" on public.yazarlar
for select to anon, authenticated using (true);
create policy "Uyeler okunabilir" on public.uyeler
for select to anon, authenticated using (true);
create policy "Kitaplar okunabilir" on public.kitaplar
for select to anon, authenticated using (true);
create policy "Odunc islemleri okunabilir" on public.odunc_islemleri
for select to anon, authenticated using (true);

-- Ders demosunda HTML uygulamasinin kitap/yazar/kategori islemleri icin
-- anon izinleri kullanilir. Gercek sistemde bu islemler kimlik dogrulamaya
-- ve daha kisitli politikalara baglanmalidir.
create policy "Demo kitap ekle" on public.kitaplar
for insert to anon with check (true);
create policy "Demo kitap sil" on public.kitaplar
for delete to anon using (true);
create policy "Demo yazar ekle" on public.yazarlar
for insert to anon with check (true);
create policy "Demo kategori ekle" on public.kategoriler
for insert to anon with check (true);

grant usage on schema public to anon, authenticated;
grant select on public.kategoriler, public.yazarlar, public.uyeler,
  public.kitaplar, public.odunc_islemleri,
  public.v_kitap_ozet, public.v_odunc_raporu to anon, authenticated;
grant insert, delete on public.kitaplar to anon;
grant insert on public.yazarlar, public.kategoriler to anon;
grant usage, select on all sequences in schema public to anon, authenticated;
