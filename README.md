# Otel Rezervasyon ve Konaklama Yönetim Sistemi

Bu proje, bir otelin oda yönetimi, sezonluk fiyatlandırma, rezervasyon, konaklama (check-in / check-out), ek hizmet, ödeme ve temizlik süreçlerini yöneten ilişkisel 
veritabanı ve .NET tabanlı backend projesidir.

## Grup Üyeleri (Grup 8)

| Oğuzhan Çevik | 455135 |
| Alper Alak | 455117 |

## Teknoloji Seçimi

* **Backend:** .NET Web API (C#)
* **Veritabanı:** Microsoft SQL Server (MSSQL)

## Veritabanı Yapısı ve Tamamlanan Özellikler

* **Tablolar:** `Kullanici`, `Misafir`, `Personel`, `OdaTipi`, `Oda`, `SezonFiyati`, `Rezervasyon`, `Konaklama`, `EkHizmet`, `KonaklamaHizmeti`, `Odeme`, `TemizlikKaydi`, `IslemLog`
* **Örnek Veri Betiği:** 4 oda tipi, 24 oda, 3 yıllık çakışmasız sezon fiyatları, 8 ek hizmet, personel/misafir hesapları, 500+ rezervasyon (tamamlanan, aktif, bekleyen, iptal), konaklamalar,
   ek hizmet kullanımları, ödemeler ve temizlik kayıtları
* **Fiyatlama ve Tarihsel Bütünlük:** `dbo.fn_GeceFiyatlari` fonksiyonu ile sezonluk gecelik fiyat hesaplama ve `KonaklamaHizmeti.UygulananBirimFiyat` ile geçmiş fiyatların zamdan etkilenmemesi
* **View:** `vw_OdaDurumVeTemizlik`
* **Trigger'lar:**
  * `trg_Rezervasyon_CakismaEngelle`: Aynı oda için tarihleri çakışan rezervasyonların engellenmesi (iptal edilenler hariç)
  * Check-in anında oda durumunun otomatik `Dolu` yapılması
  * Check-out anında (`Aktif` -> `Tamamlandi`) oda durumunun otomatik `Temizlikte` yapılması
  * İşlem loglarının `SESSION_CONTEXT('KullaniciId')` üzerinden `IslemLog` tablosuna kaydedilmesi

## Yapılan Testler

* **Transaction / ROLLBACK (Check-out) Testi:** Aktif bir konaklama için geçersiz ödeme yöntemi (`Bitcoin`) ile check-out denendiğinde
`CHECK constraint` hatası alınarak `ROLLBACK` çalıştırıldığı; konaklamanın `Aktif`, odanın `Dolu` kaldığı ve ödeme sayısının değişmediği SSMS üzerinde test edilip doğrulandı.
