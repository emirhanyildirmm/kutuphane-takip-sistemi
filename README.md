# Kutuphane Kitap Takip Sistemi

Bu proje, Veri Tabani 2 dersi kapsaminda hazirlanan basit bir kutuphane kitap ve odunc takip uygulamasidir.

## Kullanilan teknolojiler
- Supabase (PostgreSQL)
- HTML, CSS ve JavaScript
- supabase-js istemci kutuphanesi

## Uygulama ozellikleri
- Kitaplari listeleme
- Yeni kitap ekleme
- Kitap silme
- Yazar ve kategori secme
- Listede bulunmayan yazar/kategori ekleme
- Odunc raporunu View uzerinden goruntuleme

## Veritabani
Bes tablo bulunur: `kategoriler`, `yazarlar`, `uyeler`, `kitaplar`, `odunc_islemleri`.
Tablolarda birincil anahtar ve gerekli yabanci anahtar iliskileri kullanilmistir.
`v_kitap_ozet` ve `v_odunc_raporu` adinda iki View tanimlanmistir.
RLS bes tabloda etkinlestirilmistir.

## Dosyalar
- `index.html`: Uygulama arayuzu
- `database.sql`: Bos bir Supabase projesi icin ilk kurulum ve ornek veriler
- `queries.sql`: Derste istenen SQL konularini gosteren sekiz sorgu
- `jira_gorevleri.md`: Jira panosuna girilebilecek ornek gorev listesi

## Kurulum notu
`database.sql` yalnizca yeni/bos bir veritabani icin ilk kurulum dosyasidir. Halihazirda kurulmus proje veritabaninda tekrar calistirilmasi onerilmez.

`index.html` icindeki `SUPABASE_URL` ve `SUPABASE_KEY` degerleri kendi Supabase projenize gore ayarlanmalidir. Publishable key tarayici uygulamalarinda kullanilabilir; secret key kesinlikle HTML dosyasina veya GitHub'a eklenmemelidir.

Bu paket ders demosu icindir. Anon rolu icin tanimlanan ekleme/silme izinleri gercek kullanima acik bir sistem icin uygun degildir; gercek ortamda kullanici girisi ve kisitli RLS politikalari uygulanmalidir.
