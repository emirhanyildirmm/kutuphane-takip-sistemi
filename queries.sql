-- KUTUPHANE TAKIP SISTEMI - 8 ORNEK SQL SORGUSU

-- 1. JOIN: Kitaplari yazar ve kategori bilgileriyle listele
select b.kitap_adi, y.ad_soyad as yazar, k.ad as kategori
from public.kitaplar b
join public.yazarlar y on y.id = b.yazar_id
join public.kategoriler k on k.id = b.kategori_id
order by b.id;

-- 2. JOIN: Odunc alan uye ve kitap bilgileri
select u.ad_soyad, b.kitap_adi, o.odunc_tarihi, o.son_teslim_tarihi, o.durum
from public.odunc_islemleri o
join public.uyeler u on u.id = o.uye_id
join public.kitaplar b on b.id = o.kitap_id;

-- 3. GROUP BY: Kategorilere gore kitap sayisi
select k.ad, count(b.id) as kitap_sayisi
from public.kategoriler k
left join public.kitaplar b on b.kategori_id = k.id
group by k.id, k.ad;

-- 4. GROUP BY + HAVING: Birden fazla kitabi olan kategoriler
select k.ad, count(b.id) as kitap_sayisi
from public.kategoriler k
join public.kitaplar b on b.kategori_id = k.id
group by k.id, k.ad
having count(b.id) > 1;

-- 5. CASE: Odunc islemlerinin durumunu acikla
select id, son_teslim_tarihi,
case
  when iade_tarihi is not null then 'Iade edildi'
  when son_teslim_tarihi < current_date then 'Gecikti'
  else 'Zamaninda'
end as durum_aciklamasi
from public.odunc_islemleri;

-- 6. Alt sorgu: Ortalama stoktan fazla toplam adedi olan kitaplar
select kitap_adi, toplam_adet
from public.kitaplar
where toplam_adet > (select avg(toplam_adet) from public.kitaplar);

-- 7. CTE: Her uyenin odunc sayisi
with uye_odunc as (
  select uye_id, count(*) as odunc_sayisi
  from public.odunc_islemleri
  group by uye_id
)
select u.ad_soyad, coalesce(x.odunc_sayisi,0) as odunc_sayisi
from public.uyeler u
left join uye_odunc x on x.uye_id = u.id
order by odunc_sayisi desc;

-- 8. VIEW: Odunc raporunu goruntule
select * from public.v_odunc_raporu
order by odunc_tarihi desc;
