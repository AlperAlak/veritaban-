using Dapper;
using OtelApi.Dtos;
using OtelApi.Entities;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

public class KullaniciRepository(SqlConnectionFactory db)
{
    public async Task<Kullanici?> EmailIleGetir(string email)
    {
        using var baglanti = db.CreateConnection();
        return await baglanti.QuerySingleOrDefaultAsync<Kullanici>(
            "SELECT KullaniciId, Email, SifreHash, Rol, OlusturmaTarihi FROM dbo.Kullanici WHERE Email = @email",
            new { email });
    }

    // İki tabloya birden yazar: ya ikisi de olur ya hiçbiri
    public async Task MisafirKaydet(KayitIstek istek, string sifreHash)
    {
        using var baglanti = db.CreateConnection();
        await baglanti.OpenAsync();
        using var islem = baglanti.BeginTransaction();

        var kullaniciId = await baglanti.ExecuteScalarAsync<int>("""
            INSERT INTO dbo.Kullanici (Email, SifreHash, Rol)
            VALUES (@Email, @sifreHash, N'Misafir');
            SELECT CAST(SCOPE_IDENTITY() AS int);
            """, new { istek.Email, sifreHash }, islem);

        await baglanti.ExecuteAsync("""
            INSERT INTO dbo.Misafir (KullaniciId, Ad, Soyad, TcNo, Telefon)
            VALUES (@kullaniciId, @Ad, @Soyad, @TcNo, @Telefon)
            """, new { kullaniciId, istek.Ad, istek.Soyad, istek.TcNo, istek.Telefon }, islem);

        // Buraya gelmeden hata çıkarsa her şey geri alınır
        islem.Commit();
    }
}