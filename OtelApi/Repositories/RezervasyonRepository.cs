using Dapper;
using Microsoft.Data.SqlClient;
using OtelApi.Dtos;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class RezervasyonRepository(SqlConnectionFactory db)
{
    // Bağlantıyı açar ve log trigger'ına işlemi kimin yaptığını bildirir
    private async Task<SqlConnection> Ac(int kullaniciId)
    {
        var baglanti = db.CreateConnection();
        await baglanti.OpenAsync();
        await baglanti.ExecuteAsync(
            "EXEC sys.sp_set_session_context @key = N'KullaniciId', @value = @kullaniciId",
            new { kullaniciId });
        return baglanti;
    }

    // Yeni rezervasyonun numarasını döner, oda uygun değilse null döner
    public async Task<int?> Olustur(int kullaniciId, RezervasyonIstek istek)
    {
        using var baglanti = await Ac(kullaniciId);
        return await baglanti.ExecuteScalarAsync<int?>("""
            INSERT INTO dbo.Rezervasyon (MisafirId, OdaId, GirisTarihi, CikisTarihi)
            SELECT m.MisafirId, o.OdaId, @Giris, @Cikis
            FROM dbo.Misafir AS m
            JOIN dbo.Oda AS o ON o.OdaId = @OdaId AND o.Durum <> N'Bakimda'
            WHERE m.KullaniciId = @kullaniciId;

            SELECT CAST(SCOPE_IDENTITY() AS int);
            """, new { kullaniciId, istek.OdaId, Giris = istek.Giris.Date, Cikis = istek.Cikis.Date });
    }

    public async Task<IEnumerable<RezervasyonDto>> Listele(int kullaniciId)
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QueryAsync<RezervasyonDto>("""
            SELECT r.RezervasyonId, o.OdaNo, t.TipAdi, r.GirisTarihi, r.CikisTarihi, r.Durum,
                   f.OdaTutari,
                   CAST(CASE WHEN r.Durum IN (N'Beklemede', N'Onaylandi')
                              AND r.GirisTarihi > CAST(SYSDATETIME() AS date)
                             THEN 1 ELSE 0 END AS bit) AS IptalEdilebilir
            FROM dbo.Rezervasyon AS r
            JOIN dbo.Misafir AS m ON m.MisafirId = r.MisafirId
            JOIN dbo.Oda AS o ON o.OdaId = r.OdaId
            JOIN dbo.OdaTipi AS t ON t.OdaTipiId = o.OdaTipiId
            CROSS APPLY (SELECT SUM(g.GecelikFiyat) AS OdaTutari
                         FROM dbo.fn_GeceFiyatlari(o.OdaTipiId, r.GirisTarihi, r.CikisTarihi) AS g) AS f
            WHERE m.KullaniciId = @kullaniciId
            ORDER BY r.GirisTarihi DESC
            """, new { kullaniciId });
    }

    // Yalnızca kişinin kendi, henüz başlamamış rezervasyonunu iptal eder
    public async Task<bool> IptalEt(int kullaniciId, int rezervasyonId)
    {
        using var baglanti = await Ac(kullaniciId);
        var sayi = await baglanti.ExecuteAsync("""
            UPDATE r SET r.Durum = N'Iptal'
            FROM dbo.Rezervasyon AS r
            JOIN dbo.Misafir AS m ON m.MisafirId = r.MisafirId
            WHERE r.RezervasyonId = @rezervasyonId
              AND m.KullaniciId = @kullaniciId
              AND r.Durum IN (N'Beklemede', N'Onaylandi')
              AND r.GirisTarihi > CAST(SYSDATETIME() AS date)
            """, new { kullaniciId, rezervasyonId });
        return sayi > 0;
    }
}