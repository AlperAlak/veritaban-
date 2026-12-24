using Dapper;
using OtelApi.Entities;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class OdaTipiRepository(SqlConnectionFactory db) : CrudRepository<OdaTipi>(db,
    "SELECT * FROM dbo.OdaTipi ORDER BY OdaTipiId",
    "INSERT INTO dbo.OdaTipi (TipAdi, Kapasite, Aciklama) VALUES (@TipAdi, @Kapasite, @Aciklama)",
    "UPDATE dbo.OdaTipi SET TipAdi = @TipAdi, Kapasite = @Kapasite, Aciklama = @Aciklama WHERE OdaTipiId = @Id",
    "DELETE FROM dbo.OdaTipi WHERE OdaTipiId = @Id");

// Yönetici odayı yalnızca Bos veya Bakimda yapabilir; Dolu ve Temizlikte'yi trigger'lar yönetir
public class OdaYonetimRepository(SqlConnectionFactory db) : CrudRepository<Oda>(db,
    "SELECT * FROM dbo.Oda ORDER BY OdaNo",
    """
    INSERT INTO dbo.Oda (OdaTipiId, OdaNo, Kat, Durum)
    VALUES (@OdaTipiId, @OdaNo, @Kat, CASE WHEN @Durum = N'Bakimda' THEN N'Bakimda' ELSE N'Bos' END)
    """,
    """
    UPDATE dbo.Oda
    SET OdaTipiId = @OdaTipiId, OdaNo = @OdaNo, Kat = @Kat,
        Durum = CASE WHEN Durum IN (N'Bos', N'Bakimda') AND @Durum IN (N'Bos', N'Bakimda')
                     THEN @Durum ELSE Durum END
    WHERE OdaId = @Id
    """,
    "DELETE FROM dbo.Oda WHERE OdaId = @Id");

public class EkHizmetRepository(SqlConnectionFactory db) : CrudRepository<EkHizmet>(db,
    "SELECT * FROM dbo.EkHizmet ORDER BY HizmetAdi",
    "INSERT INTO dbo.EkHizmet (HizmetAdi, BirimFiyat) VALUES (@HizmetAdi, @BirimFiyat)",
    "UPDATE dbo.EkHizmet SET HizmetAdi = @HizmetAdi, BirimFiyat = @BirimFiyat WHERE EkHizmetId = @Id",
    "DELETE FROM dbo.EkHizmet WHERE EkHizmetId = @Id");

public class SezonFiyatiRepository(SqlConnectionFactory db) : CrudRepository<SezonFiyati>(db,
    "SELECT * FROM dbo.SezonFiyati ORDER BY OdaTipiId, BaslangicTarihi",
    """
    INSERT INTO dbo.SezonFiyati (OdaTipiId, BaslangicTarihi, BitisTarihi, GecelikFiyat)
    VALUES (@OdaTipiId, @BaslangicTarihi, @BitisTarihi, @GecelikFiyat)
    """,
    """
    UPDATE dbo.SezonFiyati
    SET OdaTipiId = @OdaTipiId, BaslangicTarihi = @BaslangicTarihi,
        BitisTarihi = @BitisTarihi, GecelikFiyat = @GecelikFiyat
    WHERE SezonFiyatiId = @Id
    """,
    "DELETE FROM dbo.SezonFiyati WHERE SezonFiyatiId = @Id")
{
    // Aynı oda tipi için tarihleri kesişen başka bir sezon var mı?
    public async Task<bool> CakisanVarMi(SezonFiyati s, int? haricId)
    {
        using var baglanti = Db.CreateConnection();
        return await baglanti.ExecuteScalarAsync<int>("""
            SELECT COUNT(*) FROM dbo.SezonFiyati
            WHERE OdaTipiId = @OdaTipiId
              AND BaslangicTarihi <= @BitisTarihi
              AND BitisTarihi >= @BaslangicTarihi
              AND (@haricId IS NULL OR SezonFiyatiId <> @haricId)
            """, new { s.OdaTipiId, s.BaslangicTarihi, s.BitisTarihi, haricId }) > 0;
    }
}