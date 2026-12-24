using System.Data;
using Dapper;
using OtelApi.Dtos;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class KonaklamaRepository(SqlConnectionFactory db)
{
    public async Task<IEnumerable<AktifKonaklamaDto>> Aktifler()
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<AktifKonaklamaDto>("""
            SELECT k.KonaklamaId, o.OdaNo, m.Ad + N' ' + m.Soyad AS MisafirAdSoyad,
                   k.CheckInZamani, r.CikisTarihi
            FROM dbo.Konaklama AS k
            JOIN dbo.Rezervasyon AS r ON r.RezervasyonId = k.RezervasyonId
            JOIN dbo.Misafir AS m ON m.MisafirId = r.MisafirId
            JOIN dbo.Oda AS o ON o.OdaId = r.OdaId
            WHERE k.Durum = N'Aktif'
            ORDER BY r.CikisTarihi, o.OdaNo
            """);
    }

    public async Task<IEnumerable<HizmetDto>> Hizmetler()
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<HizmetDto>(
            "SELECT EkHizmetId, HizmetAdi, BirimFiyat FROM dbo.EkHizmet ORDER BY HizmetAdi");
    }

    public async Task<HesapDto> Hesap(int konaklamaId)
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QuerySingleAsync<HesapDto>(
            "dbo.usp_KonaklamaToplamTutar",
            new { KonaklamaId = konaklamaId },
            commandType: CommandType.StoredProcedure);
    }

    // O günkü fiyatı kayda kopyalar, sonradan zam gelse de bu hesap değişmez
    public async Task<bool> HizmetEkle(int kullaniciId, int konaklamaId, HizmetIstek istek)
    {
        using var baglanti = await db.KullaniciIleAc(kullaniciId);
        var sayi = await baglanti.ExecuteAsync("""
            INSERT INTO dbo.KonaklamaHizmeti (KonaklamaId, EkHizmetId, Adet, UygulananBirimFiyat)
            SELECT k.KonaklamaId, e.EkHizmetId, @Adet, e.BirimFiyat
            FROM dbo.Konaklama AS k
            JOIN dbo.EkHizmet AS e ON e.EkHizmetId = @EkHizmetId
            WHERE k.KonaklamaId = @konaklamaId AND k.Durum = N'Aktif'
            """, new { konaklamaId, istek.EkHizmetId, istek.Adet });
        return sayi > 0;
    }

    public async Task<bool> OdemeAl(int kullaniciId, int konaklamaId, OdemeIstek istek)
    {
        using var baglanti = await db.KullaniciIleAc(kullaniciId);
        var sayi = await baglanti.ExecuteAsync("""
            INSERT INTO dbo.Odeme (KonaklamaId, Tutar, OdemeYontemi)
            SELECT KonaklamaId, @Tutar, @OdemeYontemi
            FROM dbo.Konaklama
            WHERE KonaklamaId = @konaklamaId AND Durum = N'Aktif'
            """, new { konaklamaId, istek.Tutar, istek.OdemeYontemi });
        return sayi > 0;
    }

    // Tutar göndermiyoruz: prosedür kalan borcun tamamını kendisi hesaplayıp tahsil eder
    public async Task CheckOut(int kullaniciId, int konaklamaId, string odemeYontemi)
    {
        using var baglanti = await db.KullaniciIleAc(kullaniciId);
        await baglanti.ExecuteAsync(
            "dbo.usp_CheckOut",
            new { KonaklamaId = konaklamaId, OdemeYontemi = odemeYontemi },
            commandType: CommandType.StoredProcedure);
    }
}