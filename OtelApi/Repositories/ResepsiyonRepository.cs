using Dapper;
using OtelApi.Dtos;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class ResepsiyonRepository(SqlConnectionFactory db)
{
    // İki view'ı da doğrudan okuyoruz
    public async Task<IEnumerable<GunlukIslemDto>> GunlukListe()
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<GunlukIslemDto>(
            "SELECT * FROM dbo.vw_BugunGirisCikis ORDER BY IslemTipi DESC, OdaNo");
    }

    public async Task<IEnumerable<OdaDurumDto>> OdaDurumlari()
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<OdaDurumDto>(
            "SELECT * FROM dbo.vw_OdaDurumVeTemizlik ORDER BY OdaNo");
    }

    // Konaklamayı başlatır. Odayı "Dolu" yapma işi trigger'da.
    public async Task<int?> CheckIn(int kullaniciId, int rezervasyonId)
    {
        using var baglanti = await db.KullaniciIleAc(kullaniciId);
        using var islem = baglanti.BeginTransaction();

        var konaklamaId = await baglanti.ExecuteScalarAsync<int?>("""
            INSERT INTO dbo.Konaklama (RezervasyonId)
            SELECT r.RezervasyonId
            FROM dbo.Rezervasyon AS r
            JOIN dbo.Oda AS o ON o.OdaId = r.OdaId
            WHERE r.RezervasyonId = @rezervasyonId
              AND r.Durum IN (N'Beklemede', N'Onaylandi')
              AND r.GirisTarihi <= CAST(SYSDATETIME() AS date)
              AND r.CikisTarihi > CAST(SYSDATETIME() AS date)
              AND o.Durum = N'Bos'
              AND NOT EXISTS (SELECT 1 FROM dbo.Konaklama AS k WHERE k.RezervasyonId = r.RezervasyonId);

            SELECT CAST(SCOPE_IDENTITY() AS int);
            """, new { rezervasyonId }, islem);

        if (konaklamaId is null) return null;

        await baglanti.ExecuteAsync("""
            UPDATE dbo.Rezervasyon SET Durum = N'Onaylandi'
            WHERE RezervasyonId = @rezervasyonId AND Durum = N'Beklemede'
            """, new { rezervasyonId }, islem);

        islem.Commit();
        return konaklamaId;
    }

    // Temizlik kaydı ekler. Odayı "Bos" yapma işi trigger'da.
    public async Task<bool> TemizlikKaydet(int kullaniciId, int odaId)
    {
        using var baglanti = await db.KullaniciIleAc(kullaniciId);
        var sayi = await baglanti.ExecuteAsync("""
            INSERT INTO dbo.TemizlikKaydi (OdaId, PersonelId)
            SELECT o.OdaId, p.PersonelId
            FROM dbo.Oda AS o
            JOIN dbo.Personel AS p ON p.KullaniciId = @kullaniciId
            WHERE o.OdaId = @odaId AND o.Durum = N'Temizlikte'
            """, new { kullaniciId, odaId });
        return sayi > 0;
    }
}