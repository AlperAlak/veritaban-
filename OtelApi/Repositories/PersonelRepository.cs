using OtelApi.Dtos;
using OtelApi.Infrastructure;

namespace OtelApi.Repositories;

// Personelin giriş hesabı Kullanici tablosunda. İki tablo tek transaction'da değişir.
public class PersonelRepository(SqlConnectionFactory db) : CrudRepository<PersonelDto>(db,
    """
    SELECT p.PersonelId, p.Ad, p.Soyad, p.Gorev, p.Telefon, k.Email, k.Rol
    FROM dbo.Personel AS p
    JOIN dbo.Kullanici AS k ON k.KullaniciId = p.KullaniciId
    ORDER BY p.Ad, p.Soyad
    """,
    """
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    INSERT INTO dbo.Kullanici (Email, SifreHash, Rol) VALUES (@Email, @SifreHash, @Rol);
    INSERT INTO dbo.Personel (KullaniciId, Ad, Soyad, Gorev, Telefon)
    VALUES (SCOPE_IDENTITY(), @Ad, @Soyad, @Gorev, @Telefon);
    COMMIT TRANSACTION;
    """,
    """
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    UPDATE dbo.Personel SET Ad = @Ad, Soyad = @Soyad, Gorev = @Gorev, Telefon = @Telefon
    WHERE PersonelId = @Id;
    UPDATE k SET k.Email = @Email, k.Rol = @Rol, k.SifreHash = COALESCE(@SifreHash, k.SifreHash)
    FROM dbo.Kullanici AS k
    JOIN dbo.Personel AS p ON p.KullaniciId = k.KullaniciId
    WHERE p.PersonelId = @Id;
    COMMIT TRANSACTION;
    """,
    """
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @hesap INT = (SELECT KullaniciId FROM dbo.Personel WHERE PersonelId = @Id);
    DELETE FROM dbo.Personel WHERE PersonelId = @Id;
    DELETE FROM dbo.Kullanici WHERE KullaniciId = @hesap;
    COMMIT TRANSACTION;
    """);