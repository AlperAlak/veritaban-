-- OTEL VERITABANI KURULUMU: guncel yapi (GitHub, 21.12.2026) + ornek veriler
-- Mevcut OtelSistemDB silinmez, adi OtelSistemDB_eski olur.
-- Butun test hesaplarinin sifresi: Otel123!   (SifreHash yontemi: BCrypt)
--   yonetici@otel.test, resepsiyon@otel.test, misafir1@otel.test ... misafir60@otel.test
SET NOEXEC OFF;
GO
USE [master];
GO
IF DB_ID(N'OtelSistemDB') IS NOT NULL AND DB_ID(N'OtelSistemDB_eski') IS NOT NULL
BEGIN
    RAISERROR(N'OtelSistemDB_eski zaten var. Kurulum daha once calismis, hicbir sey degistirilmedi.', 16, 1);
    SET NOEXEC ON;
END
GO
IF DB_ID(N'OtelSistemDB') IS NOT NULL
BEGIN
    EXEC (N'ALTER DATABASE [OtelSistemDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;');
    EXEC (N'ALTER DATABASE [OtelSistemDB] MODIFY NAME = [OtelSistemDB_eski];');
    EXEC (N'ALTER DATABASE [OtelSistemDB_eski] SET MULTI_USER;');
END
GO
DECLARE @Ek NVARCHAR(20) = CONVERT(NVARCHAR(8), SYSDATETIME(), 112) + REPLACE(CONVERT(NVARCHAR(8), SYSDATETIME(), 108), N':', N'');
DECLARE @VeriYolu NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(260));
DECLARE @LogYolu NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultLogPath') AS NVARCHAR(260));
DECLARE @Komut NVARCHAR(MAX) =
    N'CREATE DATABASE [OtelSistemDB] ON PRIMARY (NAME = N''OtelSistemDB'', FILENAME = N''' + @VeriYolu + N'OtelSistemDB_' + @Ek + N'.mdf'')'
  + N' LOG ON (NAME = N''OtelSistemDB_log'', FILENAME = N''' + @LogYolu + N'OtelSistemDB_' + @Ek + N'_log.ldf'');';
EXEC (@Komut);
GO
USE [OtelSistemDB];
GO
IF DB_NAME() <> N'OtelSistemDB'
BEGIN
    RAISERROR(N'Yeni veritabani olusturulamadi, kurulum durduruldu.', 16, 1);
    SET NOEXEC ON;
END
GO
/****** Object:  Table [dbo].[SezonFiyati]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SezonFiyati](
	[SezonFiyatiId] [int] IDENTITY(1,1) NOT NULL,
	[OdaTipiId] [int] NOT NULL,
	[BaslangicTarihi] [date] NOT NULL,
	[BitisTarihi] [date] NOT NULL,
	[GecelikFiyat] [decimal](10, 2) NOT NULL,
 CONSTRAINT [PK_SezonFiyati] PRIMARY KEY CLUSTERED 
(
	[SezonFiyatiId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  UserDefinedFunction [dbo].[fn_GeceFiyatlari]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   FUNCTION [dbo].[fn_GeceFiyatlari]
(
    @OdaTipiId   INT,
    @GirisTarihi DATE,
    @CikisTarihi DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT g.Gece, f.GecelikFiyat
    FROM (
        
        SELECT TOP (CASE WHEN @CikisTarihi > @GirisTarihi
                         THEN DATEDIFF(DAY, @GirisTarihi, @CikisTarihi) ELSE 0 END)
               DATEADD(DAY, CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) - 1, @GirisTarihi) AS Gece
        FROM sys.all_objects AS a
        CROSS JOIN sys.all_objects AS b      
    ) AS g
    OUTER APPLY (

        SELECT TOP (1) sf.GecelikFiyat
        FROM dbo.SezonFiyati AS sf
        WHERE sf.OdaTipiId = @OdaTipiId
          AND g.Gece BETWEEN sf.BaslangicTarihi AND sf.BitisTarihi
        ORDER BY sf.BaslangicTarihi DESC
    ) AS f
);
GO
/****** Object:  Table [dbo].[Misafir]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Misafir](
	[MisafirId] [int] IDENTITY(1,1) NOT NULL,
	[KullaniciId] [int] NULL,
	[Ad] [nvarchar](50) NOT NULL,
	[Soyad] [nvarchar](50) NOT NULL,
	[TcNo] [char](11) NOT NULL,
	[Telefon] [nvarchar](20) NULL,
 CONSTRAINT [PK_Misafir] PRIMARY KEY CLUSTERED 
(
	[MisafirId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Misafir_TcNo] UNIQUE NONCLUSTERED 
(
	[TcNo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[OdaTipi]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OdaTipi](
	[OdaTipiId] [int] IDENTITY(1,1) NOT NULL,
	[TipAdi] [nvarchar](50) NOT NULL,
	[Kapasite] [int] NOT NULL,
	[Aciklama] [nvarchar](255) NULL,
 CONSTRAINT [PK_OdaTipi] PRIMARY KEY CLUSTERED 
(
	[OdaTipiId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_OdaTipi_TipAdi] UNIQUE NONCLUSTERED 
(
	[TipAdi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Oda]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Oda](
	[OdaId] [int] IDENTITY(1,1) NOT NULL,
	[OdaTipiId] [int] NOT NULL,
	[OdaNo] [nvarchar](10) NOT NULL,
	[Kat] [int] NOT NULL,
	[Durum] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_Oda] PRIMARY KEY CLUSTERED 
(
	[OdaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Oda_OdaNo] UNIQUE NONCLUSTERED 
(
	[OdaNo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Rezervasyon]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Rezervasyon](
	[RezervasyonId] [int] IDENTITY(1,1) NOT NULL,
	[MisafirId] [int] NOT NULL,
	[OdaId] [int] NOT NULL,
	[RezervasyonTarihi] [datetime2](0) NOT NULL,
	[GirisTarihi] [date] NOT NULL,
	[CikisTarihi] [date] NOT NULL,
	[Durum] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_Rezervasyon] PRIMARY KEY CLUSTERED 
(
	[RezervasyonId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Konaklama]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Konaklama](
	[KonaklamaId] [int] IDENTITY(1,1) NOT NULL,
	[RezervasyonId] [int] NOT NULL,
	[CheckInZamani] [datetime2](0) NOT NULL,
	[CheckOutZamani] [datetime2](0) NULL,
	[Durum] [nvarchar](20) NOT NULL,
 CONSTRAINT [PK_Konaklama] PRIMARY KEY CLUSTERED 
(
	[KonaklamaId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Konaklama_Rezervasyon] UNIQUE NONCLUSTERED 
(
	[RezervasyonId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_BugunGirisCikis]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_BugunGirisCikis]
AS
SELECT
    N'Giris' AS IslemTipi,
    r.RezervasyonId,
    CAST(NULL AS INT) AS KonaklamaId,
    o.OdaId,
    o.OdaNo,
    ot.TipAdi AS OdaTipi,
    m.Ad + N' ' + m.Soyad AS MisafirAdSoyad,
    m.Telefon,
    r.GirisTarihi AS PlanlananTarih,
    r.Durum
FROM dbo.Rezervasyon AS r
JOIN dbo.Misafir AS m ON m.MisafirId = r.MisafirId
JOIN dbo.Oda AS o ON o.OdaId = r.OdaId
JOIN dbo.OdaTipi AS ot ON ot.OdaTipiId = o.OdaTipiId
WHERE r.GirisTarihi = CAST(SYSDATETIME() AS DATE)
  AND r.Durum IN (N'Beklemede', N'Onaylandi')
  AND NOT EXISTS (
        SELECT 1
        FROM dbo.Konaklama AS k
        WHERE k.RezervasyonId = r.RezervasyonId
      )

UNION ALL

SELECT
    N'Cikis' AS IslemTipi,
    r.RezervasyonId,
    k.KonaklamaId,
    o.OdaId,
    o.OdaNo,
    ot.TipAdi AS OdaTipi,
    m.Ad + N' ' + m.Soyad AS MisafirAdSoyad,
    m.Telefon,
    r.CikisTarihi AS PlanlananTarih,
    k.Durum
FROM dbo.Konaklama AS k
JOIN dbo.Rezervasyon AS r ON r.RezervasyonId = k.RezervasyonId
JOIN dbo.Misafir AS m ON m.MisafirId = r.MisafirId
JOIN dbo.Oda AS o ON o.OdaId = r.OdaId
JOIN dbo.OdaTipi AS ot ON ot.OdaTipiId = o.OdaTipiId
WHERE r.CikisTarihi = CAST(SYSDATETIME() AS DATE)
  AND k.Durum = N'Aktif';

GO
/****** Object:  Table [dbo].[Personel]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Personel](
	[PersonelId] [int] IDENTITY(1,1) NOT NULL,
	[KullaniciId] [int] NOT NULL,
	[Ad] [nvarchar](50) NOT NULL,
	[Soyad] [nvarchar](50) NOT NULL,
	[Gorev] [nvarchar](50) NOT NULL,
	[Telefon] [nvarchar](20) NULL,
 CONSTRAINT [PK_Personel] PRIMARY KEY CLUSTERED 
(
	[PersonelId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Personel_Kullanici] UNIQUE NONCLUSTERED 
(
	[KullaniciId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TemizlikKaydi]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TemizlikKaydi](
	[TemizlikKaydiId] [int] IDENTITY(1,1) NOT NULL,
	[OdaId] [int] NOT NULL,
	[PersonelId] [int] NOT NULL,
	[TemizlikTarihi] [datetime2](0) NOT NULL,
	[Aciklama] [nvarchar](500) NULL,
 CONSTRAINT [PK_TemizlikKaydi] PRIMARY KEY CLUSTERED 
(
	[TemizlikKaydiId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_OdaDurumVeTemizlik]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_OdaDurumVeTemizlik]
AS
SELECT
    o.OdaId,
    o.OdaNo,
    o.Kat,
    ot.TipAdi AS OdaTipi,
    ot.Kapasite,
    o.Durum AS GuncelDurum,
    son.TemizlikTarihi AS SonTemizlikTarihi,
    son.TemizleyenPersonel,
    son.Aciklama AS SonTemizlikAciklama
FROM dbo.Oda AS o
JOIN dbo.OdaTipi AS ot ON ot.OdaTipiId = o.OdaTipiId
OUTER APPLY (
    SELECT TOP (1)
        tk.TemizlikTarihi,
        p.Ad + N' ' + p.Soyad AS TemizleyenPersonel,
        tk.Aciklama
    FROM dbo.TemizlikKaydi AS tk
    JOIN dbo.Personel AS p ON p.PersonelId = tk.PersonelId
    WHERE tk.OdaId = o.OdaId
    ORDER BY tk.TemizlikTarihi DESC, tk.TemizlikKaydiId DESC
) AS son;

GO
/****** Object:  Table [dbo].[EkHizmet]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[EkHizmet](
	[EkHizmetId] [int] IDENTITY(1,1) NOT NULL,
	[HizmetAdi] [nvarchar](100) NOT NULL,
	[BirimFiyat] [decimal](10, 2) NOT NULL,
 CONSTRAINT [PK_EkHizmet] PRIMARY KEY CLUSTERED 
(
	[EkHizmetId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_EkHizmet_HizmetAdi] UNIQUE NONCLUSTERED 
(
	[HizmetAdi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[IslemLog]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[IslemLog](
	[LogId] [bigint] IDENTITY(1,1) NOT NULL,
	[KullaniciId] [int] NULL,
	[TabloAdi] [nvarchar](128) NOT NULL,
	[KayitId] [int] NOT NULL,
	[IslemTipi] [nvarchar](10) NOT NULL,
	[EskiVeri] [nvarchar](max) NULL,
	[YeniVeri] [nvarchar](max) NULL,
	[Tarih] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_IslemLog] PRIMARY KEY CLUSTERED 
(
	[LogId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[KonaklamaHizmeti]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KonaklamaHizmeti](
	[KonaklamaHizmetiId] [int] IDENTITY(1,1) NOT NULL,
	[KonaklamaId] [int] NOT NULL,
	[EkHizmetId] [int] NOT NULL,
	[Adet] [int] NOT NULL,
	[UygulananBirimFiyat] [decimal](10, 2) NOT NULL,
	[Tarih] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_KonaklamaHizmeti] PRIMARY KEY CLUSTERED 
(
	[KonaklamaHizmetiId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Kullanici]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Kullanici](
	[KullaniciId] [int] IDENTITY(1,1) NOT NULL,
	[Email] [nvarchar](255) NOT NULL,
	[SifreHash] [nvarchar](255) NOT NULL,
	[Rol] [nvarchar](20) NOT NULL,
	[OlusturmaTarihi] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_Kullanici] PRIMARY KEY CLUSTERED 
(
	[KullaniciId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Kullanici_Email] UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Odeme]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Odeme](
	[OdemeId] [int] IDENTITY(1,1) NOT NULL,
	[KonaklamaId] [int] NOT NULL,
	[Tutar] [decimal](12, 2) NOT NULL,
	[OdemeYontemi] [nvarchar](20) NOT NULL,
	[OdemeTarihi] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_Odeme] PRIMARY KEY CLUSTERED 
(
	[OdemeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_IslemLog_Tablo_Kayit]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_IslemLog_Tablo_Kayit] ON [dbo].[IslemLog]
(
	[TabloAdi] ASC,
	[KayitId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_IslemLog_Tarih]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_IslemLog_Tarih] ON [dbo].[IslemLog]
(
	[Tarih] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_KonaklamaHizmeti_KonaklamaId]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_KonaklamaHizmeti_KonaklamaId] ON [dbo].[KonaklamaHizmeti]
(
	[KonaklamaId] ASC
)
INCLUDE([EkHizmetId],[Adet],[UygulananBirimFiyat]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_Misafir_KullaniciId]    Script Date: 21.12.2026 18:06:35 ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_Misafir_KullaniciId] ON [dbo].[Misafir]
(
	[KullaniciId] ASC
)
WHERE ([KullaniciId] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Oda_OdaTipiId]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_Oda_OdaTipiId] ON [dbo].[Oda]
(
	[OdaTipiId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Odeme_KonaklamaId]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_Odeme_KonaklamaId] ON [dbo].[Odeme]
(
	[KonaklamaId] ASC
)
INCLUDE([Tutar],[OdemeTarihi]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Rezervasyon_MisafirId]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_Rezervasyon_MisafirId] ON [dbo].[Rezervasyon]
(
	[MisafirId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Rezervasyon_Oda_Tarih]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_Rezervasyon_Oda_Tarih] ON [dbo].[Rezervasyon]
(
	[OdaId] ASC,
	[GirisTarihi] ASC,
	[CikisTarihi] ASC
)
INCLUDE([Durum]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Rezervasyon_Tarih]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_Rezervasyon_Tarih] ON [dbo].[Rezervasyon]
(
	[GirisTarihi] ASC,
	[CikisTarihi] ASC
)
INCLUDE([OdaId],[Durum]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_SezonFiyati_Tip_Baslangic]    Script Date: 21.12.2026 18:06:35 ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_SezonFiyati_Tip_Baslangic] ON [dbo].[SezonFiyati]
(
	[OdaTipiId] ASC,
	[BaslangicTarihi] ASC
)
INCLUDE([BitisTarihi],[GecelikFiyat]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TemizlikKaydi_Oda_Tarih]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_TemizlikKaydi_Oda_Tarih] ON [dbo].[TemizlikKaydi]
(
	[OdaId] ASC,
	[TemizlikTarihi] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TemizlikKaydi_PersonelId]    Script Date: 21.12.2026 18:06:35 ******/
CREATE NONCLUSTERED INDEX [IX_TemizlikKaydi_PersonelId] ON [dbo].[TemizlikKaydi]
(
	[PersonelId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[IslemLog] ADD  CONSTRAINT [DF_IslemLog_Tarih]  DEFAULT (sysdatetime()) FOR [Tarih]
GO
ALTER TABLE [dbo].[Konaklama] ADD  CONSTRAINT [DF_Konaklama_CheckIn]  DEFAULT (sysdatetime()) FOR [CheckInZamani]
GO
ALTER TABLE [dbo].[Konaklama] ADD  CONSTRAINT [DF_Konaklama_Durum]  DEFAULT (N'Aktif') FOR [Durum]
GO
ALTER TABLE [dbo].[KonaklamaHizmeti] ADD  CONSTRAINT [DF_KonaklamaHizmeti_Adet]  DEFAULT ((1)) FOR [Adet]
GO
ALTER TABLE [dbo].[KonaklamaHizmeti] ADD  CONSTRAINT [DF_KonaklamaHizmeti_Tarih]  DEFAULT (sysdatetime()) FOR [Tarih]
GO
ALTER TABLE [dbo].[Kullanici] ADD  CONSTRAINT [DF_Kullanici_OlusturmaTarihi]  DEFAULT (sysdatetime()) FOR [OlusturmaTarihi]
GO
ALTER TABLE [dbo].[Oda] ADD  CONSTRAINT [DF_Oda_Durum]  DEFAULT (N'Bos') FOR [Durum]
GO
ALTER TABLE [dbo].[Odeme] ADD  CONSTRAINT [DF_Odeme_Tarih]  DEFAULT (sysdatetime()) FOR [OdemeTarihi]
GO
ALTER TABLE [dbo].[Rezervasyon] ADD  CONSTRAINT [DF_Rezervasyon_RezTarihi]  DEFAULT (sysdatetime()) FOR [RezervasyonTarihi]
GO
ALTER TABLE [dbo].[Rezervasyon] ADD  CONSTRAINT [DF_Rezervasyon_Durum]  DEFAULT (N'Beklemede') FOR [Durum]
GO
ALTER TABLE [dbo].[TemizlikKaydi] ADD  CONSTRAINT [DF_TemizlikKaydi_Tarih]  DEFAULT (sysdatetime()) FOR [TemizlikTarihi]
GO
ALTER TABLE [dbo].[IslemLog]  WITH CHECK ADD  CONSTRAINT [FK_IslemLog_Kullanici] FOREIGN KEY([KullaniciId])
REFERENCES [dbo].[Kullanici] ([KullaniciId])
ON DELETE SET NULL
GO
ALTER TABLE [dbo].[IslemLog] CHECK CONSTRAINT [FK_IslemLog_Kullanici]
GO
ALTER TABLE [dbo].[Konaklama]  WITH CHECK ADD  CONSTRAINT [FK_Konaklama_Rezervasyon] FOREIGN KEY([RezervasyonId])
REFERENCES [dbo].[Rezervasyon] ([RezervasyonId])
GO
ALTER TABLE [dbo].[Konaklama] CHECK CONSTRAINT [FK_Konaklama_Rezervasyon]
GO
ALTER TABLE [dbo].[KonaklamaHizmeti]  WITH CHECK ADD  CONSTRAINT [FK_KonaklamaHizmeti_EkHizmet] FOREIGN KEY([EkHizmetId])
REFERENCES [dbo].[EkHizmet] ([EkHizmetId])
GO
ALTER TABLE [dbo].[KonaklamaHizmeti] CHECK CONSTRAINT [FK_KonaklamaHizmeti_EkHizmet]
GO
ALTER TABLE [dbo].[KonaklamaHizmeti]  WITH CHECK ADD  CONSTRAINT [FK_KonaklamaHizmeti_Konaklama] FOREIGN KEY([KonaklamaId])
REFERENCES [dbo].[Konaklama] ([KonaklamaId])
GO
ALTER TABLE [dbo].[KonaklamaHizmeti] CHECK CONSTRAINT [FK_KonaklamaHizmeti_Konaklama]
GO
ALTER TABLE [dbo].[Misafir]  WITH CHECK ADD  CONSTRAINT [FK_Misafir_Kullanici] FOREIGN KEY([KullaniciId])
REFERENCES [dbo].[Kullanici] ([KullaniciId])
ON DELETE SET NULL
GO
ALTER TABLE [dbo].[Misafir] CHECK CONSTRAINT [FK_Misafir_Kullanici]
GO
ALTER TABLE [dbo].[Oda]  WITH CHECK ADD  CONSTRAINT [FK_Oda_OdaTipi] FOREIGN KEY([OdaTipiId])
REFERENCES [dbo].[OdaTipi] ([OdaTipiId])
GO
ALTER TABLE [dbo].[Oda] CHECK CONSTRAINT [FK_Oda_OdaTipi]
GO
ALTER TABLE [dbo].[Odeme]  WITH CHECK ADD  CONSTRAINT [FK_Odeme_Konaklama] FOREIGN KEY([KonaklamaId])
REFERENCES [dbo].[Konaklama] ([KonaklamaId])
GO
ALTER TABLE [dbo].[Odeme] CHECK CONSTRAINT [FK_Odeme_Konaklama]
GO
ALTER TABLE [dbo].[Personel]  WITH CHECK ADD  CONSTRAINT [FK_Personel_Kullanici] FOREIGN KEY([KullaniciId])
REFERENCES [dbo].[Kullanici] ([KullaniciId])
GO
ALTER TABLE [dbo].[Personel] CHECK CONSTRAINT [FK_Personel_Kullanici]
GO
ALTER TABLE [dbo].[Rezervasyon]  WITH CHECK ADD  CONSTRAINT [FK_Rezervasyon_Misafir] FOREIGN KEY([MisafirId])
REFERENCES [dbo].[Misafir] ([MisafirId])
GO
ALTER TABLE [dbo].[Rezervasyon] CHECK CONSTRAINT [FK_Rezervasyon_Misafir]
GO
ALTER TABLE [dbo].[Rezervasyon]  WITH CHECK ADD  CONSTRAINT [FK_Rezervasyon_Oda] FOREIGN KEY([OdaId])
REFERENCES [dbo].[Oda] ([OdaId])
GO
ALTER TABLE [dbo].[Rezervasyon] CHECK CONSTRAINT [FK_Rezervasyon_Oda]
GO
ALTER TABLE [dbo].[SezonFiyati]  WITH CHECK ADD  CONSTRAINT [FK_SezonFiyati_OdaTipi] FOREIGN KEY([OdaTipiId])
REFERENCES [dbo].[OdaTipi] ([OdaTipiId])
GO
ALTER TABLE [dbo].[SezonFiyati] CHECK CONSTRAINT [FK_SezonFiyati_OdaTipi]
GO
ALTER TABLE [dbo].[TemizlikKaydi]  WITH CHECK ADD  CONSTRAINT [FK_TemizlikKaydi_Oda] FOREIGN KEY([OdaId])
REFERENCES [dbo].[Oda] ([OdaId])
GO
ALTER TABLE [dbo].[TemizlikKaydi] CHECK CONSTRAINT [FK_TemizlikKaydi_Oda]
GO
ALTER TABLE [dbo].[TemizlikKaydi]  WITH CHECK ADD  CONSTRAINT [FK_TemizlikKaydi_Personel] FOREIGN KEY([PersonelId])
REFERENCES [dbo].[Personel] ([PersonelId])
GO
ALTER TABLE [dbo].[TemizlikKaydi] CHECK CONSTRAINT [FK_TemizlikKaydi_Personel]
GO
ALTER TABLE [dbo].[EkHizmet]  WITH CHECK ADD  CONSTRAINT [CK_EkHizmet_BirimFiyat] CHECK  (([BirimFiyat]>=(0)))
GO
ALTER TABLE [dbo].[EkHizmet] CHECK CONSTRAINT [CK_EkHizmet_BirimFiyat]
GO
ALTER TABLE [dbo].[IslemLog]  WITH CHECK ADD  CONSTRAINT [CK_IslemLog_EskiJson] CHECK  (([EskiVeri] IS NULL OR isjson([EskiVeri])=(1)))
GO
ALTER TABLE [dbo].[IslemLog] CHECK CONSTRAINT [CK_IslemLog_EskiJson]
GO
ALTER TABLE [dbo].[IslemLog]  WITH CHECK ADD  CONSTRAINT [CK_IslemLog_IslemTipi] CHECK  (([IslemTipi]=N'DELETE' OR [IslemTipi]=N'UPDATE' OR [IslemTipi]=N'INSERT'))
GO
ALTER TABLE [dbo].[IslemLog] CHECK CONSTRAINT [CK_IslemLog_IslemTipi]
GO
ALTER TABLE [dbo].[IslemLog]  WITH CHECK ADD  CONSTRAINT [CK_IslemLog_YeniJson] CHECK  (([YeniVeri] IS NULL OR isjson([YeniVeri])=(1)))
GO
ALTER TABLE [dbo].[IslemLog] CHECK CONSTRAINT [CK_IslemLog_YeniJson]
GO
ALTER TABLE [dbo].[Konaklama]  WITH CHECK ADD  CONSTRAINT [CK_Konaklama_CheckOut] CHECK  (([CheckOutZamani] IS NULL OR [CheckOutZamani]>=[CheckInZamani]))
GO
ALTER TABLE [dbo].[Konaklama] CHECK CONSTRAINT [CK_Konaklama_CheckOut]
GO
ALTER TABLE [dbo].[Konaklama]  WITH CHECK ADD  CONSTRAINT [CK_Konaklama_Durum] CHECK  (([Durum]=N'Tamamlandi' OR [Durum]=N'Aktif'))
GO
ALTER TABLE [dbo].[Konaklama] CHECK CONSTRAINT [CK_Konaklama_Durum]
GO
ALTER TABLE [dbo].[Konaklama]  WITH CHECK ADD  CONSTRAINT [CK_Konaklama_DurumTutarli] CHECK  (([Durum]=N'Aktif' AND [CheckOutZamani] IS NULL OR [Durum]=N'Tamamlandi' AND [CheckOutZamani] IS NOT NULL))
GO
ALTER TABLE [dbo].[Konaklama] CHECK CONSTRAINT [CK_Konaklama_DurumTutarli]
GO
ALTER TABLE [dbo].[KonaklamaHizmeti]  WITH CHECK ADD  CONSTRAINT [CK_KonaklamaHizmeti_Adet] CHECK  (([Adet]>(0)))
GO
ALTER TABLE [dbo].[KonaklamaHizmeti] CHECK CONSTRAINT [CK_KonaklamaHizmeti_Adet]
GO
ALTER TABLE [dbo].[KonaklamaHizmeti]  WITH CHECK ADD  CONSTRAINT [CK_KonaklamaHizmeti_Fiyat] CHECK  (([UygulananBirimFiyat]>=(0)))
GO
ALTER TABLE [dbo].[KonaklamaHizmeti] CHECK CONSTRAINT [CK_KonaklamaHizmeti_Fiyat]
GO
ALTER TABLE [dbo].[Kullanici]  WITH CHECK ADD  CONSTRAINT [CK_Kullanici_Email] CHECK  (([Email] like N'_%@_%._%'))
GO
ALTER TABLE [dbo].[Kullanici] CHECK CONSTRAINT [CK_Kullanici_Email]
GO
ALTER TABLE [dbo].[Kullanici]  WITH CHECK ADD  CONSTRAINT [CK_Kullanici_Rol] CHECK  (([Rol]=N'Yonetici' OR [Rol]=N'Resepsiyon' OR [Rol]=N'Misafir'))
GO
ALTER TABLE [dbo].[Kullanici] CHECK CONSTRAINT [CK_Kullanici_Rol]
GO
ALTER TABLE [dbo].[Misafir]  WITH CHECK ADD  CONSTRAINT [CK_Misafir_TcNo] CHECK  (([TcNo] like '[1-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'))
GO
ALTER TABLE [dbo].[Misafir] CHECK CONSTRAINT [CK_Misafir_TcNo]
GO
ALTER TABLE [dbo].[Oda]  WITH CHECK ADD  CONSTRAINT [CK_Oda_Durum] CHECK  (([Durum]=N'Bakimda' OR [Durum]=N'Temizlikte' OR [Durum]=N'Dolu' OR [Durum]=N'Bos'))
GO
ALTER TABLE [dbo].[Oda] CHECK CONSTRAINT [CK_Oda_Durum]
GO
ALTER TABLE [dbo].[Oda]  WITH CHECK ADD  CONSTRAINT [CK_Oda_Kat] CHECK  (([Kat]>=(-2) AND [Kat]<=(100)))
GO
ALTER TABLE [dbo].[Oda] CHECK CONSTRAINT [CK_Oda_Kat]
GO
ALTER TABLE [dbo].[OdaTipi]  WITH CHECK ADD  CONSTRAINT [CK_OdaTipi_Kapasite] CHECK  (([Kapasite]>=(1) AND [Kapasite]<=(10)))
GO
ALTER TABLE [dbo].[OdaTipi] CHECK CONSTRAINT [CK_OdaTipi_Kapasite]
GO
ALTER TABLE [dbo].[Odeme]  WITH CHECK ADD  CONSTRAINT [CK_Odeme_Tutar] CHECK  (([Tutar]>(0)))
GO
ALTER TABLE [dbo].[Odeme] CHECK CONSTRAINT [CK_Odeme_Tutar]
GO
ALTER TABLE [dbo].[Odeme]  WITH CHECK ADD  CONSTRAINT [CK_Odeme_Yontem] CHECK  (([OdemeYontemi]=N'Diger' OR [OdemeYontemi]=N'Havale' OR [OdemeYontemi]=N'KrediKarti' OR [OdemeYontemi]=N'Nakit'))
GO
ALTER TABLE [dbo].[Odeme] CHECK CONSTRAINT [CK_Odeme_Yontem]
GO
ALTER TABLE [dbo].[Rezervasyon]  WITH CHECK ADD  CONSTRAINT [CK_Rezervasyon_Durum] CHECK  (([Durum]=N'Tamamlandi' OR [Durum]=N'Iptal' OR [Durum]=N'Onaylandi' OR [Durum]=N'Beklemede'))
GO
ALTER TABLE [dbo].[Rezervasyon] CHECK CONSTRAINT [CK_Rezervasyon_Durum]
GO
ALTER TABLE [dbo].[Rezervasyon]  WITH CHECK ADD  CONSTRAINT [CK_Rezervasyon_Tarih] CHECK  (([CikisTarihi]>[GirisTarihi]))
GO
ALTER TABLE [dbo].[Rezervasyon] CHECK CONSTRAINT [CK_Rezervasyon_Tarih]
GO
ALTER TABLE [dbo].[SezonFiyati]  WITH CHECK ADD  CONSTRAINT [CK_SezonFiyati_Fiyat] CHECK  (([GecelikFiyat]>(0)))
GO
ALTER TABLE [dbo].[SezonFiyati] CHECK CONSTRAINT [CK_SezonFiyati_Fiyat]
GO
ALTER TABLE [dbo].[SezonFiyati]  WITH CHECK ADD  CONSTRAINT [CK_SezonFiyati_Tarih] CHECK  (([BitisTarihi]>=[BaslangicTarihi]))
GO
ALTER TABLE [dbo].[SezonFiyati] CHECK CONSTRAINT [CK_SezonFiyati_Tarih]
GO
/****** Object:  StoredProcedure [dbo].[usp_AylikDolulukGelirRaporu]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[usp_AylikDolulukGelirRaporu]
    @Yil INT,
    @Ay  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Yil IS NULL OR @Ay IS NULL OR @Yil NOT BETWEEN 2000 AND 2100 OR @Ay NOT BETWEEN 1 AND 12
    BEGIN
        THROW 50020, N'Geçersiz yıl veya ay.', 1;
    END

    DECLARE @AyBasi    DATE = DATEFROMPARTS(@Yil, @Ay, 1);
    DECLARE @SonrakiAy DATE = DATEADD(MONTH, 1, @AyBasi);          
    DECLARE @GunSayisi INT  = DATEDIFF(DAY, @AyBasi, @SonrakiAy);

    ;WITH TipOda AS (
        SELECT OdaTipiId, COUNT(*) AS OdaSayisi
        FROM dbo.Oda
        GROUP BY OdaTipiId
    ),
    DoluGece AS (
        
        SELECT o.OdaTipiId,
               SUM(DATEDIFF(DAY,
                       CASE WHEN r.GirisTarihi > @AyBasi    THEN r.GirisTarihi ELSE @AyBasi    END,
                       CASE WHEN r.CikisTarihi < @SonrakiAy THEN r.CikisTarihi ELSE @SonrakiAy END)) AS DoluGece
        FROM dbo.Rezervasyon AS r
        JOIN dbo.Oda         AS o ON o.OdaId = r.OdaId
        WHERE r.Durum IN (N'Onaylandi', N'Tamamlandi')
          AND r.GirisTarihi < @SonrakiAy
          AND r.CikisTarihi > @AyBasi
        GROUP BY o.OdaTipiId
    ),
    TipGelir AS (
        SELECT o.OdaTipiId, SUM(od.Tutar) AS Gelir
        FROM dbo.Odeme       AS od
        JOIN dbo.Konaklama   AS k ON k.KonaklamaId   = od.KonaklamaId
        JOIN dbo.Rezervasyon AS r ON r.RezervasyonId = k.RezervasyonId
        JOIN dbo.Oda         AS o ON o.OdaId         = r.OdaId
        WHERE od.OdemeTarihi >= @AyBasi
          AND od.OdemeTarihi <  @SonrakiAy
        GROUP BY o.OdaTipiId
    )
    SELECT  CASE WHEN GROUPING(t.TipAdi) = 1 THEN N'TOPLAM' ELSE t.TipAdi END AS OdaTipi,
            SUM(c.OdaSayisi)                                  AS OdaSayisi,
            SUM(ISNULL(d.DoluGece, 0))                        AS DoluOdaGece,
            SUM(c.OdaSayisi) * @GunSayisi                     AS KullanilabilirOdaGece,
            CAST(100.0 * SUM(ISNULL(d.DoluGece, 0))
                 / NULLIF(SUM(c.OdaSayisi) * @GunSayisi, 0) AS DECIMAL(5,2)) AS DolulukYuzde,
            SUM(ISNULL(g.Gelir, 0))                           AS Gelir
    FROM dbo.OdaTipi AS t
    JOIN      TipOda   AS c ON c.OdaTipiId = t.OdaTipiId
    LEFT JOIN DoluGece AS d ON d.OdaTipiId = t.OdaTipiId
    LEFT JOIN TipGelir AS g ON g.OdaTipiId = t.OdaTipiId
    GROUP BY ROLLUP (t.TipAdi)
    ORDER BY GROUPING(t.TipAdi), t.TipAdi;
END
GO
/****** Object:  StoredProcedure [dbo].[usp_BosOdalariGetir]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE [dbo].[usp_BosOdalariGetir]
    @GirisTarihi DATE,
    @CikisTarihi DATE,
    @OdaTipiId   INT = NULL          
AS
BEGIN
    SET NOCOUNT ON;

    IF @GirisTarihi IS NULL OR @CikisTarihi IS NULL OR @CikisTarihi <= @GirisTarihi
    BEGIN
        THROW 50002, N'Geçersiz tarih aralığı: çıkış tarihi giriş tarihinden sonra olmalıdır.', 1;
    END

    SELECT  o.OdaId,
            o.OdaNo,
            o.Kat,
            t.OdaTipiId,
            t.TipAdi,
            t.Kapasite,
            fy.GeceSayisi,
            CASE WHEN fy.FiyatsizGece = 0 THEN fy.ToplamFiyat END AS ToplamFiyat   
    FROM dbo.Oda     AS o
    JOIN dbo.OdaTipi AS t ON t.OdaTipiId = o.OdaTipiId
    OUTER APPLY (
        SELECT COUNT(*)                                          AS GeceSayisi,
               SUM(x.GecelikFiyat)                               AS ToplamFiyat,
               SUM(CASE WHEN x.GecelikFiyat IS NULL THEN 1 ELSE 0 END) AS FiyatsizGece
        FROM dbo.fn_GeceFiyatlari(o.OdaTipiId, @GirisTarihi, @CikisTarihi) AS x
    ) AS fy
    WHERE (@OdaTipiId IS NULL OR o.OdaTipiId = @OdaTipiId)
      AND o.Durum <> N'Bakimda'
      AND NOT EXISTS (
            SELECT 1
            FROM dbo.Rezervasyon AS r
            WHERE r.OdaId       = o.OdaId
              AND r.Durum       <> N'Iptal'
              AND r.GirisTarihi <  @CikisTarihi      
              AND r.CikisTarihi >  @GirisTarihi
          )
    ORDER BY t.TipAdi, o.OdaNo;
END
GO
/****** Object:  StoredProcedure [dbo].[usp_CheckOut]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[usp_CheckOut]
    @KonaklamaId INT,
    @OdemeYontemi NVARCHAR(20),
    @OdemeTutari DECIMAL(12, 2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RezervasyonId INT;
    DECLARE @OdaId INT;
    DECLARE @ToplamTutar DECIMAL(12, 2);
    DECLARE @OdenenTutar DECIMAL(12, 2);
    DECLARE @TahsilEdilecek DECIMAL(12, 2);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @RezervasyonId = k.RezervasyonId,
            @OdaId = r.OdaId
        FROM dbo.Konaklama AS k WITH (UPDLOCK, ROWLOCK)
        JOIN dbo.Rezervasyon AS r ON r.RezervasyonId = k.RezervasyonId
        WHERE k.KonaklamaId = @KonaklamaId
          AND k.Durum = N'Aktif';

        IF @OdaId IS NULL
        BEGIN
            THROW 50030, N'Aktif konaklama kaydı bulunamadı veya check-out zaten yapılmış.', 1;
        END;

        IF @OdemeTutari IS NULL
        BEGIN
            EXEC dbo.usp_KonaklamaToplamTutar
                @KonaklamaId = @KonaklamaId,
                @ToplamTutar = @ToplamTutar OUTPUT,
                @Detay = 0;

            SELECT @OdenenTutar = ISNULL(SUM(Tutar), 0)
            FROM dbo.Odeme
            WHERE KonaklamaId = @KonaklamaId;

            SET @TahsilEdilecek = @ToplamTutar - @OdenenTutar;
        END
        ELSE
        BEGIN
            SET @TahsilEdilecek = @OdemeTutari;
        END;

        UPDATE dbo.Konaklama
        SET CheckOutZamani = SYSDATETIME(),
            Durum = N'Tamamlandi'
        WHERE KonaklamaId = @KonaklamaId;

        UPDATE dbo.Rezervasyon
        SET Durum = N'Tamamlandi'
        WHERE RezervasyonId = @RezervasyonId;

        IF @OdemeTutari IS NOT NULL OR @TahsilEdilecek > 0
        BEGIN
            INSERT INTO dbo.Odeme (KonaklamaId, Tutar, OdemeYontemi, OdemeTarihi)
            VALUES (@KonaklamaId, @TahsilEdilecek, @OdemeYontemi, SYSDATETIME());
        END;

        UPDATE dbo.Oda
        SET Durum = N'Temizlikte'
        WHERE OdaId = @OdaId;

        COMMIT TRANSACTION;

        SELECT
            @KonaklamaId AS KonaklamaId,
            @OdaId AS OdaId,
            @TahsilEdilecek AS TahsilEdilenTutar,
            @OdemeYontemi AS OdemeYontemi,
            N'Tamamlandi' AS Durum;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;
    END CATCH
END;
GO
/****** Object:  StoredProcedure [dbo].[usp_KonaklamaToplamTutar]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[usp_KonaklamaToplamTutar]
    @KonaklamaId INT,
    @ToplamTutar DECIMAL(12,2) = NULL OUTPUT,   
    @Detay       BIT = 1                        
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OdaTipiId INT, @Giris DATE, @Cikis DATE;

    SELECT @OdaTipiId = o.OdaTipiId,
           @Giris     = r.GirisTarihi,
           @Cikis     = r.CikisTarihi
    FROM dbo.Konaklama   AS k
    JOIN dbo.Rezervasyon AS r ON r.RezervasyonId = k.RezervasyonId
    JOIN dbo.Oda         AS o ON o.OdaId         = r.OdaId
    WHERE k.KonaklamaId = @KonaklamaId;

    IF @Giris IS NULL
    BEGIN
        THROW 50010, N'Konaklama kaydı bulunamadı.', 1;
    END

    DECLARE @GeceSayisi INT, @OdaTutari DECIMAL(12,2), @FiyatsizGece INT;

    SELECT @GeceSayisi   = COUNT(*),
           @OdaTutari    = SUM(GecelikFiyat),
           @FiyatsizGece = SUM(CASE WHEN GecelikFiyat IS NULL THEN 1 ELSE 0 END)
    FROM dbo.fn_GeceFiyatlari(@OdaTipiId, @Giris, @Cikis);

    IF @FiyatsizGece > 0
    BEGIN
        THROW 50011, N'Konaklama tarihlerinin bir kısmı için sezon fiyatı tanımlı değil.', 1;
    END

    DECLARE @EkHizmetTutari DECIMAL(12,2) =
        (SELECT ISNULL(SUM(h.Adet * h.UygulananBirimFiyat), 0)
         FROM dbo.KonaklamaHizmeti AS h
         WHERE h.KonaklamaId = @KonaklamaId);

    DECLARE @OdenenTutar DECIMAL(12,2) =
        (SELECT ISNULL(SUM(od.Tutar), 0)
         FROM dbo.Odeme AS od
         WHERE od.KonaklamaId = @KonaklamaId);

    SET @ToplamTutar = @OdaTutari + @EkHizmetTutari;

    IF @Detay = 1
    BEGIN
        SELECT @KonaklamaId                  AS KonaklamaId,
               @GeceSayisi                   AS GeceSayisi,
               @OdaTutari                    AS OdaTutari,
               @EkHizmetTutari               AS EkHizmetTutari,
               @ToplamTutar                  AS ToplamTutar,
               @OdenenTutar                  AS OdenenTutar,
               @ToplamTutar - @OdenenTutar   AS KalanBorc;
    END
END
GO
/****** Object:  Trigger [dbo].[trg_Konaklama_OdaDurumGuncelle]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   TRIGGER [dbo].[trg_Konaklama_OdaDurumGuncelle]
ON [dbo].[Konaklama]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;


    UPDATE o
       SET o.Durum = N'Dolu'
    FROM dbo.Oda AS o
    JOIN dbo.Rezervasyon AS r ON r.OdaId = o.OdaId
    JOIN inserted        AS i ON i.RezervasyonId = r.RezervasyonId
    LEFT JOIN deleted    AS d ON d.KonaklamaId = i.KonaklamaId
    WHERE i.Durum = N'Aktif'
      AND (d.KonaklamaId IS NULL OR d.Durum <> N'Aktif');


    UPDATE o
       SET o.Durum = N'Temizlikte'
    FROM dbo.Oda AS o
    JOIN dbo.Rezervasyon AS r ON r.OdaId = o.OdaId
    JOIN inserted        AS i ON i.RezervasyonId = r.RezervasyonId
    JOIN deleted         AS d ON d.KonaklamaId = i.KonaklamaId
    WHERE i.Durum = N'Tamamlandi'
      AND d.Durum = N'Aktif';
END
GO
ALTER TABLE [dbo].[Konaklama] ENABLE TRIGGER [trg_Konaklama_OdaDurumGuncelle]
GO
/****** Object:  Trigger [dbo].[trg_Odeme_Log]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   TRIGGER [dbo].[trg_Odeme_Log]
ON [dbo].[Odeme]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @kid INT = TRY_CAST(SESSION_CONTEXT(N'KullaniciId') AS INT);
    IF @kid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciId = @kid)
        SET @kid = NULL;

    INSERT dbo.IslemLog (KullaniciId, TabloAdi, KayitId, IslemTipi, EskiVeri, YeniVeri)
    SELECT  @kid,
            N'Odeme',
            COALESCE(i.OdemeId, d.OdemeId),
            CASE WHEN d.OdemeId IS NULL THEN N'INSERT'
                 WHEN i.OdemeId IS NULL THEN N'DELETE'
                 ELSE N'UPDATE' END,
            CASE WHEN d.OdemeId IS NULL THEN NULL
                 ELSE (SELECT d.OdemeId, d.KonaklamaId, d.Tutar, d.OdemeYontemi, d.OdemeTarihi
                       FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) END,
            CASE WHEN i.OdemeId IS NULL THEN NULL
                 ELSE (SELECT i.OdemeId, i.KonaklamaId, i.Tutar, i.OdemeYontemi, i.OdemeTarihi
                       FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) END
    FROM inserted AS i
    FULL OUTER JOIN deleted AS d ON d.OdemeId = i.OdemeId;
END
GO
ALTER TABLE [dbo].[Odeme] ENABLE TRIGGER [trg_Odeme_Log]
GO
/****** Object:  Trigger [dbo].[trg_Rezervasyon_CakismaEngelle]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   TRIGGER [dbo].[trg_Rezervasyon_CakismaEngelle]
ON [dbo].[Rezervasyon]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;


    IF NOT (UPDATE(OdaId) OR UPDATE(GirisTarihi) OR UPDATE(CikisTarihi) OR UPDATE(Durum))
        RETURN;

    DECLARE @mesaj NVARCHAR(400);


    SELECT TOP (1)
           @mesaj = CONCAT(N'Çakışan rezervasyon: ', o.OdaNo, N' numaralı oda ',
                           CONVERT(NVARCHAR(10), r.GirisTarihi, 104), N' - ',
                           CONVERT(NVARCHAR(10), r.CikisTarihi, 104),
                           N' tarihleri arasında zaten rezerve (Rezervasyon #', r.RezervasyonId, N').')
    FROM inserted AS i
    JOIN dbo.Rezervasyon AS r WITH (UPDLOCK, HOLDLOCK)
         ON  r.OdaId         = i.OdaId
         AND r.RezervasyonId <> i.RezervasyonId     
         AND r.Durum         <> N'Iptal'            
         AND r.GirisTarihi   <  i.CikisTarihi
         AND r.CikisTarihi   >  i.GirisTarihi
    JOIN dbo.Oda AS o ON o.OdaId = i.OdaId
    WHERE i.Durum <> N'Iptal';

    IF @mesaj IS NOT NULL
    BEGIN
        ROLLBACK TRANSACTION;          
        THROW 50001, @mesaj, 1;        
    END
END
GO
ALTER TABLE [dbo].[Rezervasyon] ENABLE TRIGGER [trg_Rezervasyon_CakismaEngelle]
GO
/****** Object:  Trigger [dbo].[trg_Rezervasyon_Log]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   TRIGGER [dbo].[trg_Rezervasyon_Log]
ON [dbo].[Rezervasyon]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @kid INT = TRY_CAST(SESSION_CONTEXT(N'KullaniciId') AS INT);
    IF @kid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Kullanici WHERE KullaniciId = @kid)
        SET @kid = NULL;   


    INSERT dbo.IslemLog (KullaniciId, TabloAdi, KayitId, IslemTipi, EskiVeri, YeniVeri)
    SELECT  @kid,
            N'Rezervasyon',
            COALESCE(i.RezervasyonId, d.RezervasyonId),
            CASE WHEN d.RezervasyonId IS NULL THEN N'INSERT'
                 WHEN i.RezervasyonId IS NULL THEN N'DELETE'
                 ELSE N'UPDATE' END,
            CASE WHEN d.RezervasyonId IS NULL THEN NULL
                 ELSE (SELECT d.RezervasyonId, d.MisafirId, d.OdaId, d.RezervasyonTarihi,
                              d.GirisTarihi, d.CikisTarihi, d.Durum
                       FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) END,
            CASE WHEN i.RezervasyonId IS NULL THEN NULL
                 ELSE (SELECT i.RezervasyonId, i.MisafirId, i.OdaId, i.RezervasyonTarihi,
                              i.GirisTarihi, i.CikisTarihi, i.Durum
                       FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) END
    FROM inserted AS i
    FULL OUTER JOIN deleted AS d ON d.RezervasyonId = i.RezervasyonId;
END
GO
ALTER TABLE [dbo].[Rezervasyon] ENABLE TRIGGER [trg_Rezervasyon_Log]
GO
/****** Object:  Trigger [dbo].[trg_TemizlikKaydi_OdaBos]    Script Date: 21.12.2026 18:06:35 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   TRIGGER [dbo].[trg_TemizlikKaydi_OdaBos]
ON [dbo].[TemizlikKaydi]
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE o
       SET o.Durum = N'Bos'
    FROM dbo.Oda AS o
    WHERE o.Durum = N'Temizlikte'
      AND o.OdaId IN (SELECT OdaId FROM inserted);
END
GO
ALTER TABLE [dbo].[TemizlikKaydi] ENABLE TRIGGER [trg_TemizlikKaydi_OdaBos]
GO
GO
-- ORNEK VERILER
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @Bugun DATE = CAST(SYSDATETIME() AS DATE);
DECLARE @BugunSaat DATETIME2(0) = CAST(@Bugun AS DATETIME2(0));
DECLARE @Yil INT = YEAR(@Bugun);

BEGIN TRY
BEGIN TRANSACTION;

SET IDENTITY_INSERT dbo.Kullanici ON;
INSERT INTO dbo.Kullanici (KullaniciId, Email, SifreHash, Rol) VALUES
(1, N'yonetici@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Yonetici'),
(2, N'resepsiyon@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Resepsiyon'),
(3, N'resepsiyon2@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Resepsiyon'),
(4, N'kat1@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Resepsiyon'),
(5, N'kat2@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Resepsiyon'),
(6, N'misafir1@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(7, N'misafir2@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(8, N'misafir3@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(9, N'misafir4@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(10, N'misafir5@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(11, N'misafir6@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(12, N'misafir7@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(13, N'misafir8@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(14, N'misafir9@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(15, N'misafir10@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(16, N'misafir11@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(17, N'misafir12@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(18, N'misafir13@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(19, N'misafir14@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(20, N'misafir15@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(21, N'misafir16@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(22, N'misafir17@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(23, N'misafir18@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(24, N'misafir19@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(25, N'misafir20@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(26, N'misafir21@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(27, N'misafir22@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(28, N'misafir23@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(29, N'misafir24@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(30, N'misafir25@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(31, N'misafir26@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(32, N'misafir27@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(33, N'misafir28@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(34, N'misafir29@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(35, N'misafir30@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(36, N'misafir31@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(37, N'misafir32@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(38, N'misafir33@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(39, N'misafir34@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(40, N'misafir35@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(41, N'misafir36@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(42, N'misafir37@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(43, N'misafir38@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(44, N'misafir39@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(45, N'misafir40@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(46, N'misafir41@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(47, N'misafir42@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(48, N'misafir43@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(49, N'misafir44@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(50, N'misafir45@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(51, N'misafir46@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(52, N'misafir47@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(53, N'misafir48@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(54, N'misafir49@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(55, N'misafir50@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(56, N'misafir51@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(57, N'misafir52@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(58, N'misafir53@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(59, N'misafir54@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(60, N'misafir55@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(61, N'misafir56@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(62, N'misafir57@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(63, N'misafir58@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(64, N'misafir59@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir'),
(65, N'misafir60@otel.test', N'$2a$10$R3oTjSqz0ZdIeKQKEq/6xuJDso2/nlfFyuJ/fuJubFe3YkNVePkl.', N'Misafir');
SET IDENTITY_INSERT dbo.Kullanici OFF;

-- Log kayitlarinda islemi yapan: resepsiyon@otel.test
EXEC sys.sp_set_session_context @key = N'KullaniciId', @value = 2;

SET IDENTITY_INSERT dbo.Personel ON;
INSERT INTO dbo.Personel (PersonelId, KullaniciId, Ad, Soyad, Gorev, Telefon) VALUES
(1, 1, N'Deniz', N'Aksoy', N'Otel Müdürü', N'0500 000 01 01'),
(2, 2, N'Ece', N'Tunç', N'Resepsiyonist', N'0500 000 01 02'),
(3, 3, N'Kerem', N'Uysal', N'Resepsiyonist', N'0500 000 01 03'),
(4, 4, N'Sevgi', N'Polat', N'Kat Görevlisi', N'0500 000 01 04'),
(5, 5, N'Hasan', N'Güneş', N'Kat Görevlisi', N'0500 000 01 05');
SET IDENTITY_INSERT dbo.Personel OFF;
SET IDENTITY_INSERT dbo.Misafir ON;
INSERT INTO dbo.Misafir (MisafirId, KullaniciId, Ad, Soyad, TcNo, Telefon) VALUES
(1, 6, N'Mustafa', N'Koç', '10000000001', N'0500 000 02 01'),
(2, 7, N'Elif', N'Koç', '10000000002', N'0500 000 02 02'),
(3, 8, N'Burak', N'Yılmaz', '10000000003', N'0500 000 02 03'),
(4, 9, N'Mehmet', N'Arslan', '10000000004', N'0500 000 02 04'),
(5, 10, N'Mustafa', N'Kaya', '10000000005', N'0500 000 02 05'),
(6, 11, N'Ahmet', N'Kurt', '10000000006', N'0500 000 02 06'),
(7, 12, N'Ayşe', N'Doğan', '10000000007', N'0500 000 02 07'),
(8, 13, N'Mehmet', N'Kurt', '10000000008', N'0500 000 02 08'),
(9, 14, N'Zeynep', N'Çelik', '10000000009', N'0500 000 02 09'),
(10, 15, N'Can', N'Doğan', '10000000010', N'0500 000 02 10'),
(11, 16, N'Mustafa', N'Yıldız', '10000000011', N'0500 000 02 11'),
(12, 17, N'Burak', N'Öztürk', '10000000012', N'0500 000 02 12'),
(13, 18, N'Derya', N'Arslan', '10000000013', N'0500 000 02 13'),
(14, 19, N'Ahmet', N'Aydın', '10000000014', N'0500 000 02 14'),
(15, 20, N'Merve', N'Doğan', '10000000015', N'0500 000 02 15'),
(16, 21, N'Can', N'Şahin', '10000000016', N'0500 000 02 16'),
(17, 22, N'Merve', N'Arslan', '10000000017', N'0500 000 02 17'),
(18, 23, N'Burak', N'Çelik', '10000000018', N'0500 000 02 18'),
(19, 24, N'Can', N'Öztürk', '10000000019', N'0500 000 02 19'),
(20, 25, N'Murat', N'Demir', '10000000020', N'0500 000 02 20'),
(21, 26, N'Hakan', N'Aydın', '10000000021', N'0500 000 02 21'),
(22, 27, N'Burak', N'Aydın', '10000000022', N'0500 000 02 22'),
(23, 28, N'Ayşe', N'Koç', '10000000023', N'0500 000 02 23'),
(24, 29, N'Derya', N'Kurt', '10000000024', N'0500 000 02 24'),
(25, 30, N'Mustafa', N'Kurt', '10000000025', N'0500 000 02 25'),
(26, 31, N'Ahmet', N'Yıldız', '10000000026', N'0500 000 02 26'),
(27, 32, N'Zeynep', N'Arslan', '10000000027', N'0500 000 02 27'),
(28, 33, N'Selin', N'Kaya', '10000000028', N'0500 000 02 28'),
(29, 34, N'Burak', N'Arslan', '10000000029', N'0500 000 02 29'),
(30, 35, N'Can', N'Kaya', '10000000030', N'0500 000 02 30'),
(31, 36, N'Burak', N'Kaya', '10000000031', N'0500 000 02 31'),
(32, 37, N'Mehmet', N'Yıldız', '10000000032', N'0500 000 02 32'),
(33, 38, N'Zeynep', N'Öztürk', '10000000033', N'0500 000 02 33'),
(34, 39, N'Mehmet', N'Yılmaz', '10000000034', N'0500 000 02 34'),
(35, 40, N'Ayşe', N'Şahin', '10000000035', N'0500 000 02 35'),
(36, 41, N'Burak', N'Demir', '10000000036', N'0500 000 02 36'),
(37, 42, N'Hakan', N'Doğan', '10000000037', N'0500 000 02 37'),
(38, 43, N'Mehmet', N'Çelik', '10000000038', N'0500 000 02 38'),
(39, 44, N'Ayşe', N'Demir', '10000000039', N'0500 000 02 39'),
(40, 45, N'Elif', N'Demir', '10000000040', N'0500 000 02 40'),
(41, 46, N'Zeynep', N'Yılmaz', '10000000041', N'0500 000 02 41'),
(42, 47, N'Derya', N'Kaya', '10000000042', N'0500 000 02 42'),
(43, 48, N'Can', N'Aydın', '10000000043', N'0500 000 02 43'),
(44, 49, N'Selin', N'Yılmaz', '10000000044', N'0500 000 02 44'),
(45, 50, N'Hakan', N'Kaya', '10000000045', N'0500 000 02 45'),
(46, 51, N'Fatma', N'Yılmaz', '10000000046', N'0500 000 02 46'),
(47, 52, N'Murat', N'Kaya', '10000000047', N'0500 000 02 47'),
(48, 53, N'Ahmet', N'Doğan', '10000000048', N'0500 000 02 48'),
(49, 54, N'Can', N'Yıldız', '10000000049', N'0500 000 02 49'),
(50, 55, N'Derya', N'Çelik', '10000000050', N'0500 000 02 50'),
(51, 56, N'Fatma', N'Kaya', '10000000051', N'0500 000 02 51'),
(52, 57, N'Derya', N'Aydın', '10000000052', N'0500 000 02 52'),
(53, 58, N'Merve', N'Yıldız', '10000000053', N'0500 000 02 53'),
(54, 59, N'Selin', N'Demir', '10000000054', N'0500 000 02 54'),
(55, 60, N'Zeynep', N'Kurt', '10000000055', N'0500 000 02 55'),
(56, 61, N'Fatma', N'Doğan', '10000000056', N'0500 000 02 56'),
(57, 62, N'Merve', N'Kaya', '10000000057', N'0500 000 02 57'),
(58, 63, N'Merve', N'Şahin', '10000000058', N'0500 000 02 58'),
(59, 64, N'Mustafa', N'Öztürk', '10000000059', N'0500 000 02 59'),
(60, 65, N'Ayşe', N'Yıldız', '10000000060', N'0500 000 02 60');
SET IDENTITY_INSERT dbo.Misafir OFF;
SET IDENTITY_INSERT dbo.OdaTipi ON;
INSERT INTO dbo.OdaTipi (OdaTipiId, TipAdi, Kapasite, Aciklama) VALUES
(1, N'Tek Kişilik', 1, N'Tek yataklı standart oda'),
(2, N'Çift Kişilik', 2, N'Çift kişilik yataklı oda'),
(3, N'Aile Odası', 4, N'İki yatak odalı aile odası'),
(4, N'Suit', 3, N'Oturma alanlı geniş suit');
SET IDENTITY_INSERT dbo.OdaTipi OFF;
SET IDENTITY_INSERT dbo.Oda ON;
INSERT INTO dbo.Oda (OdaId, OdaTipiId, OdaNo, Kat) VALUES
(1, 1, N'101', 1),
(2, 1, N'102', 1),
(3, 1, N'103', 1),
(4, 1, N'104', 1),
(5, 1, N'105', 1),
(6, 1, N'106', 1),
(7, 2, N'201', 2),
(8, 2, N'202', 2),
(9, 2, N'203', 2),
(10, 2, N'204', 2),
(11, 2, N'205', 2),
(12, 2, N'206', 2),
(13, 3, N'301', 3),
(14, 3, N'302', 3),
(15, 3, N'303', 3),
(16, 3, N'304', 3),
(17, 3, N'305', 3),
(18, 3, N'306', 3),
(19, 4, N'401', 4),
(20, 4, N'402', 4),
(21, 4, N'403', 4),
(22, 4, N'404', 4),
(23, 4, N'405', 4),
(24, 4, N'406', 4);
SET IDENTITY_INSERT dbo.Oda OFF;

-- 3 yil x 4 donem x 4 oda tipi = 48 sezon fiyati
INSERT INTO dbo.SezonFiyati (OdaTipiId, BaslangicTarihi, BitisTarihi, GecelikFiyat)
SELECT t.OdaTipiId,
       DATEFROMPARTS(@Yil + y.Fark, d.BasAy, d.BasGun),
       DATEFROMPARTS(@Yil + y.Fark, d.BitAy, d.BitGun),
       CAST(t.Taban * d.Carpan * y.Zam AS DECIMAL(10, 2))
FROM (VALUES (1, 1500), (2, 2200), (3, 3200), (4, 4800)) AS t (OdaTipiId, Taban)
CROSS JOIN (VALUES (1, 1, 3, 31, 1.00), (4, 1, 5, 31, 1.25), (6, 1, 9, 15, 1.80), (9, 16, 12, 31, 1.10)) AS d (BasAy, BasGun, BitAy, BitGun, Carpan)
CROSS JOIN (VALUES (-1, 0.80), (0, 1.00), (1, 1.20)) AS y (Fark, Zam);

SET IDENTITY_INSERT dbo.EkHizmet ON;
INSERT INTO dbo.EkHizmet (EkHizmetId, HizmetAdi, BirimFiyat) VALUES
(1, N'Oda Servisi', 250),
(2, N'Minibar', 180),
(3, N'Çamaşırhane', 220),
(4, N'Spa ve Masaj', 1200),
(5, N'Havaalanı Transferi', 900),
(6, N'Akşam Yemeği', 650),
(7, N'Otopark', 150),
(8, N'Geç Çıkış', 500);
SET IDENTITY_INSERT dbo.EkHizmet OFF;
SET IDENTITY_INSERT dbo.Rezervasyon ON;
INSERT INTO dbo.Rezervasyon (RezervasyonId, MisafirId, OdaId, RezervasyonTarihi, GirisTarihi, CikisTarihi, Durum) VALUES
(1, 42, 14, DATEADD(HOUR, 12, DATEADD(DAY, -189, @BugunSaat)), DATEADD(DAY, -186, @Bugun), DATEADD(DAY, -179, @Bugun), N'Tamamlandi'),
(2, 36, 11, DATEADD(HOUR, 12, DATEADD(DAY, -210, @BugunSaat)), DATEADD(DAY, -183, @Bugun), DATEADD(DAY, -176, @Bugun), N'Tamamlandi'),
(3, 15, 5, DATEADD(HOUR, 12, DATEADD(DAY, -195, @BugunSaat)), DATEADD(DAY, -182, @Bugun), DATEADD(DAY, -179, @Bugun), N'Tamamlandi'),
(4, 3, 17, DATEADD(HOUR, 12, DATEADD(DAY, -199, @BugunSaat)), DATEADD(DAY, -182, @Bugun), DATEADD(DAY, -178, @Bugun), N'Tamamlandi'),
(5, 35, 10, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -180, @Bugun), DATEADD(DAY, -178, @Bugun), N'Tamamlandi'),
(6, 12, 21, DATEADD(HOUR, 12, DATEADD(DAY, -203, @BugunSaat)), DATEADD(DAY, -180, @Bugun), DATEADD(DAY, -177, @Bugun), N'Tamamlandi'),
(7, 47, 6, DATEADD(HOUR, 12, DATEADD(DAY, -201, @BugunSaat)), DATEADD(DAY, -179, @Bugun), DATEADD(DAY, -178, @Bugun), N'Tamamlandi'),
(8, 38, 9, DATEADD(HOUR, 12, DATEADD(DAY, -209, @BugunSaat)), DATEADD(DAY, -179, @Bugun), DATEADD(DAY, -175, @Bugun), N'Tamamlandi'),
(9, 6, 13, DATEADD(HOUR, 12, DATEADD(DAY, -183, @BugunSaat)), DATEADD(DAY, -179, @Bugun), DATEADD(DAY, -176, @Bugun), N'Tamamlandi'),
(10, 7, 23, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -179, @Bugun), DATEADD(DAY, -176, @Bugun), N'Tamamlandi'),
(11, 39, 3, DATEADD(HOUR, 12, DATEADD(DAY, -192, @BugunSaat)), DATEADD(DAY, -178, @Bugun), DATEADD(DAY, -175, @Bugun), N'Tamamlandi'),
(12, 54, 6, DATEADD(HOUR, 12, DATEADD(DAY, -193, @BugunSaat)), DATEADD(DAY, -178, @Bugun), DATEADD(DAY, -175, @Bugun), N'Tamamlandi'),
(13, 21, 10, DATEADD(HOUR, 12, DATEADD(DAY, -201, @BugunSaat)), DATEADD(DAY, -178, @Bugun), DATEADD(DAY, -174, @Bugun), N'Tamamlandi'),
(14, 20, 12, DATEADD(HOUR, 12, DATEADD(DAY, -189, @BugunSaat)), DATEADD(DAY, -178, @Bugun), DATEADD(DAY, -176, @Bugun), N'Tamamlandi'),
(15, 13, 22, DATEADD(HOUR, 12, DATEADD(DAY, -196, @BugunSaat)), DATEADD(DAY, -178, @Bugun), DATEADD(DAY, -174, @Bugun), N'Tamamlandi'),
(16, 23, 24, DATEADD(HOUR, 12, DATEADD(DAY, -179, @BugunSaat)), DATEADD(DAY, -178, @Bugun), DATEADD(DAY, -176, @Bugun), N'Tamamlandi'),
(17, 10, 5, DATEADD(HOUR, 12, DATEADD(DAY, -180, @BugunSaat)), DATEADD(DAY, -177, @Bugun), DATEADD(DAY, -170, @Bugun), N'Tamamlandi'),
(18, 32, 14, DATEADD(HOUR, 12, DATEADD(DAY, -192, @BugunSaat)), DATEADD(DAY, -177, @Bugun), DATEADD(DAY, -170, @Bugun), N'Tamamlandi'),
(19, 34, 16, DATEADD(HOUR, 12, DATEADD(DAY, -204, @BugunSaat)), DATEADD(DAY, -177, @Bugun), DATEADD(DAY, -176, @Bugun), N'Tamamlandi'),
(20, 28, 19, DATEADD(HOUR, 12, DATEADD(DAY, -193, @BugunSaat)), DATEADD(DAY, -177, @Bugun), DATEADD(DAY, -170, @Bugun), N'Tamamlandi'),
(21, 26, 1, DATEADD(HOUR, 12, DATEADD(DAY, -192, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -171, @Bugun), N'Iptal'),
(22, 46, 2, DATEADD(HOUR, 12, DATEADD(DAY, -187, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -173, @Bugun), N'Tamamlandi'),
(23, 47, 7, DATEADD(HOUR, 12, DATEADD(DAY, -205, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(24, 60, 11, DATEADD(HOUR, 12, DATEADD(DAY, -205, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -175, @Bugun), N'Tamamlandi'),
(25, 50, 15, DATEADD(HOUR, 12, DATEADD(DAY, -193, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -174, @Bugun), N'Tamamlandi'),
(26, 19, 18, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -171, @Bugun), N'Tamamlandi'),
(27, 8, 21, DATEADD(HOUR, 12, DATEADD(DAY, -206, @BugunSaat)), DATEADD(DAY, -176, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(28, 24, 9, DATEADD(HOUR, 12, DATEADD(DAY, -189, @BugunSaat)), DATEADD(DAY, -175, @Bugun), DATEADD(DAY, -173, @Bugun), N'Tamamlandi'),
(29, 40, 12, DATEADD(HOUR, 12, DATEADD(DAY, -184, @BugunSaat)), DATEADD(DAY, -175, @Bugun), DATEADD(DAY, -172, @Bugun), N'Tamamlandi'),
(30, 4, 16, DATEADD(HOUR, 12, DATEADD(DAY, -183, @BugunSaat)), DATEADD(DAY, -175, @Bugun), DATEADD(DAY, -173, @Bugun), N'Tamamlandi'),
(31, 6, 15, DATEADD(HOUR, 12, DATEADD(DAY, -180, @BugunSaat)), DATEADD(DAY, -174, @Bugun), DATEADD(DAY, -171, @Bugun), N'Tamamlandi'),
(32, 38, 20, DATEADD(HOUR, 12, DATEADD(DAY, -183, @BugunSaat)), DATEADD(DAY, -174, @Bugun), DATEADD(DAY, -169, @Bugun), N'Iptal'),
(33, 25, 24, DATEADD(HOUR, 12, DATEADD(DAY, -203, @BugunSaat)), DATEADD(DAY, -174, @Bugun), DATEADD(DAY, -173, @Bugun), N'Tamamlandi'),
(34, 1, 17, DATEADD(HOUR, 12, DATEADD(DAY, -202, @BugunSaat)), DATEADD(DAY, -173, @Bugun), DATEADD(DAY, -168, @Bugun), N'Tamamlandi'),
(35, 7, 23, DATEADD(HOUR, 12, DATEADD(DAY, -196, @BugunSaat)), DATEADD(DAY, -173, @Bugun), DATEADD(DAY, -170, @Bugun), N'Tamamlandi'),
(36, 52, 3, DATEADD(HOUR, 12, DATEADD(DAY, -184, @BugunSaat)), DATEADD(DAY, -172, @Bugun), DATEADD(DAY, -168, @Bugun), N'Iptal'),
(37, 48, 4, DATEADD(HOUR, 12, DATEADD(DAY, -177, @BugunSaat)), DATEADD(DAY, -172, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(38, 29, 8, DATEADD(HOUR, 12, DATEADD(DAY, -202, @BugunSaat)), DATEADD(DAY, -172, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(39, 39, 9, DATEADD(HOUR, 12, DATEADD(DAY, -182, @BugunSaat)), DATEADD(DAY, -172, @Bugun), DATEADD(DAY, -165, @Bugun), N'Tamamlandi'),
(40, 51, 6, DATEADD(HOUR, 12, DATEADD(DAY, -182, @BugunSaat)), DATEADD(DAY, -171, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(41, 56, 11, DATEADD(HOUR, 12, DATEADD(DAY, -200, @BugunSaat)), DATEADD(DAY, -171, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(42, 32, 10, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -170, @Bugun), DATEADD(DAY, -169, @Bugun), N'Tamamlandi'),
(43, 10, 1, DATEADD(HOUR, 12, DATEADD(DAY, -172, @BugunSaat)), DATEADD(DAY, -169, @Bugun), DATEADD(DAY, -166, @Bugun), N'Iptal'),
(44, 50, 5, DATEADD(HOUR, 12, DATEADD(DAY, -185, @BugunSaat)), DATEADD(DAY, -169, @Bugun), DATEADD(DAY, -165, @Bugun), N'Tamamlandi'),
(45, 40, 6, DATEADD(HOUR, 12, DATEADD(DAY, -193, @BugunSaat)), DATEADD(DAY, -169, @Bugun), DATEADD(DAY, -168, @Bugun), N'Tamamlandi'),
(46, 26, 16, DATEADD(HOUR, 12, DATEADD(DAY, -192, @BugunSaat)), DATEADD(DAY, -169, @Bugun), DATEADD(DAY, -165, @Bugun), N'Tamamlandi'),
(47, 20, 6, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -168, @Bugun), DATEADD(DAY, -164, @Bugun), N'Iptal'),
(48, 8, 7, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -168, @Bugun), DATEADD(DAY, -165, @Bugun), N'Iptal'),
(49, 27, 13, DATEADD(HOUR, 12, DATEADD(DAY, -181, @BugunSaat)), DATEADD(DAY, -168, @Bugun), DATEADD(DAY, -167, @Bugun), N'Tamamlandi'),
(50, 25, 19, DATEADD(HOUR, 12, DATEADD(DAY, -176, @BugunSaat)), DATEADD(DAY, -168, @Bugun), DATEADD(DAY, -166, @Bugun), N'Tamamlandi'),
(51, 24, 21, DATEADD(HOUR, 12, DATEADD(DAY, -169, @BugunSaat)), DATEADD(DAY, -168, @Bugun), DATEADD(DAY, -163, @Bugun), N'Tamamlandi'),
(52, 37, 15, DATEADD(HOUR, 12, DATEADD(DAY, -185, @BugunSaat)), DATEADD(DAY, -167, @Bugun), DATEADD(DAY, -165, @Bugun), N'Tamamlandi'),
(53, 19, 22, DATEADD(HOUR, 12, DATEADD(DAY, -168, @BugunSaat)), DATEADD(DAY, -167, @Bugun), DATEADD(DAY, -165, @Bugun), N'Tamamlandi'),
(54, 56, 12, DATEADD(HOUR, 12, DATEADD(DAY, -192, @BugunSaat)), DATEADD(DAY, -166, @Bugun), DATEADD(DAY, -165, @Bugun), N'Tamamlandi'),
(55, 38, 13, DATEADD(HOUR, 12, DATEADD(DAY, -175, @BugunSaat)), DATEADD(DAY, -166, @Bugun), DATEADD(DAY, -159, @Bugun), N'Tamamlandi'),
(56, 14, 14, DATEADD(HOUR, 12, DATEADD(DAY, -175, @BugunSaat)), DATEADD(DAY, -166, @Bugun), DATEADD(DAY, -162, @Bugun), N'Tamamlandi'),
(57, 2, 20, DATEADD(HOUR, 12, DATEADD(DAY, -172, @BugunSaat)), DATEADD(DAY, -166, @Bugun), DATEADD(DAY, -163, @Bugun), N'Tamamlandi'),
(58, 25, 24, DATEADD(HOUR, 12, DATEADD(DAY, -180, @BugunSaat)), DATEADD(DAY, -166, @Bugun), DATEADD(DAY, -159, @Bugun), N'Tamamlandi'),
(59, 60, 2, DATEADD(HOUR, 12, DATEADD(DAY, -177, @BugunSaat)), DATEADD(DAY, -165, @Bugun), DATEADD(DAY, -163, @Bugun), N'Tamamlandi'),
(60, 41, 3, DATEADD(HOUR, 12, DATEADD(DAY, -182, @BugunSaat)), DATEADD(DAY, -165, @Bugun), DATEADD(DAY, -160, @Bugun), N'Tamamlandi'),
(61, 49, 4, DATEADD(HOUR, 12, DATEADD(DAY, -166, @BugunSaat)), DATEADD(DAY, -165, @Bugun), DATEADD(DAY, -161, @Bugun), N'Tamamlandi'),
(62, 21, 19, DATEADD(HOUR, 12, DATEADD(DAY, -181, @BugunSaat)), DATEADD(DAY, -165, @Bugun), DATEADD(DAY, -162, @Bugun), N'Tamamlandi'),
(63, 5, 5, DATEADD(HOUR, 12, DATEADD(DAY, -167, @BugunSaat)), DATEADD(DAY, -164, @Bugun), DATEADD(DAY, -160, @Bugun), N'Tamamlandi'),
(64, 51, 8, DATEADD(HOUR, 12, DATEADD(DAY, -189, @BugunSaat)), DATEADD(DAY, -164, @Bugun), DATEADD(DAY, -162, @Bugun), N'Tamamlandi'),
(65, 42, 11, DATEADD(HOUR, 12, DATEADD(DAY, -194, @BugunSaat)), DATEADD(DAY, -164, @Bugun), DATEADD(DAY, -161, @Bugun), N'Iptal'),
(66, 57, 7, DATEADD(HOUR, 12, DATEADD(DAY, -193, @BugunSaat)), DATEADD(DAY, -163, @Bugun), DATEADD(DAY, -159, @Bugun), N'Tamamlandi'),
(67, 30, 10, DATEADD(HOUR, 12, DATEADD(DAY, -179, @BugunSaat)), DATEADD(DAY, -163, @Bugun), DATEADD(DAY, -159, @Bugun), N'Tamamlandi'),
(68, 15, 15, DATEADD(HOUR, 12, DATEADD(DAY, -189, @BugunSaat)), DATEADD(DAY, -163, @Bugun), DATEADD(DAY, -160, @Bugun), N'Tamamlandi'),
(69, 43, 16, DATEADD(HOUR, 12, DATEADD(DAY, -172, @BugunSaat)), DATEADD(DAY, -163, @Bugun), DATEADD(DAY, -161, @Bugun), N'Tamamlandi'),
(70, 9, 18, DATEADD(HOUR, 12, DATEADD(DAY, -169, @BugunSaat)), DATEADD(DAY, -163, @Bugun), DATEADD(DAY, -160, @Bugun), N'Tamamlandi'),
(71, 26, 22, DATEADD(HOUR, 12, DATEADD(DAY, -187, @BugunSaat)), DATEADD(DAY, -163, @Bugun), DATEADD(DAY, -160, @Bugun), N'Tamamlandi'),
(72, 24, 12, DATEADD(HOUR, 12, DATEADD(DAY, -167, @BugunSaat)), DATEADD(DAY, -162, @Bugun), DATEADD(DAY, -159, @Bugun), N'Tamamlandi'),
(73, 29, 20, DATEADD(HOUR, 12, DATEADD(DAY, -164, @BugunSaat)), DATEADD(DAY, -162, @Bugun), DATEADD(DAY, -160, @Bugun), N'Tamamlandi'),
(74, 40, 23, DATEADD(HOUR, 12, DATEADD(DAY, -175, @BugunSaat)), DATEADD(DAY, -162, @Bugun), DATEADD(DAY, -159, @Bugun), N'Tamamlandi'),
(75, 1, 11, DATEADD(HOUR, 12, DATEADD(DAY, -171, @BugunSaat)), DATEADD(DAY, -161, @Bugun), DATEADD(DAY, -158, @Bugun), N'Tamamlandi'),
(76, 44, 17, DATEADD(HOUR, 12, DATEADD(DAY, -162, @BugunSaat)), DATEADD(DAY, -161, @Bugun), DATEADD(DAY, -158, @Bugun), N'Tamamlandi'),
(77, 8, 1, DATEADD(HOUR, 12, DATEADD(DAY, -166, @BugunSaat)), DATEADD(DAY, -160, @Bugun), DATEADD(DAY, -158, @Bugun), N'Tamamlandi'),
(78, 21, 21, DATEADD(HOUR, 12, DATEADD(DAY, -190, @BugunSaat)), DATEADD(DAY, -160, @Bugun), DATEADD(DAY, -157, @Bugun), N'Tamamlandi'),
(79, 16, 4, DATEADD(HOUR, 12, DATEADD(DAY, -167, @BugunSaat)), DATEADD(DAY, -159, @Bugun), DATEADD(DAY, -157, @Bugun), N'Tamamlandi'),
(80, 46, 6, DATEADD(HOUR, 12, DATEADD(DAY, -172, @BugunSaat)), DATEADD(DAY, -159, @Bugun), DATEADD(DAY, -156, @Bugun), N'Tamamlandi'),
(81, 43, 9, DATEADD(HOUR, 12, DATEADD(DAY, -172, @BugunSaat)), DATEADD(DAY, -159, @Bugun), DATEADD(DAY, -152, @Bugun), N'Tamamlandi'),
(82, 50, 10, DATEADD(HOUR, 12, DATEADD(DAY, -165, @BugunSaat)), DATEADD(DAY, -159, @Bugun), DATEADD(DAY, -157, @Bugun), N'Tamamlandi'),
(83, 25, 18, DATEADD(HOUR, 12, DATEADD(DAY, -169, @BugunSaat)), DATEADD(DAY, -159, @Bugun), DATEADD(DAY, -157, @Bugun), N'Tamamlandi'),
(84, 4, 14, DATEADD(HOUR, 12, DATEADD(DAY, -163, @BugunSaat)), DATEADD(DAY, -158, @Bugun), DATEADD(DAY, -156, @Bugun), N'Tamamlandi'),
(85, 50, 10, DATEADD(HOUR, 12, DATEADD(DAY, -160, @BugunSaat)), DATEADD(DAY, -157, @Bugun), DATEADD(DAY, -154, @Bugun), N'Tamamlandi'),
(86, 35, 11, DATEADD(HOUR, 12, DATEADD(DAY, -181, @BugunSaat)), DATEADD(DAY, -157, @Bugun), DATEADD(DAY, -153, @Bugun), N'Tamamlandi'),
(87, 47, 12, DATEADD(HOUR, 12, DATEADD(DAY, -181, @BugunSaat)), DATEADD(DAY, -157, @Bugun), DATEADD(DAY, -155, @Bugun), N'Tamamlandi'),
(88, 36, 21, DATEADD(HOUR, 12, DATEADD(DAY, -176, @BugunSaat)), DATEADD(DAY, -157, @Bugun), DATEADD(DAY, -150, @Bugun), N'Tamamlandi'),
(89, 18, 3, DATEADD(HOUR, 12, DATEADD(DAY, -183, @BugunSaat)), DATEADD(DAY, -156, @Bugun), DATEADD(DAY, -153, @Bugun), N'Tamamlandi'),
(90, 20, 7, DATEADD(HOUR, 12, DATEADD(DAY, -158, @BugunSaat)), DATEADD(DAY, -156, @Bugun), DATEADD(DAY, -151, @Bugun), N'Tamamlandi'),
(91, 38, 16, DATEADD(HOUR, 12, DATEADD(DAY, -169, @BugunSaat)), DATEADD(DAY, -156, @Bugun), DATEADD(DAY, -153, @Bugun), N'Tamamlandi'),
(92, 11, 19, DATEADD(HOUR, 12, DATEADD(DAY, -161, @BugunSaat)), DATEADD(DAY, -156, @Bugun), DATEADD(DAY, -153, @Bugun), N'Tamamlandi'),
(93, 49, 20, DATEADD(HOUR, 12, DATEADD(DAY, -162, @BugunSaat)), DATEADD(DAY, -156, @Bugun), DATEADD(DAY, -153, @Bugun), N'Tamamlandi'),
(94, 42, 23, DATEADD(HOUR, 12, DATEADD(DAY, -173, @BugunSaat)), DATEADD(DAY, -156, @Bugun), DATEADD(DAY, -152, @Bugun), N'Tamamlandi'),
(95, 30, 2, DATEADD(HOUR, 12, DATEADD(DAY, -180, @BugunSaat)), DATEADD(DAY, -155, @Bugun), DATEADD(DAY, -150, @Bugun), N'Tamamlandi'),
(96, 9, 5, DATEADD(HOUR, 12, DATEADD(DAY, -173, @BugunSaat)), DATEADD(DAY, -155, @Bugun), DATEADD(DAY, -154, @Bugun), N'Tamamlandi'),
(97, 31, 8, DATEADD(HOUR, 12, DATEADD(DAY, -160, @BugunSaat)), DATEADD(DAY, -154, @Bugun), DATEADD(DAY, -152, @Bugun), N'Tamamlandi'),
(98, 21, 15, DATEADD(HOUR, 12, DATEADD(DAY, -178, @BugunSaat)), DATEADD(DAY, -154, @Bugun), DATEADD(DAY, -152, @Bugun), N'Tamamlandi'),
(99, 27, 17, DATEADD(HOUR, 12, DATEADD(DAY, -167, @BugunSaat)), DATEADD(DAY, -154, @Bugun), DATEADD(DAY, -149, @Bugun), N'Tamamlandi'),
(100, 52, 22, DATEADD(HOUR, 12, DATEADD(DAY, -157, @BugunSaat)), DATEADD(DAY, -154, @Bugun), DATEADD(DAY, -149, @Bugun), N'Tamamlandi'),
(101, 56, 24, DATEADD(HOUR, 12, DATEADD(DAY, -177, @BugunSaat)), DATEADD(DAY, -154, @Bugun), DATEADD(DAY, -151, @Bugun), N'Tamamlandi'),
(102, 35, 1, DATEADD(HOUR, 12, DATEADD(DAY, -178, @BugunSaat)), DATEADD(DAY, -153, @Bugun), DATEADD(DAY, -148, @Bugun), N'Tamamlandi'),
(103, 25, 14, DATEADD(HOUR, 12, DATEADD(DAY, -156, @BugunSaat)), DATEADD(DAY, -153, @Bugun), DATEADD(DAY, -150, @Bugun), N'Tamamlandi'),
(104, 12, 13, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -152, @Bugun), DATEADD(DAY, -150, @Bugun), N'Tamamlandi'),
(105, 28, 20, DATEADD(HOUR, 12, DATEADD(DAY, -157, @BugunSaat)), DATEADD(DAY, -152, @Bugun), DATEADD(DAY, -150, @Bugun), N'Tamamlandi'),
(106, 19, 10, DATEADD(HOUR, 12, DATEADD(DAY, -168, @BugunSaat)), DATEADD(DAY, -151, @Bugun), DATEADD(DAY, -144, @Bugun), N'Tamamlandi'),
(107, 22, 18, DATEADD(HOUR, 12, DATEADD(DAY, -166, @BugunSaat)), DATEADD(DAY, -151, @Bugun), DATEADD(DAY, -146, @Bugun), N'Iptal'),
(108, 11, 19, DATEADD(HOUR, 12, DATEADD(DAY, -174, @BugunSaat)), DATEADD(DAY, -151, @Bugun), DATEADD(DAY, -148, @Bugun), N'Tamamlandi'),
(109, 36, 8, DATEADD(HOUR, 12, DATEADD(DAY, -168, @BugunSaat)), DATEADD(DAY, -150, @Bugun), DATEADD(DAY, -143, @Bugun), N'Tamamlandi'),
(110, 4, 11, DATEADD(HOUR, 12, DATEADD(DAY, -174, @BugunSaat)), DATEADD(DAY, -150, @Bugun), DATEADD(DAY, -143, @Bugun), N'Tamamlandi'),
(111, 17, 12, DATEADD(HOUR, 12, DATEADD(DAY, -161, @BugunSaat)), DATEADD(DAY, -150, @Bugun), DATEADD(DAY, -148, @Bugun), N'Tamamlandi'),
(112, 54, 24, DATEADD(HOUR, 12, DATEADD(DAY, -173, @BugunSaat)), DATEADD(DAY, -150, @Bugun), DATEADD(DAY, -143, @Bugun), N'Tamamlandi'),
(113, 28, 4, DATEADD(HOUR, 12, DATEADD(DAY, -152, @BugunSaat)), DATEADD(DAY, -149, @Bugun), DATEADD(DAY, -148, @Bugun), N'Iptal'),
(114, 1, 6, DATEADD(HOUR, 12, DATEADD(DAY, -156, @BugunSaat)), DATEADD(DAY, -149, @Bugun), DATEADD(DAY, -148, @Bugun), N'Tamamlandi'),
(115, 58, 9, DATEADD(HOUR, 12, DATEADD(DAY, -167, @BugunSaat)), DATEADD(DAY, -149, @Bugun), DATEADD(DAY, -147, @Bugun), N'Tamamlandi'),
(116, 18, 15, DATEADD(HOUR, 12, DATEADD(DAY, -179, @BugunSaat)), DATEADD(DAY, -149, @Bugun), DATEADD(DAY, -148, @Bugun), N'Tamamlandi'),
(117, 3, 22, DATEADD(HOUR, 12, DATEADD(DAY, -164, @BugunSaat)), DATEADD(DAY, -149, @Bugun), DATEADD(DAY, -147, @Bugun), N'Tamamlandi'),
(118, 37, 1, DATEADD(HOUR, 12, DATEADD(DAY, -171, @BugunSaat)), DATEADD(DAY, -148, @Bugun), DATEADD(DAY, -146, @Bugun), N'Tamamlandi'),
(119, 38, 4, DATEADD(HOUR, 12, DATEADD(DAY, -168, @BugunSaat)), DATEADD(DAY, -148, @Bugun), DATEADD(DAY, -146, @Bugun), N'Tamamlandi'),
(120, 48, 6, DATEADD(HOUR, 12, DATEADD(DAY, -149, @BugunSaat)), DATEADD(DAY, -148, @Bugun), DATEADD(DAY, -146, @Bugun), N'Tamamlandi'),
(121, 32, 7, DATEADD(HOUR, 12, DATEADD(DAY, -164, @BugunSaat)), DATEADD(DAY, -148, @Bugun), DATEADD(DAY, -145, @Bugun), N'Tamamlandi'),
(122, 33, 13, DATEADD(HOUR, 12, DATEADD(DAY, -154, @BugunSaat)), DATEADD(DAY, -148, @Bugun), DATEADD(DAY, -141, @Bugun), N'Tamamlandi'),
(123, 50, 16, DATEADD(HOUR, 12, DATEADD(DAY, -157, @BugunSaat)), DATEADD(DAY, -148, @Bugun), DATEADD(DAY, -146, @Bugun), N'Tamamlandi'),
(124, 35, 17, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -147, @Bugun), DATEADD(DAY, -140, @Bugun), N'Tamamlandi'),
(125, 9, 22, DATEADD(HOUR, 12, DATEADD(DAY, -160, @BugunSaat)), DATEADD(DAY, -147, @Bugun), DATEADD(DAY, -142, @Bugun), N'Tamamlandi'),
(126, 50, 5, DATEADD(HOUR, 12, DATEADD(DAY, -149, @BugunSaat)), DATEADD(DAY, -146, @Bugun), DATEADD(DAY, -142, @Bugun), N'Tamamlandi'),
(127, 30, 9, DATEADD(HOUR, 12, DATEADD(DAY, -170, @BugunSaat)), DATEADD(DAY, -146, @Bugun), DATEADD(DAY, -142, @Bugun), N'Tamamlandi'),
(128, 48, 20, DATEADD(HOUR, 12, DATEADD(DAY, -171, @BugunSaat)), DATEADD(DAY, -146, @Bugun), DATEADD(DAY, -143, @Bugun), N'Tamamlandi'),
(129, 17, 21, DATEADD(HOUR, 12, DATEADD(DAY, -168, @BugunSaat)), DATEADD(DAY, -146, @Bugun), DATEADD(DAY, -142, @Bugun), N'Tamamlandi'),
(130, 42, 2, DATEADD(HOUR, 12, DATEADD(DAY, -151, @BugunSaat)), DATEADD(DAY, -145, @Bugun), DATEADD(DAY, -144, @Bugun), N'Tamamlandi'),
(131, 13, 3, DATEADD(HOUR, 12, DATEADD(DAY, -166, @BugunSaat)), DATEADD(DAY, -145, @Bugun), DATEADD(DAY, -142, @Bugun), N'Tamamlandi'),
(132, 21, 12, DATEADD(HOUR, 12, DATEADD(DAY, -146, @BugunSaat)), DATEADD(DAY, -145, @Bugun), DATEADD(DAY, -138, @Bugun), N'Tamamlandi'),
(133, 56, 19, DATEADD(HOUR, 12, DATEADD(DAY, -167, @BugunSaat)), DATEADD(DAY, -145, @Bugun), DATEADD(DAY, -143, @Bugun), N'Tamamlandi'),
(134, 14, 23, DATEADD(HOUR, 12, DATEADD(DAY, -173, @BugunSaat)), DATEADD(DAY, -145, @Bugun), DATEADD(DAY, -144, @Bugun), N'Tamamlandi'),
(135, 53, 2, DATEADD(HOUR, 12, DATEADD(DAY, -157, @BugunSaat)), DATEADD(DAY, -144, @Bugun), DATEADD(DAY, -141, @Bugun), N'Tamamlandi'),
(136, 60, 18, DATEADD(HOUR, 12, DATEADD(DAY, -170, @BugunSaat)), DATEADD(DAY, -144, @Bugun), DATEADD(DAY, -140, @Bugun), N'Tamamlandi'),
(137, 18, 4, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -143, @Bugun), DATEADD(DAY, -139, @Bugun), N'Tamamlandi'),
(138, 12, 6, DATEADD(HOUR, 12, DATEADD(DAY, -155, @BugunSaat)), DATEADD(DAY, -143, @Bugun), DATEADD(DAY, -140, @Bugun), N'Tamamlandi'),
(139, 26, 7, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -143, @Bugun), DATEADD(DAY, -139, @Bugun), N'Tamamlandi'),
(140, 8, 14, DATEADD(HOUR, 12, DATEADD(DAY, -173, @BugunSaat)), DATEADD(DAY, -143, @Bugun), DATEADD(DAY, -136, @Bugun), N'Tamamlandi'),
(141, 51, 15, DATEADD(HOUR, 12, DATEADD(DAY, -154, @BugunSaat)), DATEADD(DAY, -143, @Bugun), DATEADD(DAY, -140, @Bugun), N'Tamamlandi'),
(142, 4, 1, DATEADD(HOUR, 12, DATEADD(DAY, -169, @BugunSaat)), DATEADD(DAY, -142, @Bugun), DATEADD(DAY, -140, @Bugun), N'Tamamlandi'),
(143, 15, 24, DATEADD(HOUR, 12, DATEADD(DAY, -169, @BugunSaat)), DATEADD(DAY, -142, @Bugun), DATEADD(DAY, -139, @Bugun), N'Tamamlandi'),
(144, 49, 5, DATEADD(HOUR, 12, DATEADD(DAY, -149, @BugunSaat)), DATEADD(DAY, -141, @Bugun), DATEADD(DAY, -136, @Bugun), N'Tamamlandi'),
(145, 43, 23, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -141, @Bugun), DATEADD(DAY, -138, @Bugun), N'Iptal'),
(146, 30, 2, DATEADD(HOUR, 12, DATEADD(DAY, -163, @BugunSaat)), DATEADD(DAY, -140, @Bugun), DATEADD(DAY, -138, @Bugun), N'Tamamlandi'),
(147, 45, 13, DATEADD(HOUR, 12, DATEADD(DAY, -143, @BugunSaat)), DATEADD(DAY, -140, @Bugun), DATEADD(DAY, -138, @Bugun), N'Tamamlandi'),
(148, 51, 21, DATEADD(HOUR, 12, DATEADD(DAY, -161, @BugunSaat)), DATEADD(DAY, -140, @Bugun), DATEADD(DAY, -135, @Bugun), N'Tamamlandi'),
(149, 10, 10, DATEADD(HOUR, 12, DATEADD(DAY, -156, @BugunSaat)), DATEADD(DAY, -139, @Bugun), DATEADD(DAY, -134, @Bugun), N'Tamamlandi'),
(150, 57, 16, DATEADD(HOUR, 12, DATEADD(DAY, -163, @BugunSaat)), DATEADD(DAY, -139, @Bugun), DATEADD(DAY, -138, @Bugun), N'Tamamlandi'),
(151, 48, 17, DATEADD(HOUR, 12, DATEADD(DAY, -146, @BugunSaat)), DATEADD(DAY, -139, @Bugun), DATEADD(DAY, -138, @Bugun), N'Tamamlandi'),
(152, 36, 22, DATEADD(HOUR, 12, DATEADD(DAY, -152, @BugunSaat)), DATEADD(DAY, -139, @Bugun), DATEADD(DAY, -135, @Bugun), N'Tamamlandi'),
(153, 55, 24, DATEADD(HOUR, 12, DATEADD(DAY, -162, @BugunSaat)), DATEADD(DAY, -139, @Bugun), DATEADD(DAY, -136, @Bugun), N'Tamamlandi'),
(154, 32, 3, DATEADD(HOUR, 12, DATEADD(DAY, -142, @BugunSaat)), DATEADD(DAY, -138, @Bugun), DATEADD(DAY, -135, @Bugun), N'Tamamlandi'),
(155, 3, 9, DATEADD(HOUR, 12, DATEADD(DAY, -146, @BugunSaat)), DATEADD(DAY, -138, @Bugun), DATEADD(DAY, -134, @Bugun), N'Tamamlandi'),
(156, 20, 12, DATEADD(HOUR, 12, DATEADD(DAY, -140, @BugunSaat)), DATEADD(DAY, -138, @Bugun), DATEADD(DAY, -134, @Bugun), N'Tamamlandi'),
(157, 1, 18, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -138, @Bugun), DATEADD(DAY, -135, @Bugun), N'Tamamlandi'),
(158, 60, 1, DATEADD(HOUR, 12, DATEADD(DAY, -166, @BugunSaat)), DATEADD(DAY, -137, @Bugun), DATEADD(DAY, -136, @Bugun), N'Tamamlandi'),
(159, 54, 4, DATEADD(HOUR, 12, DATEADD(DAY, -165, @BugunSaat)), DATEADD(DAY, -137, @Bugun), DATEADD(DAY, -134, @Bugun), N'Tamamlandi'),
(160, 42, 16, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -137, @Bugun), DATEADD(DAY, -130, @Bugun), N'Tamamlandi'),
(161, 47, 7, DATEADD(HOUR, 12, DATEADD(DAY, -139, @BugunSaat)), DATEADD(DAY, -136, @Bugun), DATEADD(DAY, -134, @Bugun), N'Tamamlandi'),
(162, 16, 8, DATEADD(HOUR, 12, DATEADD(DAY, -143, @BugunSaat)), DATEADD(DAY, -136, @Bugun), DATEADD(DAY, -131, @Bugun), N'Tamamlandi'),
(163, 49, 11, DATEADD(HOUR, 12, DATEADD(DAY, -143, @BugunSaat)), DATEADD(DAY, -136, @Bugun), DATEADD(DAY, -132, @Bugun), N'Tamamlandi'),
(164, 21, 13, DATEADD(HOUR, 12, DATEADD(DAY, -143, @BugunSaat)), DATEADD(DAY, -135, @Bugun), DATEADD(DAY, -132, @Bugun), N'Tamamlandi'),
(165, 45, 15, DATEADD(HOUR, 12, DATEADD(DAY, -148, @BugunSaat)), DATEADD(DAY, -135, @Bugun), DATEADD(DAY, -131, @Bugun), N'Tamamlandi'),
(166, 25, 19, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -135, @Bugun), DATEADD(DAY, -132, @Bugun), N'Tamamlandi'),
(167, 46, 20, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -135, @Bugun), DATEADD(DAY, -128, @Bugun), N'Tamamlandi'),
(168, 44, 22, DATEADD(HOUR, 12, DATEADD(DAY, -156, @BugunSaat)), DATEADD(DAY, -135, @Bugun), DATEADD(DAY, -130, @Bugun), N'Tamamlandi'),
(169, 33, 1, DATEADD(HOUR, 12, DATEADD(DAY, -138, @BugunSaat)), DATEADD(DAY, -134, @Bugun), DATEADD(DAY, -132, @Bugun), N'Tamamlandi'),
(170, 6, 3, DATEADD(HOUR, 12, DATEADD(DAY, -140, @BugunSaat)), DATEADD(DAY, -134, @Bugun), DATEADD(DAY, -129, @Bugun), N'Tamamlandi'),
(171, 56, 5, DATEADD(HOUR, 12, DATEADD(DAY, -163, @BugunSaat)), DATEADD(DAY, -134, @Bugun), DATEADD(DAY, -127, @Bugun), N'Tamamlandi'),
(172, 5, 6, DATEADD(HOUR, 12, DATEADD(DAY, -159, @BugunSaat)), DATEADD(DAY, -134, @Bugun), DATEADD(DAY, -132, @Bugun), N'Tamamlandi'),
(173, 15, 17, DATEADD(HOUR, 12, DATEADD(DAY, -145, @BugunSaat)), DATEADD(DAY, -134, @Bugun), DATEADD(DAY, -132, @Bugun), N'Tamamlandi'),
(174, 53, 4, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -133, @Bugun), DATEADD(DAY, -130, @Bugun), N'Tamamlandi'),
(175, 13, 14, DATEADD(HOUR, 12, DATEADD(DAY, -142, @BugunSaat)), DATEADD(DAY, -133, @Bugun), DATEADD(DAY, -131, @Bugun), N'Tamamlandi'),
(176, 41, 13, DATEADD(HOUR, 12, DATEADD(DAY, -135, @BugunSaat)), DATEADD(DAY, -132, @Bugun), DATEADD(DAY, -127, @Bugun), N'Tamamlandi'),
(177, 48, 18, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -132, @Bugun), DATEADD(DAY, -130, @Bugun), N'Iptal'),
(178, 57, 23, DATEADD(HOUR, 12, DATEADD(DAY, -158, @BugunSaat)), DATEADD(DAY, -132, @Bugun), DATEADD(DAY, -129, @Bugun), N'Tamamlandi'),
(179, 60, 2, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -131, @Bugun), DATEADD(DAY, -130, @Bugun), N'Tamamlandi'),
(180, 18, 14, DATEADD(HOUR, 12, DATEADD(DAY, -137, @BugunSaat)), DATEADD(DAY, -131, @Bugun), DATEADD(DAY, -130, @Bugun), N'Tamamlandi'),
(181, 49, 21, DATEADD(HOUR, 12, DATEADD(DAY, -150, @BugunSaat)), DATEADD(DAY, -131, @Bugun), DATEADD(DAY, -128, @Bugun), N'Tamamlandi'),
(182, 59, 11, DATEADD(HOUR, 12, DATEADD(DAY, -131, @BugunSaat)), DATEADD(DAY, -130, @Bugun), DATEADD(DAY, -127, @Bugun), N'Tamamlandi'),
(183, 22, 6, DATEADD(HOUR, 12, DATEADD(DAY, -144, @BugunSaat)), DATEADD(DAY, -129, @Bugun), DATEADD(DAY, -126, @Bugun), N'Tamamlandi'),
(184, 1, 16, DATEADD(HOUR, 12, DATEADD(DAY, -141, @BugunSaat)), DATEADD(DAY, -129, @Bugun), DATEADD(DAY, -126, @Bugun), N'Tamamlandi'),
(185, 54, 24, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -129, @Bugun), DATEADD(DAY, -125, @Bugun), N'Tamamlandi'),
(186, 11, 14, DATEADD(HOUR, 12, DATEADD(DAY, -142, @BugunSaat)), DATEADD(DAY, -128, @Bugun), DATEADD(DAY, -127, @Bugun), N'Tamamlandi'),
(187, 8, 19, DATEADD(HOUR, 12, DATEADD(DAY, -146, @BugunSaat)), DATEADD(DAY, -128, @Bugun), DATEADD(DAY, -126, @Bugun), N'Tamamlandi'),
(188, 2, 2, DATEADD(HOUR, 12, DATEADD(DAY, -146, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -126, @Bugun), N'Tamamlandi'),
(189, 14, 7, DATEADD(HOUR, 12, DATEADD(DAY, -154, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -125, @Bugun), N'Tamamlandi'),
(190, 49, 9, DATEADD(HOUR, 12, DATEADD(DAY, -141, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -125, @Bugun), N'Tamamlandi'),
(191, 40, 10, DATEADD(HOUR, 12, DATEADD(DAY, -149, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -120, @Bugun), N'Iptal'),
(192, 56, 12, DATEADD(HOUR, 12, DATEADD(DAY, -136, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -124, @Bugun), N'Tamamlandi'),
(193, 50, 13, DATEADD(HOUR, 12, DATEADD(DAY, -136, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -126, @Bugun), N'Tamamlandi'),
(194, 21, 15, DATEADD(HOUR, 12, DATEADD(DAY, -137, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -122, @Bugun), N'Tamamlandi'),
(195, 6, 21, DATEADD(HOUR, 12, DATEADD(DAY, -153, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -122, @Bugun), N'Tamamlandi'),
(196, 53, 22, DATEADD(HOUR, 12, DATEADD(DAY, -152, @BugunSaat)), DATEADD(DAY, -127, @Bugun), DATEADD(DAY, -124, @Bugun), N'Tamamlandi'),
(197, 44, 1, DATEADD(HOUR, 12, DATEADD(DAY, -132, @BugunSaat)), DATEADD(DAY, -126, @Bugun), DATEADD(DAY, -124, @Bugun), N'Iptal'),
(198, 58, 13, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -126, @Bugun), DATEADD(DAY, -121, @Bugun), N'Tamamlandi'),
(199, 3, 3, DATEADD(HOUR, 12, DATEADD(DAY, -151, @BugunSaat)), DATEADD(DAY, -125, @Bugun), DATEADD(DAY, -118, @Bugun), N'Tamamlandi'),
(200, 55, 5, DATEADD(HOUR, 12, DATEADD(DAY, -138, @BugunSaat)), DATEADD(DAY, -125, @Bugun), DATEADD(DAY, -123, @Bugun), N'Tamamlandi'),
(201, 42, 6, DATEADD(HOUR, 12, DATEADD(DAY, -136, @BugunSaat)), DATEADD(DAY, -125, @Bugun), DATEADD(DAY, -124, @Bugun), N'Tamamlandi'),
(202, 50, 9, DATEADD(HOUR, 12, DATEADD(DAY, -132, @BugunSaat)), DATEADD(DAY, -125, @Bugun), DATEADD(DAY, -118, @Bugun), N'Tamamlandi'),
(203, 34, 17, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -125, @Bugun), DATEADD(DAY, -124, @Bugun), N'Tamamlandi'),
(204, 30, 24, DATEADD(HOUR, 12, DATEADD(DAY, -147, @BugunSaat)), DATEADD(DAY, -125, @Bugun), DATEADD(DAY, -124, @Bugun), N'Tamamlandi'),
(205, 22, 18, DATEADD(HOUR, 12, DATEADD(DAY, -146, @BugunSaat)), DATEADD(DAY, -124, @Bugun), DATEADD(DAY, -123, @Bugun), N'Iptal'),
(206, 51, 20, DATEADD(HOUR, 12, DATEADD(DAY, -138, @BugunSaat)), DATEADD(DAY, -124, @Bugun), DATEADD(DAY, -120, @Bugun), N'Tamamlandi'),
(207, 57, 24, DATEADD(HOUR, 12, DATEADD(DAY, -142, @BugunSaat)), DATEADD(DAY, -124, @Bugun), DATEADD(DAY, -122, @Bugun), N'Tamamlandi'),
(208, 33, 2, DATEADD(HOUR, 12, DATEADD(DAY, -124, @BugunSaat)), DATEADD(DAY, -123, @Bugun), DATEADD(DAY, -116, @Bugun), N'Tamamlandi'),
(209, 60, 5, DATEADD(HOUR, 12, DATEADD(DAY, -149, @BugunSaat)), DATEADD(DAY, -123, @Bugun), DATEADD(DAY, -121, @Bugun), N'Tamamlandi'),
(210, 37, 7, DATEADD(HOUR, 12, DATEADD(DAY, -125, @BugunSaat)), DATEADD(DAY, -123, @Bugun), DATEADD(DAY, -119, @Bugun), N'Tamamlandi'),
(211, 13, 8, DATEADD(HOUR, 12, DATEADD(DAY, -131, @BugunSaat)), DATEADD(DAY, -123, @Bugun), DATEADD(DAY, -122, @Bugun), N'Iptal'),
(212, 16, 23, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -123, @Bugun), DATEADD(DAY, -120, @Bugun), N'Tamamlandi'),
(213, 57, 4, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -122, @Bugun), DATEADD(DAY, -120, @Bugun), N'Tamamlandi'),
(214, 26, 6, DATEADD(HOUR, 12, DATEADD(DAY, -130, @BugunSaat)), DATEADD(DAY, -122, @Bugun), DATEADD(DAY, -120, @Bugun), N'Tamamlandi'),
(215, 32, 11, DATEADD(HOUR, 12, DATEADD(DAY, -144, @BugunSaat)), DATEADD(DAY, -122, @Bugun), DATEADD(DAY, -119, @Bugun), N'Tamamlandi'),
(216, 46, 5, DATEADD(HOUR, 12, DATEADD(DAY, -145, @BugunSaat)), DATEADD(DAY, -121, @Bugun), DATEADD(DAY, -116, @Bugun), N'Tamamlandi'),
(217, 28, 18, DATEADD(HOUR, 12, DATEADD(DAY, -128, @BugunSaat)), DATEADD(DAY, -120, @Bugun), DATEADD(DAY, -115, @Bugun), N'Iptal'),
(218, 18, 24, DATEADD(HOUR, 12, DATEADD(DAY, -131, @BugunSaat)), DATEADD(DAY, -120, @Bugun), DATEADD(DAY, -118, @Bugun), N'Tamamlandi'),
(219, 59, 4, DATEADD(HOUR, 12, DATEADD(DAY, -124, @BugunSaat)), DATEADD(DAY, -119, @Bugun), DATEADD(DAY, -114, @Bugun), N'Tamamlandi'),
(220, 53, 14, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -119, @Bugun), DATEADD(DAY, -117, @Bugun), N'Iptal'),
(221, 8, 16, DATEADD(HOUR, 12, DATEADD(DAY, -132, @BugunSaat)), DATEADD(DAY, -119, @Bugun), DATEADD(DAY, -115, @Bugun), N'Tamamlandi'),
(222, 55, 22, DATEADD(HOUR, 12, DATEADD(DAY, -139, @BugunSaat)), DATEADD(DAY, -119, @Bugun), DATEADD(DAY, -117, @Bugun), N'Tamamlandi'),
(223, 44, 1, DATEADD(HOUR, 12, DATEADD(DAY, -135, @BugunSaat)), DATEADD(DAY, -118, @Bugun), DATEADD(DAY, -115, @Bugun), N'Tamamlandi'),
(224, 4, 19, DATEADD(HOUR, 12, DATEADD(DAY, -140, @BugunSaat)), DATEADD(DAY, -118, @Bugun), DATEADD(DAY, -115, @Bugun), N'Tamamlandi'),
(225, 30, 3, DATEADD(HOUR, 12, DATEADD(DAY, -138, @BugunSaat)), DATEADD(DAY, -117, @Bugun), DATEADD(DAY, -115, @Bugun), N'Tamamlandi'),
(226, 1, 6, DATEADD(HOUR, 12, DATEADD(DAY, -145, @BugunSaat)), DATEADD(DAY, -117, @Bugun), DATEADD(DAY, -112, @Bugun), N'Tamamlandi'),
(227, 13, 13, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -117, @Bugun), DATEADD(DAY, -113, @Bugun), N'Tamamlandi'),
(228, 41, 12, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -116, @Bugun), DATEADD(DAY, -111, @Bugun), N'Tamamlandi'),
(229, 5, 17, DATEADD(HOUR, 12, DATEADD(DAY, -132, @BugunSaat)), DATEADD(DAY, -116, @Bugun), DATEADD(DAY, -115, @Bugun), N'Tamamlandi'),
(230, 15, 22, DATEADD(HOUR, 12, DATEADD(DAY, -123, @BugunSaat)), DATEADD(DAY, -116, @Bugun), DATEADD(DAY, -113, @Bugun), N'Tamamlandi'),
(231, 4, 15, DATEADD(HOUR, 12, DATEADD(DAY, -142, @BugunSaat)), DATEADD(DAY, -115, @Bugun), DATEADD(DAY, -112, @Bugun), N'Tamamlandi'),
(232, 53, 8, DATEADD(HOUR, 12, DATEADD(DAY, -118, @BugunSaat)), DATEADD(DAY, -114, @Bugun), DATEADD(DAY, -111, @Bugun), N'Tamamlandi'),
(233, 44, 10, DATEADD(HOUR, 12, DATEADD(DAY, -129, @BugunSaat)), DATEADD(DAY, -114, @Bugun), DATEADD(DAY, -112, @Bugun), N'Tamamlandi'),
(234, 10, 18, DATEADD(HOUR, 12, DATEADD(DAY, -119, @BugunSaat)), DATEADD(DAY, -114, @Bugun), DATEADD(DAY, -110, @Bugun), N'Tamamlandi'),
(235, 40, 21, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -114, @Bugun), DATEADD(DAY, -112, @Bugun), N'Tamamlandi'),
(236, 8, 14, DATEADD(HOUR, 12, DATEADD(DAY, -135, @BugunSaat)), DATEADD(DAY, -113, @Bugun), DATEADD(DAY, -111, @Bugun), N'Tamamlandi'),
(237, 24, 20, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -113, @Bugun), DATEADD(DAY, -112, @Bugun), N'Tamamlandi'),
(238, 11, 4, DATEADD(HOUR, 12, DATEADD(DAY, -140, @BugunSaat)), DATEADD(DAY, -112, @Bugun), DATEADD(DAY, -107, @Bugun), N'Tamamlandi'),
(239, 2, 7, DATEADD(HOUR, 12, DATEADD(DAY, -115, @BugunSaat)), DATEADD(DAY, -112, @Bugun), DATEADD(DAY, -105, @Bugun), N'Tamamlandi'),
(240, 24, 11, DATEADD(HOUR, 12, DATEADD(DAY, -116, @BugunSaat)), DATEADD(DAY, -112, @Bugun), DATEADD(DAY, -109, @Bugun), N'Tamamlandi'),
(241, 59, 16, DATEADD(HOUR, 12, DATEADD(DAY, -124, @BugunSaat)), DATEADD(DAY, -112, @Bugun), DATEADD(DAY, -107, @Bugun), N'Tamamlandi'),
(242, 6, 23, DATEADD(HOUR, 12, DATEADD(DAY, -114, @BugunSaat)), DATEADD(DAY, -112, @Bugun), DATEADD(DAY, -108, @Bugun), N'Tamamlandi'),
(243, 8, 2, DATEADD(HOUR, 12, DATEADD(DAY, -141, @BugunSaat)), DATEADD(DAY, -111, @Bugun), DATEADD(DAY, -106, @Bugun), N'Tamamlandi'),
(244, 55, 3, DATEADD(HOUR, 12, DATEADD(DAY, -115, @BugunSaat)), DATEADD(DAY, -111, @Bugun), DATEADD(DAY, -109, @Bugun), N'Tamamlandi'),
(245, 40, 5, DATEADD(HOUR, 12, DATEADD(DAY, -139, @BugunSaat)), DATEADD(DAY, -111, @Bugun), DATEADD(DAY, -108, @Bugun), N'Tamamlandi'),
(246, 30, 19, DATEADD(HOUR, 12, DATEADD(DAY, -131, @BugunSaat)), DATEADD(DAY, -111, @Bugun), DATEADD(DAY, -108, @Bugun), N'Tamamlandi'),
(247, 35, 9, DATEADD(HOUR, 12, DATEADD(DAY, -130, @BugunSaat)), DATEADD(DAY, -110, @Bugun), DATEADD(DAY, -108, @Bugun), N'Tamamlandi'),
(248, 48, 15, DATEADD(HOUR, 12, DATEADD(DAY, -139, @BugunSaat)), DATEADD(DAY, -110, @Bugun), DATEADD(DAY, -103, @Bugun), N'Tamamlandi'),
(249, 37, 17, DATEADD(HOUR, 12, DATEADD(DAY, -138, @BugunSaat)), DATEADD(DAY, -110, @Bugun), DATEADD(DAY, -108, @Bugun), N'Tamamlandi'),
(250, 52, 24, DATEADD(HOUR, 12, DATEADD(DAY, -126, @BugunSaat)), DATEADD(DAY, -110, @Bugun), DATEADD(DAY, -105, @Bugun), N'Tamamlandi'),
(251, 50, 1, DATEADD(HOUR, 12, DATEADD(DAY, -124, @BugunSaat)), DATEADD(DAY, -109, @Bugun), DATEADD(DAY, -106, @Bugun), N'Tamamlandi'),
(252, 55, 13, DATEADD(HOUR, 12, DATEADD(DAY, -136, @BugunSaat)), DATEADD(DAY, -109, @Bugun), DATEADD(DAY, -106, @Bugun), N'Tamamlandi'),
(253, 5, 10, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -108, @Bugun), DATEADD(DAY, -101, @Bugun), N'Tamamlandi'),
(254, 6, 14, DATEADD(HOUR, 12, DATEADD(DAY, -119, @BugunSaat)), DATEADD(DAY, -108, @Bugun), DATEADD(DAY, -107, @Bugun), N'Tamamlandi'),
(255, 15, 18, DATEADD(HOUR, 12, DATEADD(DAY, -119, @BugunSaat)), DATEADD(DAY, -108, @Bugun), DATEADD(DAY, -104, @Bugun), N'Tamamlandi'),
(256, 31, 21, DATEADD(HOUR, 12, DATEADD(DAY, -117, @BugunSaat)), DATEADD(DAY, -108, @Bugun), DATEADD(DAY, -107, @Bugun), N'Tamamlandi'),
(257, 26, 16, DATEADD(HOUR, 12, DATEADD(DAY, -123, @BugunSaat)), DATEADD(DAY, -107, @Bugun), DATEADD(DAY, -104, @Bugun), N'Tamamlandi'),
(258, 31, 22, DATEADD(HOUR, 12, DATEADD(DAY, -124, @BugunSaat)), DATEADD(DAY, -107, @Bugun), DATEADD(DAY, -104, @Bugun), N'Tamamlandi'),
(259, 60, 23, DATEADD(HOUR, 12, DATEADD(DAY, -133, @BugunSaat)), DATEADD(DAY, -107, @Bugun), DATEADD(DAY, -104, @Bugun), N'Tamamlandi'),
(260, 55, 19, DATEADD(HOUR, 12, DATEADD(DAY, -131, @BugunSaat)), DATEADD(DAY, -106, @Bugun), DATEADD(DAY, -105, @Bugun), N'Tamamlandi'),
(261, 3, 20, DATEADD(HOUR, 12, DATEADD(DAY, -107, @BugunSaat)), DATEADD(DAY, -106, @Bugun), DATEADD(DAY, -104, @Bugun), N'Tamamlandi'),
(262, 58, 6, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -105, @Bugun), DATEADD(DAY, -101, @Bugun), N'Tamamlandi'),
(263, 44, 12, DATEADD(HOUR, 12, DATEADD(DAY, -125, @BugunSaat)), DATEADD(DAY, -105, @Bugun), DATEADD(DAY, -102, @Bugun), N'Tamamlandi'),
(264, 17, 24, DATEADD(HOUR, 12, DATEADD(DAY, -114, @BugunSaat)), DATEADD(DAY, -105, @Bugun), DATEADD(DAY, -103, @Bugun), N'Iptal'),
(265, 40, 8, DATEADD(HOUR, 12, DATEADD(DAY, -129, @BugunSaat)), DATEADD(DAY, -104, @Bugun), DATEADD(DAY, -97, @Bugun), N'Tamamlandi'),
(266, 56, 9, DATEADD(HOUR, 12, DATEADD(DAY, -131, @BugunSaat)), DATEADD(DAY, -104, @Bugun), DATEADD(DAY, -100, @Bugun), N'Tamamlandi'),
(267, 46, 11, DATEADD(HOUR, 12, DATEADD(DAY, -114, @BugunSaat)), DATEADD(DAY, -104, @Bugun), DATEADD(DAY, -102, @Bugun), N'Iptal'),
(268, 42, 17, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -104, @Bugun), DATEADD(DAY, -102, @Bugun), N'Tamamlandi'),
(269, 59, 4, DATEADD(HOUR, 12, DATEADD(DAY, -125, @BugunSaat)), DATEADD(DAY, -103, @Bugun), DATEADD(DAY, -101, @Bugun), N'Tamamlandi'),
(270, 36, 5, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -103, @Bugun), DATEADD(DAY, -102, @Bugun), N'Tamamlandi'),
(271, 4, 18, DATEADD(HOUR, 12, DATEADD(DAY, -129, @BugunSaat)), DATEADD(DAY, -103, @Bugun), DATEADD(DAY, -98, @Bugun), N'Tamamlandi'),
(272, 6, 5, DATEADD(HOUR, 12, DATEADD(DAY, -126, @BugunSaat)), DATEADD(DAY, -102, @Bugun), DATEADD(DAY, -97, @Bugun), N'Tamamlandi'),
(273, 48, 11, DATEADD(HOUR, 12, DATEADD(DAY, -126, @BugunSaat)), DATEADD(DAY, -102, @Bugun), DATEADD(DAY, -100, @Bugun), N'Tamamlandi'),
(274, 17, 13, DATEADD(HOUR, 12, DATEADD(DAY, -128, @BugunSaat)), DATEADD(DAY, -102, @Bugun), DATEADD(DAY, -95, @Bugun), N'Tamamlandi'),
(275, 3, 23, DATEADD(HOUR, 12, DATEADD(DAY, -119, @BugunSaat)), DATEADD(DAY, -102, @Bugun), DATEADD(DAY, -99, @Bugun), N'Tamamlandi'),
(276, 1, 3, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -101, @Bugun), DATEADD(DAY, -94, @Bugun), N'Tamamlandi'),
(277, 19, 15, DATEADD(HOUR, 12, DATEADD(DAY, -119, @BugunSaat)), DATEADD(DAY, -101, @Bugun), DATEADD(DAY, -94, @Bugun), N'Tamamlandi'),
(278, 31, 1, DATEADD(HOUR, 12, DATEADD(DAY, -102, @BugunSaat)), DATEADD(DAY, -100, @Bugun), DATEADD(DAY, -99, @Bugun), N'Tamamlandi'),
(279, 15, 7, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -100, @Bugun), DATEADD(DAY, -95, @Bugun), N'Tamamlandi'),
(280, 44, 10, DATEADD(HOUR, 12, DATEADD(DAY, -128, @BugunSaat)), DATEADD(DAY, -100, @Bugun), DATEADD(DAY, -95, @Bugun), N'Tamamlandi'),
(281, 56, 11, DATEADD(HOUR, 12, DATEADD(DAY, -129, @BugunSaat)), DATEADD(DAY, -100, @Bugun), DATEADD(DAY, -97, @Bugun), N'Tamamlandi'),
(282, 5, 14, DATEADD(HOUR, 12, DATEADD(DAY, -103, @BugunSaat)), DATEADD(DAY, -100, @Bugun), DATEADD(DAY, -93, @Bugun), N'Tamamlandi'),
(283, 51, 20, DATEADD(HOUR, 12, DATEADD(DAY, -105, @BugunSaat)), DATEADD(DAY, -100, @Bugun), DATEADD(DAY, -99, @Bugun), N'Iptal'),
(284, 39, 2, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -99, @Bugun), DATEADD(DAY, -97, @Bugun), N'Tamamlandi'),
(285, 43, 4, DATEADD(HOUR, 12, DATEADD(DAY, -122, @BugunSaat)), DATEADD(DAY, -99, @Bugun), DATEADD(DAY, -94, @Bugun), N'Iptal'),
(286, 53, 21, DATEADD(HOUR, 12, DATEADD(DAY, -106, @BugunSaat)), DATEADD(DAY, -99, @Bugun), DATEADD(DAY, -95, @Bugun), N'Tamamlandi'),
(287, 32, 12, DATEADD(HOUR, 12, DATEADD(DAY, -108, @BugunSaat)), DATEADD(DAY, -98, @Bugun), DATEADD(DAY, -97, @Bugun), N'Tamamlandi'),
(288, 33, 19, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -98, @Bugun), DATEADD(DAY, -94, @Bugun), N'Tamamlandi'),
(289, 28, 22, DATEADD(HOUR, 12, DATEADD(DAY, -118, @BugunSaat)), DATEADD(DAY, -98, @Bugun), DATEADD(DAY, -94, @Bugun), N'Tamamlandi'),
(290, 4, 8, DATEADD(HOUR, 12, DATEADD(DAY, -112, @BugunSaat)), DATEADD(DAY, -97, @Bugun), DATEADD(DAY, -94, @Bugun), N'Tamamlandi'),
(291, 54, 16, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -96, @Bugun), DATEADD(DAY, -91, @Bugun), N'Tamamlandi'),
(292, 36, 17, DATEADD(HOUR, 12, DATEADD(DAY, -116, @BugunSaat)), DATEADD(DAY, -96, @Bugun), DATEADD(DAY, -94, @Bugun), N'Tamamlandi'),
(293, 60, 18, DATEADD(HOUR, 12, DATEADD(DAY, -108, @BugunSaat)), DATEADD(DAY, -96, @Bugun), DATEADD(DAY, -93, @Bugun), N'Tamamlandi'),
(294, 3, 24, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -96, @Bugun), DATEADD(DAY, -92, @Bugun), N'Iptal'),
(295, 46, 1, DATEADD(HOUR, 12, DATEADD(DAY, -106, @BugunSaat)), DATEADD(DAY, -95, @Bugun), DATEADD(DAY, -92, @Bugun), N'Tamamlandi'),
(296, 9, 13, DATEADD(HOUR, 12, DATEADD(DAY, -100, @BugunSaat)), DATEADD(DAY, -95, @Bugun), DATEADD(DAY, -90, @Bugun), N'Tamamlandi'),
(297, 11, 6, DATEADD(HOUR, 12, DATEADD(DAY, -117, @BugunSaat)), DATEADD(DAY, -94, @Bugun), DATEADD(DAY, -90, @Bugun), N'Tamamlandi'),
(298, 2, 7, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -94, @Bugun), DATEADD(DAY, -91, @Bugun), N'Tamamlandi'),
(299, 53, 5, DATEADD(HOUR, 12, DATEADD(DAY, -101, @BugunSaat)), DATEADD(DAY, -93, @Bugun), DATEADD(DAY, -91, @Bugun), N'Iptal'),
(300, 40, 11, DATEADD(HOUR, 12, DATEADD(DAY, -98, @BugunSaat)), DATEADD(DAY, -93, @Bugun), DATEADD(DAY, -91, @Bugun), N'Tamamlandi'),
(301, 24, 20, DATEADD(HOUR, 12, DATEADD(DAY, -97, @BugunSaat)), DATEADD(DAY, -93, @Bugun), DATEADD(DAY, -91, @Bugun), N'Iptal'),
(302, 25, 9, DATEADD(HOUR, 12, DATEADD(DAY, -109, @BugunSaat)), DATEADD(DAY, -92, @Bugun), DATEADD(DAY, -91, @Bugun), N'Tamamlandi'),
(303, 33, 15, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -92, @Bugun), DATEADD(DAY, -91, @Bugun), N'Tamamlandi'),
(304, 12, 17, DATEADD(HOUR, 12, DATEADD(DAY, -117, @BugunSaat)), DATEADD(DAY, -92, @Bugun), DATEADD(DAY, -91, @Bugun), N'Tamamlandi'),
(305, 21, 23, DATEADD(HOUR, 12, DATEADD(DAY, -122, @BugunSaat)), DATEADD(DAY, -92, @Bugun), DATEADD(DAY, -89, @Bugun), N'Tamamlandi'),
(306, 24, 3, DATEADD(HOUR, 12, DATEADD(DAY, -121, @BugunSaat)), DATEADD(DAY, -91, @Bugun), DATEADD(DAY, -86, @Bugun), N'Tamamlandi'),
(307, 50, 10, DATEADD(HOUR, 12, DATEADD(DAY, -120, @BugunSaat)), DATEADD(DAY, -91, @Bugun), DATEADD(DAY, -84, @Bugun), N'Tamamlandi'),
(308, 8, 24, DATEADD(HOUR, 12, DATEADD(DAY, -95, @BugunSaat)), DATEADD(DAY, -91, @Bugun), DATEADD(DAY, -89, @Bugun), N'Tamamlandi'),
(309, 46, 2, DATEADD(HOUR, 12, DATEADD(DAY, -100, @BugunSaat)), DATEADD(DAY, -90, @Bugun), DATEADD(DAY, -88, @Bugun), N'Tamamlandi'),
(310, 59, 4, DATEADD(HOUR, 12, DATEADD(DAY, -92, @BugunSaat)), DATEADD(DAY, -89, @Bugun), DATEADD(DAY, -87, @Bugun), N'Tamamlandi'),
(311, 26, 6, DATEADD(HOUR, 12, DATEADD(DAY, -103, @BugunSaat)), DATEADD(DAY, -89, @Bugun), DATEADD(DAY, -87, @Bugun), N'Tamamlandi'),
(312, 29, 12, DATEADD(HOUR, 12, DATEADD(DAY, -112, @BugunSaat)), DATEADD(DAY, -89, @Bugun), DATEADD(DAY, -85, @Bugun), N'Tamamlandi'),
(313, 36, 14, DATEADD(HOUR, 12, DATEADD(DAY, -104, @BugunSaat)), DATEADD(DAY, -89, @Bugun), DATEADD(DAY, -86, @Bugun), N'Tamamlandi'),
(314, 60, 22, DATEADD(HOUR, 12, DATEADD(DAY, -102, @BugunSaat)), DATEADD(DAY, -89, @Bugun), DATEADD(DAY, -86, @Bugun), N'Iptal'),
(315, 37, 17, DATEADD(HOUR, 12, DATEADD(DAY, -108, @BugunSaat)), DATEADD(DAY, -88, @Bugun), DATEADD(DAY, -86, @Bugun), N'Tamamlandi'),
(316, 12, 18, DATEADD(HOUR, 12, DATEADD(DAY, -113, @BugunSaat)), DATEADD(DAY, -88, @Bugun), DATEADD(DAY, -85, @Bugun), N'Tamamlandi'),
(317, 49, 1, DATEADD(HOUR, 12, DATEADD(DAY, -95, @BugunSaat)), DATEADD(DAY, -87, @Bugun), DATEADD(DAY, -84, @Bugun), N'Tamamlandi'),
(318, 20, 8, DATEADD(HOUR, 12, DATEADD(DAY, -102, @BugunSaat)), DATEADD(DAY, -87, @Bugun), DATEADD(DAY, -85, @Bugun), N'Iptal'),
(319, 58, 11, DATEADD(HOUR, 12, DATEADD(DAY, -94, @BugunSaat)), DATEADD(DAY, -87, @Bugun), DATEADD(DAY, -86, @Bugun), N'Tamamlandi'),
(320, 34, 19, DATEADD(HOUR, 12, DATEADD(DAY, -95, @BugunSaat)), DATEADD(DAY, -87, @Bugun), DATEADD(DAY, -82, @Bugun), N'Tamamlandi'),
(321, 5, 21, DATEADD(HOUR, 12, DATEADD(DAY, -116, @BugunSaat)), DATEADD(DAY, -87, @Bugun), DATEADD(DAY, -85, @Bugun), N'Tamamlandi'),
(322, 24, 4, DATEADD(HOUR, 12, DATEADD(DAY, -95, @BugunSaat)), DATEADD(DAY, -86, @Bugun), DATEADD(DAY, -82, @Bugun), N'Tamamlandi'),
(323, 23, 7, DATEADD(HOUR, 12, DATEADD(DAY, -104, @BugunSaat)), DATEADD(DAY, -86, @Bugun), DATEADD(DAY, -84, @Bugun), N'Iptal'),
(324, 57, 23, DATEADD(HOUR, 12, DATEADD(DAY, -96, @BugunSaat)), DATEADD(DAY, -86, @Bugun), DATEADD(DAY, -79, @Bugun), N'Tamamlandi'),
(325, 10, 9, DATEADD(HOUR, 12, DATEADD(DAY, -94, @BugunSaat)), DATEADD(DAY, -85, @Bugun), DATEADD(DAY, -82, @Bugun), N'Iptal'),
(326, 3, 16, DATEADD(HOUR, 12, DATEADD(DAY, -115, @BugunSaat)), DATEADD(DAY, -85, @Bugun), DATEADD(DAY, -80, @Bugun), N'Tamamlandi'),
(327, 42, 24, DATEADD(HOUR, 12, DATEADD(DAY, -108, @BugunSaat)), DATEADD(DAY, -85, @Bugun), DATEADD(DAY, -82, @Bugun), N'Tamamlandi'),
(328, 4, 1, DATEADD(HOUR, 12, DATEADD(DAY, -105, @BugunSaat)), DATEADD(DAY, -84, @Bugun), DATEADD(DAY, -81, @Bugun), N'Tamamlandi'),
(329, 12, 5, DATEADD(HOUR, 12, DATEADD(DAY, -108, @BugunSaat)), DATEADD(DAY, -84, @Bugun), DATEADD(DAY, -77, @Bugun), N'Tamamlandi'),
(330, 43, 20, DATEADD(HOUR, 12, DATEADD(DAY, -108, @BugunSaat)), DATEADD(DAY, -84, @Bugun), DATEADD(DAY, -83, @Bugun), N'Tamamlandi'),
(331, 28, 15, DATEADD(HOUR, 12, DATEADD(DAY, -89, @BugunSaat)), DATEADD(DAY, -83, @Bugun), DATEADD(DAY, -82, @Bugun), N'Tamamlandi'),
(332, 7, 22, DATEADD(HOUR, 12, DATEADD(DAY, -113, @BugunSaat)), DATEADD(DAY, -83, @Bugun), DATEADD(DAY, -82, @Bugun), N'Tamamlandi'),
(333, 45, 6, DATEADD(HOUR, 12, DATEADD(DAY, -83, @BugunSaat)), DATEADD(DAY, -82, @Bugun), DATEADD(DAY, -75, @Bugun), N'Tamamlandi'),
(334, 44, 10, DATEADD(HOUR, 12, DATEADD(DAY, -89, @BugunSaat)), DATEADD(DAY, -82, @Bugun), DATEADD(DAY, -80, @Bugun), N'Tamamlandi'),
(335, 38, 13, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -82, @Bugun), DATEADD(DAY, -79, @Bugun), N'Tamamlandi'),
(336, 47, 20, DATEADD(HOUR, 12, DATEADD(DAY, -95, @BugunSaat)), DATEADD(DAY, -82, @Bugun), DATEADD(DAY, -78, @Bugun), N'Tamamlandi'),
(337, 42, 2, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -81, @Bugun), DATEADD(DAY, -79, @Bugun), N'Iptal'),
(338, 52, 3, DATEADD(HOUR, 12, DATEADD(DAY, -92, @BugunSaat)), DATEADD(DAY, -81, @Bugun), DATEADD(DAY, -77, @Bugun), N'Tamamlandi'),
(339, 9, 12, DATEADD(HOUR, 12, DATEADD(DAY, -110, @BugunSaat)), DATEADD(DAY, -81, @Bugun), DATEADD(DAY, -78, @Bugun), N'Tamamlandi'),
(340, 26, 14, DATEADD(HOUR, 12, DATEADD(DAY, -99, @BugunSaat)), DATEADD(DAY, -80, @Bugun), DATEADD(DAY, -76, @Bugun), N'Tamamlandi'),
(341, 13, 16, DATEADD(HOUR, 12, DATEADD(DAY, -85, @BugunSaat)), DATEADD(DAY, -80, @Bugun), DATEADD(DAY, -77, @Bugun), N'Tamamlandi'),
(342, 16, 17, DATEADD(HOUR, 12, DATEADD(DAY, -101, @BugunSaat)), DATEADD(DAY, -80, @Bugun), DATEADD(DAY, -78, @Bugun), N'Tamamlandi'),
(343, 5, 22, DATEADD(HOUR, 12, DATEADD(DAY, -109, @BugunSaat)), DATEADD(DAY, -80, @Bugun), DATEADD(DAY, -78, @Bugun), N'Tamamlandi'),
(344, 36, 10, DATEADD(HOUR, 12, DATEADD(DAY, -83, @BugunSaat)), DATEADD(DAY, -79, @Bugun), DATEADD(DAY, -76, @Bugun), N'Tamamlandi'),
(345, 31, 21, DATEADD(HOUR, 12, DATEADD(DAY, -81, @BugunSaat)), DATEADD(DAY, -79, @Bugun), DATEADD(DAY, -74, @Bugun), N'Tamamlandi'),
(346, 30, 2, DATEADD(HOUR, 12, DATEADD(DAY, -106, @BugunSaat)), DATEADD(DAY, -78, @Bugun), DATEADD(DAY, -73, @Bugun), N'Tamamlandi'),
(347, 37, 8, DATEADD(HOUR, 12, DATEADD(DAY, -89, @BugunSaat)), DATEADD(DAY, -78, @Bugun), DATEADD(DAY, -74, @Bugun), N'Tamamlandi'),
(348, 14, 11, DATEADD(HOUR, 12, DATEADD(DAY, -90, @BugunSaat)), DATEADD(DAY, -78, @Bugun), DATEADD(DAY, -77, @Bugun), N'Tamamlandi'),
(349, 7, 4, DATEADD(HOUR, 12, DATEADD(DAY, -101, @BugunSaat)), DATEADD(DAY, -77, @Bugun), DATEADD(DAY, -74, @Bugun), N'Tamamlandi'),
(350, 50, 7, DATEADD(HOUR, 12, DATEADD(DAY, -104, @BugunSaat)), DATEADD(DAY, -77, @Bugun), DATEADD(DAY, -75, @Bugun), N'Tamamlandi'),
(351, 15, 15, DATEADD(HOUR, 12, DATEADD(DAY, -80, @BugunSaat)), DATEADD(DAY, -77, @Bugun), DATEADD(DAY, -72, @Bugun), N'Tamamlandi'),
(352, 4, 17, DATEADD(HOUR, 12, DATEADD(DAY, -97, @BugunSaat)), DATEADD(DAY, -77, @Bugun), DATEADD(DAY, -75, @Bugun), N'Tamamlandi'),
(353, 14, 18, DATEADD(HOUR, 12, DATEADD(DAY, -82, @BugunSaat)), DATEADD(DAY, -77, @Bugun), DATEADD(DAY, -74, @Bugun), N'Tamamlandi'),
(354, 9, 1, DATEADD(HOUR, 12, DATEADD(DAY, -92, @BugunSaat)), DATEADD(DAY, -76, @Bugun), DATEADD(DAY, -73, @Bugun), N'Tamamlandi'),
(355, 28, 5, DATEADD(HOUR, 12, DATEADD(DAY, -97, @BugunSaat)), DATEADD(DAY, -75, @Bugun), DATEADD(DAY, -70, @Bugun), N'Tamamlandi'),
(356, 2, 9, DATEADD(HOUR, 12, DATEADD(DAY, -97, @BugunSaat)), DATEADD(DAY, -75, @Bugun), DATEADD(DAY, -72, @Bugun), N'Tamamlandi'),
(357, 26, 23, DATEADD(HOUR, 12, DATEADD(DAY, -96, @BugunSaat)), DATEADD(DAY, -75, @Bugun), DATEADD(DAY, -70, @Bugun), N'Tamamlandi'),
(358, 56, 10, DATEADD(HOUR, 12, DATEADD(DAY, -88, @BugunSaat)), DATEADD(DAY, -74, @Bugun), DATEADD(DAY, -72, @Bugun), N'Tamamlandi'),
(359, 4, 13, DATEADD(HOUR, 12, DATEADD(DAY, -90, @BugunSaat)), DATEADD(DAY, -74, @Bugun), DATEADD(DAY, -71, @Bugun), N'Tamamlandi'),
(360, 11, 19, DATEADD(HOUR, 12, DATEADD(DAY, -91, @BugunSaat)), DATEADD(DAY, -74, @Bugun), DATEADD(DAY, -71, @Bugun), N'Tamamlandi'),
(361, 5, 22, DATEADD(HOUR, 12, DATEADD(DAY, -87, @BugunSaat)), DATEADD(DAY, -74, @Bugun), DATEADD(DAY, -67, @Bugun), N'Tamamlandi'),
(362, 33, 24, DATEADD(HOUR, 12, DATEADD(DAY, -81, @BugunSaat)), DATEADD(DAY, -74, @Bugun), DATEADD(DAY, -69, @Bugun), N'Tamamlandi'),
(363, 44, 11, DATEADD(HOUR, 12, DATEADD(DAY, -87, @BugunSaat)), DATEADD(DAY, -73, @Bugun), DATEADD(DAY, -72, @Bugun), N'Tamamlandi'),
(364, 60, 12, DATEADD(HOUR, 12, DATEADD(DAY, -98, @BugunSaat)), DATEADD(DAY, -73, @Bugun), DATEADD(DAY, -68, @Bugun), N'Tamamlandi'),
(365, 46, 7, DATEADD(HOUR, 12, DATEADD(DAY, -88, @BugunSaat)), DATEADD(DAY, -72, @Bugun), DATEADD(DAY, -69, @Bugun), N'Tamamlandi'),
(366, 57, 10, DATEADD(HOUR, 12, DATEADD(DAY, -92, @BugunSaat)), DATEADD(DAY, -72, @Bugun), DATEADD(DAY, -67, @Bugun), N'Tamamlandi'),
(367, 55, 15, DATEADD(HOUR, 12, DATEADD(DAY, -87, @BugunSaat)), DATEADD(DAY, -72, @Bugun), DATEADD(DAY, -68, @Bugun), N'Tamamlandi'),
(368, 56, 21, DATEADD(HOUR, 12, DATEADD(DAY, -81, @BugunSaat)), DATEADD(DAY, -72, @Bugun), DATEADD(DAY, -69, @Bugun), N'Tamamlandi'),
(369, 51, 2, DATEADD(HOUR, 12, DATEADD(DAY, -84, @BugunSaat)), DATEADD(DAY, -71, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(370, 52, 4, DATEADD(HOUR, 12, DATEADD(DAY, -81, @BugunSaat)), DATEADD(DAY, -71, @Bugun), DATEADD(DAY, -67, @Bugun), N'Tamamlandi'),
(371, 6, 16, DATEADD(HOUR, 12, DATEADD(DAY, -101, @BugunSaat)), DATEADD(DAY, -71, @Bugun), DATEADD(DAY, -68, @Bugun), N'Tamamlandi'),
(372, 23, 18, DATEADD(HOUR, 12, DATEADD(DAY, -78, @BugunSaat)), DATEADD(DAY, -71, @Bugun), DATEADD(DAY, -68, @Bugun), N'Tamamlandi'),
(373, 58, 20, DATEADD(HOUR, 12, DATEADD(DAY, -72, @BugunSaat)), DATEADD(DAY, -71, @Bugun), DATEADD(DAY, -67, @Bugun), N'Iptal'),
(374, 47, 11, DATEADD(HOUR, 12, DATEADD(DAY, -91, @BugunSaat)), DATEADD(DAY, -70, @Bugun), DATEADD(DAY, -67, @Bugun), N'Tamamlandi'),
(375, 30, 13, DATEADD(HOUR, 12, DATEADD(DAY, -97, @BugunSaat)), DATEADD(DAY, -70, @Bugun), DATEADD(DAY, -68, @Bugun), N'Iptal'),
(376, 38, 14, DATEADD(HOUR, 12, DATEADD(DAY, -100, @BugunSaat)), DATEADD(DAY, -70, @Bugun), DATEADD(DAY, -66, @Bugun), N'Iptal'),
(377, 14, 17, DATEADD(HOUR, 12, DATEADD(DAY, -77, @BugunSaat)), DATEADD(DAY, -70, @Bugun), DATEADD(DAY, -66, @Bugun), N'Tamamlandi'),
(378, 27, 3, DATEADD(HOUR, 12, DATEADD(DAY, -86, @BugunSaat)), DATEADD(DAY, -69, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(379, 32, 9, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -69, @Bugun), DATEADD(DAY, -65, @Bugun), N'Tamamlandi'),
(380, 36, 23, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -69, @Bugun), DATEADD(DAY, -65, @Bugun), N'Tamamlandi'),
(381, 13, 6, DATEADD(HOUR, 12, DATEADD(DAY, -94, @BugunSaat)), DATEADD(DAY, -68, @Bugun), DATEADD(DAY, -66, @Bugun), N'Iptal'),
(382, 30, 8, DATEADD(HOUR, 12, DATEADD(DAY, -97, @BugunSaat)), DATEADD(DAY, -68, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(383, 19, 18, DATEADD(HOUR, 12, DATEADD(DAY, -78, @BugunSaat)), DATEADD(DAY, -68, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(384, 25, 4, DATEADD(HOUR, 12, DATEADD(DAY, -75, @BugunSaat)), DATEADD(DAY, -67, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(385, 43, 5, DATEADD(HOUR, 12, DATEADD(DAY, -96, @BugunSaat)), DATEADD(DAY, -67, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(386, 23, 7, DATEADD(HOUR, 12, DATEADD(DAY, -76, @BugunSaat)), DATEADD(DAY, -66, @Bugun), DATEADD(DAY, -61, @Bugun), N'Tamamlandi'),
(387, 39, 17, DATEADD(HOUR, 12, DATEADD(DAY, -96, @BugunSaat)), DATEADD(DAY, -66, @Bugun), DATEADD(DAY, -61, @Bugun), N'Tamamlandi'),
(388, 55, 19, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -66, @Bugun), DATEADD(DAY, -59, @Bugun), N'Tamamlandi'),
(389, 21, 22, DATEADD(HOUR, 12, DATEADD(DAY, -72, @BugunSaat)), DATEADD(DAY, -66, @Bugun), DATEADD(DAY, -65, @Bugun), N'Tamamlandi'),
(390, 44, 24, DATEADD(HOUR, 12, DATEADD(DAY, -67, @BugunSaat)), DATEADD(DAY, -66, @Bugun), DATEADD(DAY, -64, @Bugun), N'Tamamlandi'),
(391, 32, 1, DATEADD(HOUR, 12, DATEADD(DAY, -92, @BugunSaat)), DATEADD(DAY, -65, @Bugun), DATEADD(DAY, -63, @Bugun), N'Tamamlandi'),
(392, 24, 20, DATEADD(HOUR, 12, DATEADD(DAY, -79, @BugunSaat)), DATEADD(DAY, -65, @Bugun), DATEADD(DAY, -62, @Bugun), N'Tamamlandi'),
(393, 35, 10, DATEADD(HOUR, 12, DATEADD(DAY, -93, @BugunSaat)), DATEADD(DAY, -64, @Bugun), DATEADD(DAY, -62, @Bugun), N'Tamamlandi'),
(394, 54, 4, DATEADD(HOUR, 12, DATEADD(DAY, -86, @BugunSaat)), DATEADD(DAY, -63, @Bugun), DATEADD(DAY, -59, @Bugun), N'Tamamlandi'),
(395, 46, 16, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -63, @Bugun), DATEADD(DAY, -56, @Bugun), N'Tamamlandi'),
(396, 26, 11, DATEADD(HOUR, 12, DATEADD(DAY, -80, @BugunSaat)), DATEADD(DAY, -62, @Bugun), DATEADD(DAY, -60, @Bugun), N'Tamamlandi'),
(397, 56, 12, DATEADD(HOUR, 12, DATEADD(DAY, -82, @BugunSaat)), DATEADD(DAY, -62, @Bugun), DATEADD(DAY, -60, @Bugun), N'Tamamlandi'),
(398, 12, 13, DATEADD(HOUR, 12, DATEADD(DAY, -78, @BugunSaat)), DATEADD(DAY, -62, @Bugun), DATEADD(DAY, -59, @Bugun), N'Tamamlandi'),
(399, 18, 15, DATEADD(HOUR, 12, DATEADD(DAY, -88, @BugunSaat)), DATEADD(DAY, -62, @Bugun), DATEADD(DAY, -60, @Bugun), N'Tamamlandi'),
(400, 13, 24, DATEADD(HOUR, 12, DATEADD(DAY, -81, @BugunSaat)), DATEADD(DAY, -62, @Bugun), DATEADD(DAY, -61, @Bugun), N'Iptal'),
(401, 1, 7, DATEADD(HOUR, 12, DATEADD(DAY, -88, @BugunSaat)), DATEADD(DAY, -61, @Bugun), DATEADD(DAY, -58, @Bugun), N'Tamamlandi'),
(402, 20, 18, DATEADD(HOUR, 12, DATEADD(DAY, -84, @BugunSaat)), DATEADD(DAY, -61, @Bugun), DATEADD(DAY, -54, @Bugun), N'Tamamlandi'),
(403, 32, 21, DATEADD(HOUR, 12, DATEADD(DAY, -67, @BugunSaat)), DATEADD(DAY, -61, @Bugun), DATEADD(DAY, -58, @Bugun), N'Tamamlandi'),
(404, 29, 23, DATEADD(HOUR, 12, DATEADD(DAY, -62, @BugunSaat)), DATEADD(DAY, -61, @Bugun), DATEADD(DAY, -57, @Bugun), N'Tamamlandi'),
(405, 10, 14, DATEADD(HOUR, 12, DATEADD(DAY, -70, @BugunSaat)), DATEADD(DAY, -60, @Bugun), DATEADD(DAY, -58, @Bugun), N'Tamamlandi'),
(406, 2, 22, DATEADD(HOUR, 12, DATEADD(DAY, -64, @BugunSaat)), DATEADD(DAY, -60, @Bugun), DATEADD(DAY, -59, @Bugun), N'Tamamlandi'),
(407, 33, 6, DATEADD(HOUR, 12, DATEADD(DAY, -80, @BugunSaat)), DATEADD(DAY, -59, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(408, 22, 8, DATEADD(HOUR, 12, DATEADD(DAY, -62, @BugunSaat)), DATEADD(DAY, -59, @Bugun), DATEADD(DAY, -58, @Bugun), N'Iptal'),
(409, 25, 20, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -59, @Bugun), DATEADD(DAY, -57, @Bugun), N'Tamamlandi'),
(410, 38, 3, DATEADD(HOUR, 12, DATEADD(DAY, -75, @BugunSaat)), DATEADD(DAY, -58, @Bugun), DATEADD(DAY, -55, @Bugun), N'Tamamlandi'),
(411, 56, 9, DATEADD(HOUR, 12, DATEADD(DAY, -78, @BugunSaat)), DATEADD(DAY, -58, @Bugun), DATEADD(DAY, -56, @Bugun), N'Tamamlandi'),
(412, 51, 10, DATEADD(HOUR, 12, DATEADD(DAY, -60, @BugunSaat)), DATEADD(DAY, -58, @Bugun), DATEADD(DAY, -53, @Bugun), N'Tamamlandi'),
(413, 6, 2, DATEADD(HOUR, 12, DATEADD(DAY, -62, @BugunSaat)), DATEADD(DAY, -57, @Bugun), DATEADD(DAY, -54, @Bugun), N'Tamamlandi'),
(414, 2, 4, DATEADD(HOUR, 12, DATEADD(DAY, -70, @BugunSaat)), DATEADD(DAY, -57, @Bugun), DATEADD(DAY, -55, @Bugun), N'Tamamlandi'),
(415, 53, 8, DATEADD(HOUR, 12, DATEADD(DAY, -82, @BugunSaat)), DATEADD(DAY, -57, @Bugun), DATEADD(DAY, -54, @Bugun), N'Tamamlandi'),
(416, 15, 12, DATEADD(HOUR, 12, DATEADD(DAY, -85, @BugunSaat)), DATEADD(DAY, -57, @Bugun), DATEADD(DAY, -54, @Bugun), N'Tamamlandi'),
(417, 25, 13, DATEADD(HOUR, 12, DATEADD(DAY, -61, @BugunSaat)), DATEADD(DAY, -57, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(418, 13, 19, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -57, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(419, 58, 5, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -56, @Bugun), DATEADD(DAY, -49, @Bugun), N'Tamamlandi'),
(420, 28, 15, DATEADD(HOUR, 12, DATEADD(DAY, -78, @BugunSaat)), DATEADD(DAY, -56, @Bugun), DATEADD(DAY, -54, @Bugun), N'Tamamlandi'),
(421, 17, 21, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -56, @Bugun), DATEADD(DAY, -55, @Bugun), N'Tamamlandi'),
(422, 23, 1, DATEADD(HOUR, 12, DATEADD(DAY, -70, @BugunSaat)), DATEADD(DAY, -55, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(423, 36, 4, DATEADD(HOUR, 12, DATEADD(DAY, -69, @BugunSaat)), DATEADD(DAY, -55, @Bugun), DATEADD(DAY, -51, @Bugun), N'Tamamlandi'),
(424, 26, 21, DATEADD(HOUR, 12, DATEADD(DAY, -56, @BugunSaat)), DATEADD(DAY, -55, @Bugun), DATEADD(DAY, -53, @Bugun), N'Tamamlandi'),
(425, 7, 9, DATEADD(HOUR, 12, DATEADD(DAY, -69, @BugunSaat)), DATEADD(DAY, -54, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(426, 30, 12, DATEADD(HOUR, 12, DATEADD(DAY, -66, @BugunSaat)), DATEADD(DAY, -54, @Bugun), DATEADD(DAY, -49, @Bugun), N'Tamamlandi'),
(427, 40, 15, DATEADD(HOUR, 12, DATEADD(DAY, -76, @BugunSaat)), DATEADD(DAY, -54, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(428, 44, 16, DATEADD(HOUR, 12, DATEADD(DAY, -68, @BugunSaat)), DATEADD(DAY, -54, @Bugun), DATEADD(DAY, -49, @Bugun), N'Tamamlandi'),
(429, 22, 22, DATEADD(HOUR, 12, DATEADD(DAY, -75, @BugunSaat)), DATEADD(DAY, -54, @Bugun), DATEADD(DAY, -52, @Bugun), N'Tamamlandi'),
(430, 37, 17, DATEADD(HOUR, 12, DATEADD(DAY, -72, @BugunSaat)), DATEADD(DAY, -53, @Bugun), DATEADD(DAY, -50, @Bugun), N'Tamamlandi'),
(431, 24, 24, DATEADD(HOUR, 12, DATEADD(DAY, -78, @BugunSaat)), DATEADD(DAY, -53, @Bugun), DATEADD(DAY, -51, @Bugun), N'Tamamlandi'),
(432, 41, 3, DATEADD(HOUR, 12, DATEADD(DAY, -64, @BugunSaat)), DATEADD(DAY, -52, @Bugun), DATEADD(DAY, -49, @Bugun), N'Tamamlandi'),
(433, 5, 11, DATEADD(HOUR, 12, DATEADD(DAY, -57, @BugunSaat)), DATEADD(DAY, -52, @Bugun), DATEADD(DAY, -47, @Bugun), N'Tamamlandi'),
(434, 46, 23, DATEADD(HOUR, 12, DATEADD(DAY, -70, @BugunSaat)), DATEADD(DAY, -52, @Bugun), DATEADD(DAY, -48, @Bugun), N'Tamamlandi'),
(435, 14, 2, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -51, @Bugun), DATEADD(DAY, -49, @Bugun), N'Tamamlandi'),
(436, 12, 8, DATEADD(HOUR, 12, DATEADD(DAY, -57, @BugunSaat)), DATEADD(DAY, -51, @Bugun), DATEADD(DAY, -50, @Bugun), N'Tamamlandi'),
(437, 38, 20, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -51, @Bugun), DATEADD(DAY, -49, @Bugun), N'Tamamlandi'),
(438, 28, 21, DATEADD(HOUR, 12, DATEADD(DAY, -74, @BugunSaat)), DATEADD(DAY, -51, @Bugun), DATEADD(DAY, -49, @Bugun), N'Iptal'),
(439, 49, 22, DATEADD(HOUR, 12, DATEADD(DAY, -75, @BugunSaat)), DATEADD(DAY, -51, @Bugun), DATEADD(DAY, -50, @Bugun), N'Tamamlandi'),
(440, 40, 4, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -50, @Bugun), DATEADD(DAY, -46, @Bugun), N'Tamamlandi'),
(441, 7, 7, DATEADD(HOUR, 12, DATEADD(DAY, -72, @BugunSaat)), DATEADD(DAY, -50, @Bugun), DATEADD(DAY, -47, @Bugun), N'Tamamlandi'),
(442, 12, 14, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -50, @Bugun), DATEADD(DAY, -43, @Bugun), N'Tamamlandi'),
(443, 60, 8, DATEADD(HOUR, 12, DATEADD(DAY, -69, @BugunSaat)), DATEADD(DAY, -49, @Bugun), DATEADD(DAY, -46, @Bugun), N'Tamamlandi'),
(444, 14, 16, DATEADD(HOUR, 12, DATEADD(DAY, -66, @BugunSaat)), DATEADD(DAY, -49, @Bugun), DATEADD(DAY, -46, @Bugun), N'Tamamlandi'),
(445, 31, 20, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -49, @Bugun), DATEADD(DAY, -47, @Bugun), N'Tamamlandi'),
(446, 32, 2, DATEADD(HOUR, 12, DATEADD(DAY, -69, @BugunSaat)), DATEADD(DAY, -48, @Bugun), DATEADD(DAY, -41, @Bugun), N'Tamamlandi'),
(447, 15, 15, DATEADD(HOUR, 12, DATEADD(DAY, -75, @BugunSaat)), DATEADD(DAY, -48, @Bugun), DATEADD(DAY, -43, @Bugun), N'Tamamlandi'),
(448, 54, 22, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -48, @Bugun), DATEADD(DAY, -46, @Bugun), N'Tamamlandi'),
(449, 6, 1, DATEADD(HOUR, 12, DATEADD(DAY, -64, @BugunSaat)), DATEADD(DAY, -47, @Bugun), DATEADD(DAY, -45, @Bugun), N'Tamamlandi'),
(450, 49, 23, DATEADD(HOUR, 12, DATEADD(DAY, -51, @BugunSaat)), DATEADD(DAY, -47, @Bugun), DATEADD(DAY, -45, @Bugun), N'Tamamlandi'),
(451, 34, 6, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -46, @Bugun), DATEADD(DAY, -43, @Bugun), N'Tamamlandi'),
(452, 45, 18, DATEADD(HOUR, 12, DATEADD(DAY, -67, @BugunSaat)), DATEADD(DAY, -46, @Bugun), DATEADD(DAY, -44, @Bugun), N'Iptal'),
(453, 40, 21, DATEADD(HOUR, 12, DATEADD(DAY, -48, @BugunSaat)), DATEADD(DAY, -46, @Bugun), DATEADD(DAY, -45, @Bugun), N'Tamamlandi'),
(454, 25, 5, DATEADD(HOUR, 12, DATEADD(DAY, -70, @BugunSaat)), DATEADD(DAY, -45, @Bugun), DATEADD(DAY, -43, @Bugun), N'Tamamlandi'),
(455, 7, 10, DATEADD(HOUR, 12, DATEADD(DAY, -73, @BugunSaat)), DATEADD(DAY, -45, @Bugun), DATEADD(DAY, -41, @Bugun), N'Iptal'),
(456, 27, 19, DATEADD(HOUR, 12, DATEADD(DAY, -74, @BugunSaat)), DATEADD(DAY, -45, @Bugun), DATEADD(DAY, -42, @Bugun), N'Tamamlandi'),
(457, 8, 24, DATEADD(HOUR, 12, DATEADD(DAY, -53, @BugunSaat)), DATEADD(DAY, -45, @Bugun), DATEADD(DAY, -42, @Bugun), N'Tamamlandi'),
(458, 3, 4, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -44, @Bugun), DATEADD(DAY, -42, @Bugun), N'Tamamlandi'),
(459, 45, 9, DATEADD(HOUR, 12, DATEADD(DAY, -63, @BugunSaat)), DATEADD(DAY, -44, @Bugun), DATEADD(DAY, -42, @Bugun), N'Tamamlandi'),
(460, 14, 13, DATEADD(HOUR, 12, DATEADD(DAY, -55, @BugunSaat)), DATEADD(DAY, -44, @Bugun), DATEADD(DAY, -41, @Bugun), N'Tamamlandi'),
(461, 6, 21, DATEADD(HOUR, 12, DATEADD(DAY, -72, @BugunSaat)), DATEADD(DAY, -44, @Bugun), DATEADD(DAY, -42, @Bugun), N'Tamamlandi'),
(462, 24, 3, DATEADD(HOUR, 12, DATEADD(DAY, -62, @BugunSaat)), DATEADD(DAY, -43, @Bugun), DATEADD(DAY, -39, @Bugun), N'Iptal'),
(463, 16, 7, DATEADD(HOUR, 12, DATEADD(DAY, -68, @BugunSaat)), DATEADD(DAY, -43, @Bugun), DATEADD(DAY, -40, @Bugun), N'Tamamlandi'),
(464, 36, 17, DATEADD(HOUR, 12, DATEADD(DAY, -60, @BugunSaat)), DATEADD(DAY, -43, @Bugun), DATEADD(DAY, -38, @Bugun), N'Tamamlandi'),
(465, 35, 20, DATEADD(HOUR, 12, DATEADD(DAY, -53, @BugunSaat)), DATEADD(DAY, -43, @Bugun), DATEADD(DAY, -40, @Bugun), N'Tamamlandi'),
(466, 10, 22, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -43, @Bugun), DATEADD(DAY, -38, @Bugun), N'Tamamlandi'),
(467, 49, 15, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -42, @Bugun), DATEADD(DAY, -35, @Bugun), N'Iptal'),
(468, 11, 1, DATEADD(HOUR, 12, DATEADD(DAY, -57, @BugunSaat)), DATEADD(DAY, -41, @Bugun), DATEADD(DAY, -38, @Bugun), N'Tamamlandi'),
(469, 13, 12, DATEADD(HOUR, 12, DATEADD(DAY, -71, @BugunSaat)), DATEADD(DAY, -41, @Bugun), DATEADD(DAY, -34, @Bugun), N'Tamamlandi'),
(470, 42, 23, DATEADD(HOUR, 12, DATEADD(DAY, -41, @BugunSaat)), DATEADD(DAY, -40, @Bugun), DATEADD(DAY, -33, @Bugun), N'Tamamlandi'),
(471, 15, 6, DATEADD(HOUR, 12, DATEADD(DAY, -54, @BugunSaat)), DATEADD(DAY, -39, @Bugun), DATEADD(DAY, -32, @Bugun), N'Tamamlandi'),
(472, 54, 8, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -39, @Bugun), DATEADD(DAY, -38, @Bugun), N'Tamamlandi'),
(473, 53, 11, DATEADD(HOUR, 12, DATEADD(DAY, -49, @BugunSaat)), DATEADD(DAY, -39, @Bugun), DATEADD(DAY, -35, @Bugun), N'Tamamlandi'),
(474, 32, 20, DATEADD(HOUR, 12, DATEADD(DAY, -68, @BugunSaat)), DATEADD(DAY, -39, @Bugun), DATEADD(DAY, -35, @Bugun), N'Tamamlandi'),
(475, 34, 4, DATEADD(HOUR, 12, DATEADD(DAY, -64, @BugunSaat)), DATEADD(DAY, -38, @Bugun), DATEADD(DAY, -31, @Bugun), N'Tamamlandi'),
(476, 29, 16, DATEADD(HOUR, 12, DATEADD(DAY, -39, @BugunSaat)), DATEADD(DAY, -38, @Bugun), DATEADD(DAY, -35, @Bugun), N'Tamamlandi'),
(477, 7, 21, DATEADD(HOUR, 12, DATEADD(DAY, -51, @BugunSaat)), DATEADD(DAY, -38, @Bugun), DATEADD(DAY, -34, @Bugun), N'Tamamlandi'),
(478, 52, 8, DATEADD(HOUR, 12, DATEADD(DAY, -50, @BugunSaat)), DATEADD(DAY, -37, @Bugun), DATEADD(DAY, -35, @Bugun), N'Tamamlandi'),
(479, 4, 5, DATEADD(HOUR, 12, DATEADD(DAY, -62, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -33, @Bugun), N'Tamamlandi'),
(480, 25, 9, DATEADD(HOUR, 12, DATEADD(DAY, -48, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -34, @Bugun), N'Tamamlandi'),
(481, 36, 13, DATEADD(HOUR, 12, DATEADD(DAY, -49, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -29, @Bugun), N'Tamamlandi'),
(482, 44, 14, DATEADD(HOUR, 12, DATEADD(DAY, -53, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -31, @Bugun), N'Tamamlandi'),
(483, 45, 17, DATEADD(HOUR, 12, DATEADD(DAY, -43, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -34, @Bugun), N'Tamamlandi'),
(484, 17, 18, DATEADD(HOUR, 12, DATEADD(DAY, -52, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -34, @Bugun), N'Tamamlandi'),
(485, 11, 22, DATEADD(HOUR, 12, DATEADD(DAY, -47, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -33, @Bugun), N'Tamamlandi'),
(486, 22, 24, DATEADD(HOUR, 12, DATEADD(DAY, -65, @BugunSaat)), DATEADD(DAY, -36, @Bugun), DATEADD(DAY, -29, @Bugun), N'Tamamlandi'),
(487, 57, 2, DATEADD(HOUR, 12, DATEADD(DAY, -43, @BugunSaat)), DATEADD(DAY, -35, @Bugun), DATEADD(DAY, -31, @Bugun), N'Tamamlandi'),
(488, 55, 19, DATEADD(HOUR, 12, DATEADD(DAY, -54, @BugunSaat)), DATEADD(DAY, -35, @Bugun), DATEADD(DAY, -34, @Bugun), N'Tamamlandi'),
(489, 23, 7, DATEADD(HOUR, 12, DATEADD(DAY, -61, @BugunSaat)), DATEADD(DAY, -34, @Bugun), DATEADD(DAY, -33, @Bugun), N'Tamamlandi'),
(490, 20, 8, DATEADD(HOUR, 12, DATEADD(DAY, -35, @BugunSaat)), DATEADD(DAY, -34, @Bugun), DATEADD(DAY, -27, @Bugun), N'Iptal'),
(491, 27, 9, DATEADD(HOUR, 12, DATEADD(DAY, -42, @BugunSaat)), DATEADD(DAY, -33, @Bugun), DATEADD(DAY, -30, @Bugun), N'Tamamlandi'),
(492, 3, 10, DATEADD(HOUR, 12, DATEADD(DAY, -57, @BugunSaat)), DATEADD(DAY, -33, @Bugun), DATEADD(DAY, -31, @Bugun), N'Tamamlandi'),
(493, 9, 16, DATEADD(HOUR, 12, DATEADD(DAY, -42, @BugunSaat)), DATEADD(DAY, -33, @Bugun), DATEADD(DAY, -31, @Bugun), N'Tamamlandi'),
(494, 50, 3, DATEADD(HOUR, 12, DATEADD(DAY, -49, @BugunSaat)), DATEADD(DAY, -32, @Bugun), DATEADD(DAY, -29, @Bugun), N'Iptal'),
(495, 24, 20, DATEADD(HOUR, 12, DATEADD(DAY, -40, @BugunSaat)), DATEADD(DAY, -32, @Bugun), DATEADD(DAY, -29, @Bugun), N'Tamamlandi'),
(496, 25, 16, DATEADD(HOUR, 12, DATEADD(DAY, -49, @BugunSaat)), DATEADD(DAY, -31, @Bugun), DATEADD(DAY, -29, @Bugun), N'Tamamlandi'),
(497, 35, 22, DATEADD(HOUR, 12, DATEADD(DAY, -36, @BugunSaat)), DATEADD(DAY, -31, @Bugun), DATEADD(DAY, -26, @Bugun), N'Tamamlandi'),
(498, 31, 1, DATEADD(HOUR, 12, DATEADD(DAY, -50, @BugunSaat)), DATEADD(DAY, -30, @Bugun), DATEADD(DAY, -23, @Bugun), N'Iptal'),
(499, 54, 7, DATEADD(HOUR, 12, DATEADD(DAY, -33, @BugunSaat)), DATEADD(DAY, -30, @Bugun), DATEADD(DAY, -28, @Bugun), N'Tamamlandi'),
(500, 34, 10, DATEADD(HOUR, 12, DATEADD(DAY, -46, @BugunSaat)), DATEADD(DAY, -30, @Bugun), DATEADD(DAY, -26, @Bugun), N'Tamamlandi'),
(501, 48, 11, DATEADD(HOUR, 12, DATEADD(DAY, -36, @BugunSaat)), DATEADD(DAY, -30, @Bugun), DATEADD(DAY, -29, @Bugun), N'Tamamlandi'),
(502, 39, 15, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -30, @Bugun), DATEADD(DAY, -28, @Bugun), N'Tamamlandi'),
(503, 60, 2, DATEADD(HOUR, 12, DATEADD(DAY, -59, @BugunSaat)), DATEADD(DAY, -29, @Bugun), DATEADD(DAY, -27, @Bugun), N'Tamamlandi'),
(504, 49, 5, DATEADD(HOUR, 12, DATEADD(DAY, -36, @BugunSaat)), DATEADD(DAY, -29, @Bugun), DATEADD(DAY, -27, @Bugun), N'Tamamlandi'),
(505, 50, 9, DATEADD(HOUR, 12, DATEADD(DAY, -50, @BugunSaat)), DATEADD(DAY, -29, @Bugun), DATEADD(DAY, -27, @Bugun), N'Tamamlandi'),
(506, 12, 17, DATEADD(HOUR, 12, DATEADD(DAY, -33, @BugunSaat)), DATEADD(DAY, -29, @Bugun), DATEADD(DAY, -22, @Bugun), N'Tamamlandi'),
(507, 36, 18, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, -29, @Bugun), DATEADD(DAY, -28, @Bugun), N'Tamamlandi'),
(508, 8, 3, DATEADD(HOUR, 12, DATEADD(DAY, -44, @BugunSaat)), DATEADD(DAY, -28, @Bugun), DATEADD(DAY, -25, @Bugun), N'Tamamlandi'),
(509, 13, 6, DATEADD(HOUR, 12, DATEADD(DAY, -48, @BugunSaat)), DATEADD(DAY, -28, @Bugun), DATEADD(DAY, -25, @Bugun), N'Tamamlandi'),
(510, 7, 12, DATEADD(HOUR, 12, DATEADD(DAY, -34, @BugunSaat)), DATEADD(DAY, -28, @Bugun), DATEADD(DAY, -24, @Bugun), N'Tamamlandi'),
(511, 54, 21, DATEADD(HOUR, 12, DATEADD(DAY, -47, @BugunSaat)), DATEADD(DAY, -28, @Bugun), DATEADD(DAY, -23, @Bugun), N'Tamamlandi'),
(512, 37, 2, DATEADD(HOUR, 12, DATEADD(DAY, -56, @BugunSaat)), DATEADD(DAY, -27, @Bugun), DATEADD(DAY, -26, @Bugun), N'Iptal'),
(513, 55, 15, DATEADD(HOUR, 12, DATEADD(DAY, -44, @BugunSaat)), DATEADD(DAY, -27, @Bugun), DATEADD(DAY, -20, @Bugun), N'Tamamlandi'),
(514, 6, 11, DATEADD(HOUR, 12, DATEADD(DAY, -52, @BugunSaat)), DATEADD(DAY, -26, @Bugun), DATEADD(DAY, -23, @Bugun), N'Tamamlandi'),
(515, 59, 16, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, -26, @Bugun), DATEADD(DAY, -24, @Bugun), N'Tamamlandi'),
(516, 9, 19, DATEADD(HOUR, 12, DATEADD(DAY, -55, @BugunSaat)), DATEADD(DAY, -26, @Bugun), DATEADD(DAY, -24, @Bugun), N'Tamamlandi'),
(517, 10, 20, DATEADD(HOUR, 12, DATEADD(DAY, -40, @BugunSaat)), DATEADD(DAY, -26, @Bugun), DATEADD(DAY, -23, @Bugun), N'Tamamlandi'),
(518, 38, 23, DATEADD(HOUR, 12, DATEADD(DAY, -49, @BugunSaat)), DATEADD(DAY, -26, @Bugun), DATEADD(DAY, -19, @Bugun), N'Tamamlandi'),
(519, 3, 24, DATEADD(HOUR, 12, DATEADD(DAY, -52, @BugunSaat)), DATEADD(DAY, -26, @Bugun), DATEADD(DAY, -24, @Bugun), N'Tamamlandi'),
(520, 32, 4, DATEADD(HOUR, 12, DATEADD(DAY, -30, @BugunSaat)), DATEADD(DAY, -24, @Bugun), DATEADD(DAY, -22, @Bugun), N'Tamamlandi'),
(521, 8, 13, DATEADD(HOUR, 12, DATEADD(DAY, -49, @BugunSaat)), DATEADD(DAY, -24, @Bugun), DATEADD(DAY, -23, @Bugun), N'Tamamlandi'),
(522, 26, 14, DATEADD(HOUR, 12, DATEADD(DAY, -34, @BugunSaat)), DATEADD(DAY, -24, @Bugun), DATEADD(DAY, -20, @Bugun), N'Tamamlandi'),
(523, 3, 18, DATEADD(HOUR, 12, DATEADD(DAY, -39, @BugunSaat)), DATEADD(DAY, -24, @Bugun), DATEADD(DAY, -22, @Bugun), N'Tamamlandi'),
(524, 11, 2, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -23, @Bugun), DATEADD(DAY, -16, @Bugun), N'Tamamlandi'),
(525, 1, 7, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, -23, @Bugun), DATEADD(DAY, -16, @Bugun), N'Tamamlandi'),
(526, 37, 19, DATEADD(HOUR, 12, DATEADD(DAY, -42, @BugunSaat)), DATEADD(DAY, -23, @Bugun), DATEADD(DAY, -20, @Bugun), N'Tamamlandi'),
(527, 46, 24, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -23, @Bugun), DATEADD(DAY, -20, @Bugun), N'Tamamlandi'),
(528, 43, 8, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, -22, @Bugun), DATEADD(DAY, -18, @Bugun), N'Tamamlandi'),
(529, 23, 22, DATEADD(HOUR, 12, DATEADD(DAY, -51, @BugunSaat)), DATEADD(DAY, -22, @Bugun), DATEADD(DAY, -20, @Bugun), N'Tamamlandi'),
(530, 6, 4, DATEADD(HOUR, 12, DATEADD(DAY, -22, @BugunSaat)), DATEADD(DAY, -21, @Bugun), DATEADD(DAY, -18, @Bugun), N'Iptal'),
(531, 5, 10, DATEADD(HOUR, 12, DATEADD(DAY, -40, @BugunSaat)), DATEADD(DAY, -21, @Bugun), DATEADD(DAY, -20, @Bugun), N'Tamamlandi'),
(532, 35, 11, DATEADD(HOUR, 12, DATEADD(DAY, -44, @BugunSaat)), DATEADD(DAY, -21, @Bugun), DATEADD(DAY, -17, @Bugun), N'Tamamlandi'),
(533, 42, 3, DATEADD(HOUR, 12, DATEADD(DAY, -33, @BugunSaat)), DATEADD(DAY, -20, @Bugun), DATEADD(DAY, -17, @Bugun), N'Tamamlandi'),
(534, 18, 13, DATEADD(HOUR, 12, DATEADD(DAY, -37, @BugunSaat)), DATEADD(DAY, -20, @Bugun), DATEADD(DAY, -15, @Bugun), N'Tamamlandi'),
(535, 46, 15, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, -20, @Bugun), DATEADD(DAY, -18, @Bugun), N'Tamamlandi'),
(536, 56, 18, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, -20, @Bugun), DATEADD(DAY, -18, @Bugun), N'Tamamlandi'),
(537, 10, 5, DATEADD(HOUR, 12, DATEADD(DAY, -43, @BugunSaat)), DATEADD(DAY, -19, @Bugun), DATEADD(DAY, -15, @Bugun), N'Tamamlandi'),
(538, 21, 9, DATEADD(HOUR, 12, DATEADD(DAY, -37, @BugunSaat)), DATEADD(DAY, -19, @Bugun), DATEADD(DAY, -12, @Bugun), N'Tamamlandi'),
(539, 55, 1, DATEADD(HOUR, 12, DATEADD(DAY, -42, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -14, @Bugun), N'Tamamlandi'),
(540, 5, 6, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -17, @Bugun), N'Iptal'),
(541, 40, 12, DATEADD(HOUR, 12, DATEADD(DAY, -45, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -16, @Bugun), N'Tamamlandi'),
(542, 46, 15, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -13, @Bugun), N'Tamamlandi'),
(543, 32, 18, DATEADD(HOUR, 12, DATEADD(DAY, -45, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -16, @Bugun), N'Tamamlandi'),
(544, 22, 19, DATEADD(HOUR, 12, DATEADD(DAY, -44, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -15, @Bugun), N'Tamamlandi'),
(545, 3, 21, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -14, @Bugun), N'Tamamlandi'),
(546, 33, 23, DATEADD(HOUR, 12, DATEADD(DAY, -39, @BugunSaat)), DATEADD(DAY, -18, @Bugun), DATEADD(DAY, -14, @Bugun), N'Tamamlandi'),
(547, 45, 10, DATEADD(HOUR, 12, DATEADD(DAY, -38, @BugunSaat)), DATEADD(DAY, -17, @Bugun), DATEADD(DAY, -15, @Bugun), N'Tamamlandi'),
(548, 16, 16, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -17, @Bugun), DATEADD(DAY, -15, @Bugun), N'Iptal'),
(549, 47, 2, DATEADD(HOUR, 12, DATEADD(DAY, -41, @BugunSaat)), DATEADD(DAY, -16, @Bugun), DATEADD(DAY, -12, @Bugun), N'Tamamlandi'),
(550, 12, 24, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, -16, @Bugun), DATEADD(DAY, -14, @Bugun), N'Tamamlandi'),
(551, 44, 4, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -15, @Bugun), DATEADD(DAY, -14, @Bugun), N'Iptal'),
(552, 16, 7, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, -15, @Bugun), DATEADD(DAY, -12, @Bugun), N'Tamamlandi'),
(553, 28, 17, DATEADD(HOUR, 12, DATEADD(DAY, -36, @BugunSaat)), DATEADD(DAY, -15, @Bugun), DATEADD(DAY, -12, @Bugun), N'Tamamlandi'),
(554, 13, 20, DATEADD(HOUR, 12, DATEADD(DAY, -37, @BugunSaat)), DATEADD(DAY, -15, @Bugun), DATEADD(DAY, -14, @Bugun), N'Iptal'),
(555, 19, 22, DATEADD(HOUR, 12, DATEADD(DAY, -34, @BugunSaat)), DATEADD(DAY, -15, @Bugun), DATEADD(DAY, -13, @Bugun), N'Tamamlandi'),
(556, 43, 14, DATEADD(HOUR, 12, DATEADD(DAY, -37, @BugunSaat)), DATEADD(DAY, -14, @Bugun), DATEADD(DAY, -10, @Bugun), N'Iptal'),
(557, 54, 20, DATEADD(HOUR, 12, DATEADD(DAY, -39, @BugunSaat)), DATEADD(DAY, -14, @Bugun), DATEADD(DAY, -12, @Bugun), N'Tamamlandi'),
(558, 23, 6, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, -13, @Bugun), DATEADD(DAY, -11, @Bugun), N'Tamamlandi'),
(559, 8, 19, DATEADD(HOUR, 12, DATEADD(DAY, -38, @BugunSaat)), DATEADD(DAY, -13, @Bugun), DATEADD(DAY, -10, @Bugun), N'Tamamlandi'),
(560, 13, 23, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, -13, @Bugun), DATEADD(DAY, -10, @Bugun), N'Tamamlandi'),
(561, 40, 4, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, -12, @Bugun), DATEADD(DAY, -11, @Bugun), N'Tamamlandi'),
(562, 17, 7, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, -12, @Bugun), DATEADD(DAY, -9, @Bugun), N'Tamamlandi'),
(563, 48, 11, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, -11, @Bugun), DATEADD(DAY, -9, @Bugun), N'Tamamlandi'),
(564, 53, 17, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, -11, @Bugun), DATEADD(DAY, -7, @Bugun), N'Tamamlandi'),
(565, 8, 8, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, -10, @Bugun), DATEADD(DAY, -9, @Bugun), N'Iptal'),
(566, 16, 13, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, -10, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(567, 3, 19, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, -10, @Bugun), DATEADD(DAY, -5, @Bugun), N'Tamamlandi'),
(568, 59, 24, DATEADD(HOUR, 12, DATEADD(DAY, -34, @BugunSaat)), DATEADD(DAY, -10, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(569, 46, 3, DATEADD(HOUR, 12, DATEADD(DAY, -36, @BugunSaat)), DATEADD(DAY, -9, @Bugun), DATEADD(DAY, -5, @Bugun), N'Tamamlandi'),
(570, 40, 8, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -9, @Bugun), DATEADD(DAY, -6, @Bugun), N'Tamamlandi'),
(571, 45, 9, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, -9, @Bugun), DATEADD(DAY, -6, @Bugun), N'Tamamlandi'),
(572, 43, 11, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, -9, @Bugun), DATEADD(DAY, -6, @Bugun), N'Tamamlandi'),
(573, 19, 12, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, -9, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(574, 48, 5, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, -8, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(575, 44, 14, DATEADD(HOUR, 12, DATEADD(DAY, -16, @BugunSaat)), DATEADD(DAY, -8, @Bugun), DATEADD(DAY, -6, @Bugun), N'Tamamlandi'),
(576, 47, 18, DATEADD(HOUR, 12, DATEADD(DAY, -16, @BugunSaat)), DATEADD(DAY, -8, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(577, 27, 21, DATEADD(HOUR, 12, DATEADD(DAY, -37, @BugunSaat)), DATEADD(DAY, -8, @Bugun), DATEADD(DAY, -5, @Bugun), N'Tamamlandi'),
(578, 20, 2, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(579, 5, 6, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -5, @Bugun), N'Tamamlandi'),
(580, 35, 10, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(581, 58, 15, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(582, 32, 16, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -2, @Bugun), N'Tamamlandi'),
(583, 60, 17, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(584, 15, 20, DATEADD(HOUR, 12, DATEADD(DAY, -30, @BugunSaat)), DATEADD(DAY, -7, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(585, 37, 1, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, -6, @Bugun), DATEADD(DAY, -4, @Bugun), N'Tamamlandi'),
(586, 36, 11, DATEADD(HOUR, 12, DATEADD(DAY, -34, @BugunSaat)), DATEADD(DAY, -6, @Bugun), DATEADD(DAY, -1, @Bugun), N'Iptal'),
(587, 1, 22, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, -6, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(588, 57, 4, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, -5, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(589, 6, 23, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, -5, @Bugun), DATEADD(DAY, -3, @Bugun), N'Tamamlandi'),
(590, 56, 8, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, -4, @Bugun), DATEADD(DAY, 0, @Bugun), N'Onaylandi'),
(591, 53, 3, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, -3, @Bugun), DATEADD(DAY, 4, @Bugun), N'Onaylandi'),
(592, 54, 4, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, -3, @Bugun), DATEADD(DAY, -1, @Bugun), N'Tamamlandi'),
(593, 15, 7, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, -3, @Bugun), DATEADD(DAY, 0, @Bugun), N'Onaylandi'),
(594, 60, 9, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, -3, @Bugun), DATEADD(DAY, 4, @Bugun), N'Onaylandi'),
(595, 23, 10, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, -3, @Bugun), DATEADD(DAY, -1, @Bugun), N'Tamamlandi'),
(596, 22, 14, DATEADD(HOUR, 12, DATEADD(DAY, -32, @BugunSaat)), DATEADD(DAY, -3, @Bugun), DATEADD(DAY, 0, @Bugun), N'Onaylandi'),
(597, 44, 20, DATEADD(HOUR, 12, DATEADD(DAY, -30, @BugunSaat)), DATEADD(DAY, -2, @Bugun), DATEADD(DAY, 4, @Bugun), N'Onaylandi'),
(598, 38, 2, DATEADD(HOUR, 12, DATEADD(DAY, -6, @BugunSaat)), DATEADD(DAY, -1, @Bugun), DATEADD(DAY, 0, @Bugun), N'Onaylandi'),
(599, 12, 15, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, -1, @Bugun), DATEADD(DAY, 2, @Bugun), N'Onaylandi'),
(600, 59, 19, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, -1, @Bugun), DATEADD(DAY, 2, @Bugun), N'Onaylandi'),
(601, 40, 1, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 0, @Bugun), DATEADD(DAY, 2, @Bugun), N'Onaylandi'),
(602, 33, 7, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 0, @Bugun), DATEADD(DAY, 5, @Bugun), N'Onaylandi'),
(603, 10, 13, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 0, @Bugun), DATEADD(DAY, 1, @Bugun), N'Onaylandi'),
(604, 36, 2, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 2, @Bugun), DATEADD(DAY, 6, @Bugun), N'Beklemede'),
(605, 14, 13, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, 2, @Bugun), DATEADD(DAY, 6, @Bugun), N'Onaylandi'),
(606, 9, 14, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, 3, @Bugun), DATEADD(DAY, 6, @Bugun), N'Iptal'),
(607, 51, 19, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 3, @Bugun), DATEADD(DAY, 5, @Bugun), N'Beklemede'),
(608, 30, 21, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 3, @Bugun), DATEADD(DAY, 4, @Bugun), N'Beklemede'),
(609, 30, 8, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 4, @Bugun), DATEADD(DAY, 6, @Bugun), N'Onaylandi'),
(610, 44, 22, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, 4, @Bugun), DATEADD(DAY, 5, @Bugun), N'Onaylandi'),
(611, 28, 5, DATEADD(HOUR, 12, DATEADD(DAY, -2, @BugunSaat)), DATEADD(DAY, 5, @Bugun), DATEADD(DAY, 9, @Bugun), N'Onaylandi'),
(612, 56, 6, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 5, @Bugun), DATEADD(DAY, 9, @Bugun), N'Onaylandi'),
(613, 50, 12, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 5, @Bugun), DATEADD(DAY, 6, @Bugun), N'Onaylandi'),
(614, 35, 15, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 5, @Bugun), DATEADD(DAY, 7, @Bugun), N'Onaylandi'),
(615, 25, 16, DATEADD(HOUR, 12, DATEADD(DAY, -14, @BugunSaat)), DATEADD(DAY, 5, @Bugun), DATEADD(DAY, 12, @Bugun), N'Beklemede'),
(616, 37, 1, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 6, @Bugun), DATEADD(DAY, 11, @Bugun), N'Onaylandi'),
(617, 46, 4, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 6, @Bugun), DATEADD(DAY, 8, @Bugun), N'Onaylandi'),
(618, 38, 22, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, 6, @Bugun), DATEADD(DAY, 13, @Bugun), N'Onaylandi'),
(619, 36, 23, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 6, @Bugun), DATEADD(DAY, 13, @Bugun), N'Iptal'),
(620, 12, 10, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, 7, @Bugun), DATEADD(DAY, 14, @Bugun), N'Onaylandi'),
(621, 29, 17, DATEADD(HOUR, 12, DATEADD(DAY, -4, @BugunSaat)), DATEADD(DAY, 7, @Bugun), DATEADD(DAY, 14, @Bugun), N'Onaylandi'),
(622, 55, 9, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 8, @Bugun), DATEADD(DAY, 15, @Bugun), N'Onaylandi'),
(623, 17, 11, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 8, @Bugun), DATEADD(DAY, 11, @Bugun), N'Onaylandi'),
(624, 32, 13, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 8, @Bugun), DATEADD(DAY, 11, @Bugun), N'Onaylandi'),
(625, 14, 18, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, 8, @Bugun), DATEADD(DAY, 11, @Bugun), N'Onaylandi'),
(626, 46, 20, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 8, @Bugun), DATEADD(DAY, 10, @Bugun), N'Onaylandi'),
(627, 43, 12, DATEADD(HOUR, 12, DATEADD(DAY, -14, @BugunSaat)), DATEADD(DAY, 9, @Bugun), DATEADD(DAY, 16, @Bugun), N'Iptal'),
(628, 47, 14, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 9, @Bugun), DATEADD(DAY, 14, @Bugun), N'Onaylandi'),
(629, 27, 3, DATEADD(HOUR, 12, DATEADD(DAY, -14, @BugunSaat)), DATEADD(DAY, 10, @Bugun), DATEADD(DAY, 17, @Bugun), N'Iptal'),
(630, 1, 4, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, 10, @Bugun), DATEADD(DAY, 12, @Bugun), N'Onaylandi'),
(631, 53, 7, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, 10, @Bugun), DATEADD(DAY, 12, @Bugun), N'Beklemede'),
(632, 34, 6, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, 11, @Bugun), DATEADD(DAY, 16, @Bugun), N'Onaylandi'),
(633, 6, 21, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 11, @Bugun), DATEADD(DAY, 18, @Bugun), N'Onaylandi'),
(634, 15, 11, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 12, @Bugun), DATEADD(DAY, 13, @Bugun), N'Onaylandi'),
(635, 49, 19, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, 12, @Bugun), DATEADD(DAY, 14, @Bugun), N'Beklemede'),
(636, 56, 20, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 12, @Bugun), DATEADD(DAY, 14, @Bugun), N'Beklemede'),
(637, 16, 1, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 13, @Bugun), DATEADD(DAY, 15, @Bugun), N'Beklemede'),
(638, 14, 8, DATEADD(HOUR, 12, DATEADD(DAY, -4, @BugunSaat)), DATEADD(DAY, 14, @Bugun), DATEADD(DAY, 16, @Bugun), N'Onaylandi'),
(639, 23, 16, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, 14, @Bugun), DATEADD(DAY, 15, @Bugun), N'Onaylandi'),
(640, 35, 18, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 14, @Bugun), DATEADD(DAY, 18, @Bugun), N'Onaylandi'),
(641, 28, 2, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 15, @Bugun), DATEADD(DAY, 20, @Bugun), N'Beklemede'),
(642, 29, 4, DATEADD(HOUR, 12, DATEADD(DAY, -22, @BugunSaat)), DATEADD(DAY, 15, @Bugun), DATEADD(DAY, 18, @Bugun), N'Onaylandi'),
(643, 13, 5, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 15, @Bugun), DATEADD(DAY, 20, @Bugun), N'Iptal'),
(644, 3, 10, DATEADD(HOUR, 12, DATEADD(DAY, -30, @BugunSaat)), DATEADD(DAY, 15, @Bugun), DATEADD(DAY, 16, @Bugun), N'Onaylandi'),
(645, 55, 15, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, 15, @Bugun), DATEADD(DAY, 20, @Bugun), N'Onaylandi'),
(646, 31, 7, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, 16, @Bugun), DATEADD(DAY, 21, @Bugun), N'Onaylandi'),
(647, 45, 11, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 16, @Bugun), DATEADD(DAY, 17, @Bugun), N'Onaylandi'),
(648, 56, 10, DATEADD(HOUR, 12, DATEADD(DAY, -6, @BugunSaat)), DATEADD(DAY, 17, @Bugun), DATEADD(DAY, 19, @Bugun), N'Beklemede'),
(649, 30, 13, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, 17, @Bugun), DATEADD(DAY, 20, @Bugun), N'Onaylandi'),
(650, 7, 17, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 17, @Bugun), DATEADD(DAY, 21, @Bugun), N'Iptal'),
(651, 50, 23, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 17, @Bugun), DATEADD(DAY, 19, @Bugun), N'Onaylandi'),
(652, 2, 12, DATEADD(HOUR, 12, DATEADD(DAY, -6, @BugunSaat)), DATEADD(DAY, 18, @Bugun), DATEADD(DAY, 22, @Bugun), N'Onaylandi'),
(653, 37, 19, DATEADD(HOUR, 12, DATEADD(DAY, -15, @BugunSaat)), DATEADD(DAY, 18, @Bugun), DATEADD(DAY, 20, @Bugun), N'Beklemede'),
(654, 47, 20, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 18, @Bugun), DATEADD(DAY, 20, @Bugun), N'Onaylandi'),
(655, 27, 14, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 19, @Bugun), DATEADD(DAY, 20, @Bugun), N'Onaylandi'),
(656, 60, 22, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 19, @Bugun), DATEADD(DAY, 22, @Bugun), N'Iptal'),
(657, 48, 1, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, 20, @Bugun), DATEADD(DAY, 22, @Bugun), N'Onaylandi'),
(658, 8, 6, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, 20, @Bugun), DATEADD(DAY, 21, @Bugun), N'Onaylandi'),
(659, 43, 21, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 20, @Bugun), DATEADD(DAY, 21, @Bugun), N'Onaylandi'),
(660, 30, 3, DATEADD(HOUR, 12, DATEADD(DAY, -4, @BugunSaat)), DATEADD(DAY, 21, @Bugun), DATEADD(DAY, 24, @Bugun), N'Onaylandi'),
(661, 54, 8, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, 21, @Bugun), DATEADD(DAY, 23, @Bugun), N'Onaylandi'),
(662, 14, 9, DATEADD(HOUR, 12, DATEADD(DAY, -22, @BugunSaat)), DATEADD(DAY, 21, @Bugun), DATEADD(DAY, 26, @Bugun), N'Onaylandi'),
(663, 51, 16, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 21, @Bugun), DATEADD(DAY, 22, @Bugun), N'Onaylandi'),
(664, 50, 18, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 21, @Bugun), DATEADD(DAY, 22, @Bugun), N'Beklemede'),
(665, 9, 23, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 21, @Bugun), DATEADD(DAY, 28, @Bugun), N'Beklemede'),
(666, 57, 7, DATEADD(HOUR, 12, DATEADD(DAY, -30, @BugunSaat)), DATEADD(DAY, 22, @Bugun), DATEADD(DAY, 26, @Bugun), N'Beklemede'),
(667, 59, 14, DATEADD(HOUR, 12, DATEADD(DAY, -4, @BugunSaat)), DATEADD(DAY, 22, @Bugun), DATEADD(DAY, 23, @Bugun), N'Onaylandi'),
(668, 25, 1, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, 23, @Bugun), DATEADD(DAY, 25, @Bugun), N'Onaylandi'),
(669, 22, 6, DATEADD(HOUR, 12, DATEADD(DAY, -25, @BugunSaat)), DATEADD(DAY, 23, @Bugun), DATEADD(DAY, 26, @Bugun), N'Beklemede'),
(670, 51, 11, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 23, @Bugun), DATEADD(DAY, 27, @Bugun), N'Beklemede'),
(671, 46, 15, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 23, @Bugun), DATEADD(DAY, 26, @Bugun), N'Beklemede'),
(672, 54, 4, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, 24, @Bugun), DATEADD(DAY, 27, @Bugun), N'Onaylandi'),
(673, 7, 12, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 24, @Bugun), DATEADD(DAY, 27, @Bugun), N'Beklemede'),
(674, 1, 19, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 24, @Bugun), DATEADD(DAY, 29, @Bugun), N'Onaylandi'),
(675, 40, 10, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 25, @Bugun), DATEADD(DAY, 27, @Bugun), N'Onaylandi'),
(676, 39, 16, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 25, @Bugun), DATEADD(DAY, 32, @Bugun), N'Onaylandi'),
(677, 44, 21, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, 25, @Bugun), DATEADD(DAY, 26, @Bugun), N'Onaylandi'),
(678, 34, 5, DATEADD(HOUR, 12, DATEADD(DAY, -2, @BugunSaat)), DATEADD(DAY, 26, @Bugun), DATEADD(DAY, 27, @Bugun), N'Beklemede'),
(679, 8, 1, DATEADD(HOUR, 12, DATEADD(DAY, -5, @BugunSaat)), DATEADD(DAY, 27, @Bugun), DATEADD(DAY, 31, @Bugun), N'Beklemede'),
(680, 29, 14, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 27, @Bugun), DATEADD(DAY, 32, @Bugun), N'Beklemede'),
(681, 32, 18, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, 27, @Bugun), DATEADD(DAY, 30, @Bugun), N'Onaylandi'),
(682, 5, 22, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 27, @Bugun), DATEADD(DAY, 29, @Bugun), N'Onaylandi'),
(683, 25, 9, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, 28, @Bugun), DATEADD(DAY, 33, @Bugun), N'Onaylandi'),
(684, 33, 13, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 28, @Bugun), DATEADD(DAY, 31, @Bugun), N'Onaylandi'),
(685, 24, 17, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 28, @Bugun), DATEADD(DAY, 33, @Bugun), N'Onaylandi'),
(686, 43, 2, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 29, @Bugun), DATEADD(DAY, 32, @Bugun), N'Beklemede'),
(687, 14, 8, DATEADD(HOUR, 12, DATEADD(DAY, -2, @BugunSaat)), DATEADD(DAY, 29, @Bugun), DATEADD(DAY, 33, @Bugun), N'Iptal'),
(688, 56, 12, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 29, @Bugun), DATEADD(DAY, 31, @Bugun), N'Beklemede'),
(689, 26, 20, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 29, @Bugun), DATEADD(DAY, 31, @Bugun), N'Onaylandi'),
(690, 44, 5, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, 30, @Bugun), DATEADD(DAY, 34, @Bugun), N'Onaylandi'),
(691, 31, 21, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, 30, @Bugun), DATEADD(DAY, 32, @Bugun), N'Onaylandi'),
(692, 11, 10, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 31, @Bugun), DATEADD(DAY, 35, @Bugun), N'Onaylandi'),
(693, 37, 18, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 31, @Bugun), DATEADD(DAY, 38, @Bugun), N'Beklemede'),
(694, 5, 12, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 32, @Bugun), DATEADD(DAY, 34, @Bugun), N'Onaylandi'),
(695, 15, 19, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, 32, @Bugun), DATEADD(DAY, 34, @Bugun), N'Onaylandi'),
(696, 4, 22, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 32, @Bugun), DATEADD(DAY, 34, @Bugun), N'Beklemede'),
(697, 49, 2, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 33, @Bugun), DATEADD(DAY, 36, @Bugun), N'Onaylandi'),
(698, 60, 3, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 33, @Bugun), DATEADD(DAY, 36, @Bugun), N'Onaylandi'),
(699, 55, 7, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, 33, @Bugun), DATEADD(DAY, 37, @Bugun), N'Onaylandi'),
(700, 40, 1, DATEADD(HOUR, 12, DATEADD(DAY, -30, @BugunSaat)), DATEADD(DAY, 34, @Bugun), DATEADD(DAY, 41, @Bugun), N'Beklemede'),
(701, 4, 4, DATEADD(HOUR, 12, DATEADD(DAY, -4, @BugunSaat)), DATEADD(DAY, 34, @Bugun), DATEADD(DAY, 36, @Bugun), N'Iptal'),
(702, 31, 6, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, 34, @Bugun), DATEADD(DAY, 39, @Bugun), N'Beklemede'),
(703, 52, 5, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 35, @Bugun), DATEADD(DAY, 36, @Bugun), N'Onaylandi'),
(704, 45, 13, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, 35, @Bugun), DATEADD(DAY, 36, @Bugun), N'Onaylandi'),
(705, 22, 15, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, 35, @Bugun), DATEADD(DAY, 40, @Bugun), N'Onaylandi'),
(706, 50, 16, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 35, @Bugun), DATEADD(DAY, 37, @Bugun), N'Onaylandi'),
(707, 58, 20, DATEADD(HOUR, 12, DATEADD(DAY, -2, @BugunSaat)), DATEADD(DAY, 35, @Bugun), DATEADD(DAY, 36, @Bugun), N'Beklemede'),
(708, 29, 11, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 36, @Bugun), DATEADD(DAY, 39, @Bugun), N'Onaylandi'),
(709, 43, 23, DATEADD(HOUR, 12, DATEADD(DAY, -6, @BugunSaat)), DATEADD(DAY, 37, @Bugun), DATEADD(DAY, 39, @Bugun), N'Onaylandi'),
(710, 2, 13, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, 38, @Bugun), DATEADD(DAY, 41, @Bugun), N'Onaylandi'),
(711, 23, 21, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 38, @Bugun), DATEADD(DAY, 41, @Bugun), N'Onaylandi'),
(712, 33, 4, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 39, @Bugun), DATEADD(DAY, 41, @Bugun), N'Onaylandi'),
(713, 27, 5, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 40, @Bugun), DATEADD(DAY, 44, @Bugun), N'Beklemede'),
(714, 8, 12, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 40, @Bugun), DATEADD(DAY, 43, @Bugun), N'Beklemede'),
(715, 5, 2, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 41, @Bugun), DATEADD(DAY, 43, @Bugun), N'Onaylandi'),
(716, 12, 6, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 41, @Bugun), DATEADD(DAY, 46, @Bugun), N'Onaylandi'),
(717, 45, 9, DATEADD(HOUR, 12, DATEADD(DAY, -22, @BugunSaat)), DATEADD(DAY, 41, @Bugun), DATEADD(DAY, 46, @Bugun), N'Onaylandi'),
(718, 23, 10, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, 41, @Bugun), DATEADD(DAY, 45, @Bugun), N'Onaylandi'),
(719, 35, 14, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, 41, @Bugun), DATEADD(DAY, 44, @Bugun), N'Beklemede'),
(720, 14, 23, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 41, @Bugun), DATEADD(DAY, 44, @Bugun), N'Onaylandi'),
(721, 24, 3, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, 42, @Bugun), DATEADD(DAY, 49, @Bugun), N'Beklemede'),
(722, 11, 7, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 42, @Bugun), DATEADD(DAY, 44, @Bugun), N'Onaylandi'),
(723, 43, 8, DATEADD(HOUR, 12, DATEADD(DAY, -27, @BugunSaat)), DATEADD(DAY, 42, @Bugun), DATEADD(DAY, 43, @Bugun), N'Onaylandi'),
(724, 38, 17, DATEADD(HOUR, 12, DATEADD(DAY, -31, @BugunSaat)), DATEADD(DAY, 42, @Bugun), DATEADD(DAY, 44, @Bugun), N'Beklemede'),
(725, 9, 19, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, 42, @Bugun), DATEADD(DAY, 45, @Bugun), N'Onaylandi'),
(726, 31, 22, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 43, @Bugun), DATEADD(DAY, 48, @Bugun), N'Beklemede'),
(727, 18, 1, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 44, @Bugun), DATEADD(DAY, 46, @Bugun), N'Iptal'),
(728, 48, 16, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 44, @Bugun), DATEADD(DAY, 46, @Bugun), N'Onaylandi'),
(729, 15, 17, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 45, @Bugun), DATEADD(DAY, 47, @Bugun), N'Onaylandi'),
(730, 34, 20, DATEADD(HOUR, 12, DATEADD(DAY, -23, @BugunSaat)), DATEADD(DAY, 45, @Bugun), DATEADD(DAY, 52, @Bugun), N'Onaylandi'),
(731, 19, 7, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, 46, @Bugun), DATEADD(DAY, 51, @Bugun), N'Beklemede'),
(732, 18, 11, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 46, @Bugun), DATEADD(DAY, 49, @Bugun), N'Onaylandi'),
(733, 7, 15, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 46, @Bugun), DATEADD(DAY, 49, @Bugun), N'Onaylandi'),
(734, 45, 18, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 46, @Bugun), DATEADD(DAY, 51, @Bugun), N'Onaylandi'),
(735, 36, 23, DATEADD(HOUR, 12, DATEADD(DAY, -21, @BugunSaat)), DATEADD(DAY, 46, @Bugun), DATEADD(DAY, 49, @Bugun), N'Onaylandi'),
(736, 44, 10, DATEADD(HOUR, 12, DATEADD(DAY, -16, @BugunSaat)), DATEADD(DAY, 47, @Bugun), DATEADD(DAY, 50, @Bugun), N'Onaylandi'),
(737, 20, 14, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 47, @Bugun), DATEADD(DAY, 49, @Bugun), N'Onaylandi'),
(738, 10, 21, DATEADD(HOUR, 12, DATEADD(DAY, -22, @BugunSaat)), DATEADD(DAY, 47, @Bugun), DATEADD(DAY, 50, @Bugun), N'Beklemede'),
(739, 59, 2, DATEADD(HOUR, 12, DATEADD(DAY, -6, @BugunSaat)), DATEADD(DAY, 49, @Bugun), DATEADD(DAY, 54, @Bugun), N'Onaylandi'),
(740, 4, 4, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 49, @Bugun), DATEADD(DAY, 50, @Bugun), N'Beklemede'),
(741, 35, 9, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 49, @Bugun), DATEADD(DAY, 51, @Bugun), N'Onaylandi'),
(742, 18, 12, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, 49, @Bugun), DATEADD(DAY, 52, @Bugun), N'Onaylandi'),
(743, 8, 13, DATEADD(HOUR, 12, DATEADD(DAY, -22, @BugunSaat)), DATEADD(DAY, 49, @Bugun), DATEADD(DAY, 52, @Bugun), N'Onaylandi'),
(744, 29, 1, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, 50, @Bugun), DATEADD(DAY, 51, @Bugun), N'Onaylandi'),
(745, 17, 8, DATEADD(HOUR, 12, DATEADD(DAY, -2, @BugunSaat)), DATEADD(DAY, 50, @Bugun), DATEADD(DAY, 53, @Bugun), N'Onaylandi'),
(746, 44, 15, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 50, @Bugun), DATEADD(DAY, 53, @Bugun), N'Onaylandi'),
(747, 50, 19, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 50, @Bugun), DATEADD(DAY, 51, @Bugun), N'Beklemede'),
(748, 38, 3, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, 51, @Bugun), DATEADD(DAY, 53, @Bugun), N'Beklemede'),
(749, 3, 14, DATEADD(HOUR, 12, DATEADD(DAY, -8, @BugunSaat)), DATEADD(DAY, 51, @Bugun), DATEADD(DAY, 53, @Bugun), N'Onaylandi'),
(750, 49, 22, DATEADD(HOUR, 12, DATEADD(DAY, -13, @BugunSaat)), DATEADD(DAY, 51, @Bugun), DATEADD(DAY, 52, @Bugun), N'Onaylandi'),
(751, 28, 5, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 52, @Bugun), DATEADD(DAY, 56, @Bugun), N'Beklemede'),
(752, 9, 13, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 53, @Bugun), DATEADD(DAY, 55, @Bugun), N'Onaylandi'),
(753, 51, 18, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 53, @Bugun), DATEADD(DAY, 56, @Bugun), N'Iptal'),
(754, 5, 1, DATEADD(HOUR, 12, DATEADD(DAY, -26, @BugunSaat)), DATEADD(DAY, 54, @Bugun), DATEADD(DAY, 58, @Bugun), N'Beklemede'),
(755, 17, 9, DATEADD(HOUR, 12, DATEADD(DAY, -17, @BugunSaat)), DATEADD(DAY, 54, @Bugun), DATEADD(DAY, 57, @Bugun), N'Onaylandi'),
(756, 22, 10, DATEADD(HOUR, 12, DATEADD(DAY, -3, @BugunSaat)), DATEADD(DAY, 54, @Bugun), DATEADD(DAY, 57, @Bugun), N'Onaylandi'),
(757, 58, 21, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 54, @Bugun), DATEADD(DAY, 57, @Bugun), N'Onaylandi'),
(758, 38, 6, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 55, @Bugun), DATEADD(DAY, 57, @Bugun), N'Beklemede'),
(759, 23, 8, DATEADD(HOUR, 12, DATEADD(DAY, -10, @BugunSaat)), DATEADD(DAY, 55, @Bugun), DATEADD(DAY, 58, @Bugun), N'Beklemede'),
(760, 27, 12, DATEADD(HOUR, 12, DATEADD(DAY, -15, @BugunSaat)), DATEADD(DAY, 55, @Bugun), DATEADD(DAY, 56, @Bugun), N'Onaylandi'),
(761, 10, 16, DATEADD(HOUR, 12, DATEADD(DAY, -7, @BugunSaat)), DATEADD(DAY, 55, @Bugun), DATEADD(DAY, 59, @Bugun), N'Beklemede'),
(762, 55, 17, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, 55, @Bugun), DATEADD(DAY, 60, @Bugun), N'Beklemede'),
(763, 32, 23, DATEADD(HOUR, 12, DATEADD(DAY, -28, @BugunSaat)), DATEADD(DAY, 55, @Bugun), DATEADD(DAY, 58, @Bugun), N'Beklemede'),
(764, 27, 11, DATEADD(HOUR, 12, DATEADD(DAY, -12, @BugunSaat)), DATEADD(DAY, 57, @Bugun), DATEADD(DAY, 64, @Bugun), N'Onaylandi'),
(765, 15, 19, DATEADD(HOUR, 12, DATEADD(DAY, -24, @BugunSaat)), DATEADD(DAY, 57, @Bugun), DATEADD(DAY, 60, @Bugun), N'Onaylandi'),
(766, 1, 20, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, 57, @Bugun), DATEADD(DAY, 58, @Bugun), N'Onaylandi'),
(767, 6, 2, DATEADD(HOUR, 12, DATEADD(DAY, -20, @BugunSaat)), DATEADD(DAY, 58, @Bugun), DATEADD(DAY, 61, @Bugun), N'Beklemede'),
(768, 40, 4, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, 58, @Bugun), DATEADD(DAY, 61, @Bugun), N'Beklemede'),
(769, 48, 14, DATEADD(HOUR, 12, DATEADD(DAY, -18, @BugunSaat)), DATEADD(DAY, 58, @Bugun), DATEADD(DAY, 65, @Bugun), N'Onaylandi'),
(770, 42, 6, DATEADD(HOUR, 12, DATEADD(DAY, -14, @BugunSaat)), DATEADD(DAY, 59, @Bugun), DATEADD(DAY, 61, @Bugun), N'Onaylandi'),
(771, 57, 7, DATEADD(HOUR, 12, DATEADD(DAY, -9, @BugunSaat)), DATEADD(DAY, 59, @Bugun), DATEADD(DAY, 64, @Bugun), N'Onaylandi'),
(772, 24, 12, DATEADD(HOUR, 12, DATEADD(DAY, -19, @BugunSaat)), DATEADD(DAY, 59, @Bugun), DATEADD(DAY, 64, @Bugun), N'Onaylandi'),
(773, 52, 22, DATEADD(HOUR, 12, DATEADD(DAY, -29, @BugunSaat)), DATEADD(DAY, 59, @Bugun), DATEADD(DAY, 63, @Bugun), N'Onaylandi'),
(774, 58, 23, DATEADD(HOUR, 12, DATEADD(DAY, -11, @BugunSaat)), DATEADD(DAY, 59, @Bugun), DATEADD(DAY, 63, @Bugun), N'Onaylandi');
SET IDENTITY_INSERT dbo.Rezervasyon OFF;
SET IDENTITY_INSERT dbo.Konaklama ON;
INSERT INTO dbo.Konaklama (KonaklamaId, RezervasyonId, CheckInZamani, CheckOutZamani, Durum) VALUES
(1, 1, DATEADD(HOUR, 14, DATEADD(DAY, -186, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -179, @BugunSaat)), N'Tamamlandi'),
(2, 2, DATEADD(HOUR, 14, DATEADD(DAY, -183, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -176, @BugunSaat)), N'Tamamlandi'),
(3, 3, DATEADD(HOUR, 14, DATEADD(DAY, -182, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -179, @BugunSaat)), N'Tamamlandi'),
(4, 4, DATEADD(HOUR, 14, DATEADD(DAY, -182, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -178, @BugunSaat)), N'Tamamlandi'),
(5, 5, DATEADD(HOUR, 14, DATEADD(DAY, -180, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -178, @BugunSaat)), N'Tamamlandi'),
(6, 6, DATEADD(HOUR, 14, DATEADD(DAY, -180, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -177, @BugunSaat)), N'Tamamlandi'),
(7, 7, DATEADD(HOUR, 14, DATEADD(DAY, -179, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -178, @BugunSaat)), N'Tamamlandi'),
(8, 8, DATEADD(HOUR, 14, DATEADD(DAY, -179, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -175, @BugunSaat)), N'Tamamlandi'),
(9, 9, DATEADD(HOUR, 14, DATEADD(DAY, -179, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -176, @BugunSaat)), N'Tamamlandi'),
(10, 10, DATEADD(HOUR, 14, DATEADD(DAY, -179, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -176, @BugunSaat)), N'Tamamlandi'),
(11, 11, DATEADD(HOUR, 14, DATEADD(DAY, -178, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -175, @BugunSaat)), N'Tamamlandi'),
(12, 12, DATEADD(HOUR, 14, DATEADD(DAY, -178, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -175, @BugunSaat)), N'Tamamlandi'),
(13, 13, DATEADD(HOUR, 14, DATEADD(DAY, -178, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -174, @BugunSaat)), N'Tamamlandi'),
(14, 14, DATEADD(HOUR, 14, DATEADD(DAY, -178, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -176, @BugunSaat)), N'Tamamlandi'),
(15, 15, DATEADD(HOUR, 14, DATEADD(DAY, -178, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -174, @BugunSaat)), N'Tamamlandi'),
(16, 16, DATEADD(HOUR, 14, DATEADD(DAY, -178, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -176, @BugunSaat)), N'Tamamlandi'),
(17, 17, DATEADD(HOUR, 14, DATEADD(DAY, -177, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -170, @BugunSaat)), N'Tamamlandi'),
(18, 18, DATEADD(HOUR, 14, DATEADD(DAY, -177, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -170, @BugunSaat)), N'Tamamlandi'),
(19, 19, DATEADD(HOUR, 14, DATEADD(DAY, -177, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -176, @BugunSaat)), N'Tamamlandi'),
(20, 20, DATEADD(HOUR, 14, DATEADD(DAY, -177, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -170, @BugunSaat)), N'Tamamlandi'),
(21, 22, DATEADD(HOUR, 14, DATEADD(DAY, -176, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -173, @BugunSaat)), N'Tamamlandi'),
(22, 23, DATEADD(HOUR, 14, DATEADD(DAY, -176, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(23, 24, DATEADD(HOUR, 14, DATEADD(DAY, -176, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -175, @BugunSaat)), N'Tamamlandi'),
(24, 25, DATEADD(HOUR, 14, DATEADD(DAY, -176, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -174, @BugunSaat)), N'Tamamlandi'),
(25, 26, DATEADD(HOUR, 14, DATEADD(DAY, -176, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -171, @BugunSaat)), N'Tamamlandi'),
(26, 27, DATEADD(HOUR, 14, DATEADD(DAY, -176, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(27, 28, DATEADD(HOUR, 14, DATEADD(DAY, -175, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -173, @BugunSaat)), N'Tamamlandi'),
(28, 29, DATEADD(HOUR, 14, DATEADD(DAY, -175, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -172, @BugunSaat)), N'Tamamlandi'),
(29, 30, DATEADD(HOUR, 14, DATEADD(DAY, -175, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -173, @BugunSaat)), N'Tamamlandi'),
(30, 31, DATEADD(HOUR, 14, DATEADD(DAY, -174, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -171, @BugunSaat)), N'Tamamlandi'),
(31, 33, DATEADD(HOUR, 14, DATEADD(DAY, -174, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -173, @BugunSaat)), N'Tamamlandi'),
(32, 34, DATEADD(HOUR, 14, DATEADD(DAY, -173, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -168, @BugunSaat)), N'Tamamlandi'),
(33, 35, DATEADD(HOUR, 14, DATEADD(DAY, -173, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -170, @BugunSaat)), N'Tamamlandi'),
(34, 37, DATEADD(HOUR, 14, DATEADD(DAY, -172, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(35, 38, DATEADD(HOUR, 14, DATEADD(DAY, -172, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(36, 39, DATEADD(HOUR, 14, DATEADD(DAY, -172, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -165, @BugunSaat)), N'Tamamlandi'),
(37, 40, DATEADD(HOUR, 14, DATEADD(DAY, -171, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(38, 41, DATEADD(HOUR, 14, DATEADD(DAY, -171, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(39, 42, DATEADD(HOUR, 14, DATEADD(DAY, -170, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -169, @BugunSaat)), N'Tamamlandi'),
(40, 44, DATEADD(HOUR, 14, DATEADD(DAY, -169, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -165, @BugunSaat)), N'Tamamlandi'),
(41, 45, DATEADD(HOUR, 14, DATEADD(DAY, -169, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -168, @BugunSaat)), N'Tamamlandi'),
(42, 46, DATEADD(HOUR, 14, DATEADD(DAY, -169, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -165, @BugunSaat)), N'Tamamlandi'),
(43, 49, DATEADD(HOUR, 14, DATEADD(DAY, -168, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -167, @BugunSaat)), N'Tamamlandi'),
(44, 50, DATEADD(HOUR, 14, DATEADD(DAY, -168, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -166, @BugunSaat)), N'Tamamlandi'),
(45, 51, DATEADD(HOUR, 14, DATEADD(DAY, -168, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -163, @BugunSaat)), N'Tamamlandi'),
(46, 52, DATEADD(HOUR, 14, DATEADD(DAY, -167, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -165, @BugunSaat)), N'Tamamlandi'),
(47, 53, DATEADD(HOUR, 14, DATEADD(DAY, -167, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -165, @BugunSaat)), N'Tamamlandi'),
(48, 54, DATEADD(HOUR, 14, DATEADD(DAY, -166, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -165, @BugunSaat)), N'Tamamlandi'),
(49, 55, DATEADD(HOUR, 14, DATEADD(DAY, -166, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -159, @BugunSaat)), N'Tamamlandi'),
(50, 56, DATEADD(HOUR, 14, DATEADD(DAY, -166, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -162, @BugunSaat)), N'Tamamlandi'),
(51, 57, DATEADD(HOUR, 14, DATEADD(DAY, -166, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -163, @BugunSaat)), N'Tamamlandi'),
(52, 58, DATEADD(HOUR, 14, DATEADD(DAY, -166, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -159, @BugunSaat)), N'Tamamlandi'),
(53, 59, DATEADD(HOUR, 14, DATEADD(DAY, -165, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -163, @BugunSaat)), N'Tamamlandi'),
(54, 60, DATEADD(HOUR, 14, DATEADD(DAY, -165, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -160, @BugunSaat)), N'Tamamlandi'),
(55, 61, DATEADD(HOUR, 14, DATEADD(DAY, -165, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -161, @BugunSaat)), N'Tamamlandi'),
(56, 62, DATEADD(HOUR, 14, DATEADD(DAY, -165, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -162, @BugunSaat)), N'Tamamlandi'),
(57, 63, DATEADD(HOUR, 14, DATEADD(DAY, -164, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -160, @BugunSaat)), N'Tamamlandi'),
(58, 64, DATEADD(HOUR, 14, DATEADD(DAY, -164, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -162, @BugunSaat)), N'Tamamlandi'),
(59, 66, DATEADD(HOUR, 14, DATEADD(DAY, -163, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -159, @BugunSaat)), N'Tamamlandi'),
(60, 67, DATEADD(HOUR, 14, DATEADD(DAY, -163, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -159, @BugunSaat)), N'Tamamlandi'),
(61, 68, DATEADD(HOUR, 14, DATEADD(DAY, -163, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -160, @BugunSaat)), N'Tamamlandi'),
(62, 69, DATEADD(HOUR, 14, DATEADD(DAY, -163, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -161, @BugunSaat)), N'Tamamlandi'),
(63, 70, DATEADD(HOUR, 14, DATEADD(DAY, -163, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -160, @BugunSaat)), N'Tamamlandi'),
(64, 71, DATEADD(HOUR, 14, DATEADD(DAY, -163, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -160, @BugunSaat)), N'Tamamlandi'),
(65, 72, DATEADD(HOUR, 14, DATEADD(DAY, -162, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -159, @BugunSaat)), N'Tamamlandi'),
(66, 73, DATEADD(HOUR, 14, DATEADD(DAY, -162, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -160, @BugunSaat)), N'Tamamlandi'),
(67, 74, DATEADD(HOUR, 14, DATEADD(DAY, -162, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -159, @BugunSaat)), N'Tamamlandi'),
(68, 75, DATEADD(HOUR, 14, DATEADD(DAY, -161, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -158, @BugunSaat)), N'Tamamlandi'),
(69, 76, DATEADD(HOUR, 14, DATEADD(DAY, -161, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -158, @BugunSaat)), N'Tamamlandi'),
(70, 77, DATEADD(HOUR, 14, DATEADD(DAY, -160, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -158, @BugunSaat)), N'Tamamlandi'),
(71, 78, DATEADD(HOUR, 14, DATEADD(DAY, -160, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -157, @BugunSaat)), N'Tamamlandi'),
(72, 79, DATEADD(HOUR, 14, DATEADD(DAY, -159, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -157, @BugunSaat)), N'Tamamlandi'),
(73, 80, DATEADD(HOUR, 14, DATEADD(DAY, -159, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -156, @BugunSaat)), N'Tamamlandi'),
(74, 81, DATEADD(HOUR, 14, DATEADD(DAY, -159, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -152, @BugunSaat)), N'Tamamlandi'),
(75, 82, DATEADD(HOUR, 14, DATEADD(DAY, -159, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -157, @BugunSaat)), N'Tamamlandi'),
(76, 83, DATEADD(HOUR, 14, DATEADD(DAY, -159, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -157, @BugunSaat)), N'Tamamlandi'),
(77, 84, DATEADD(HOUR, 14, DATEADD(DAY, -158, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -156, @BugunSaat)), N'Tamamlandi'),
(78, 85, DATEADD(HOUR, 14, DATEADD(DAY, -157, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -154, @BugunSaat)), N'Tamamlandi'),
(79, 86, DATEADD(HOUR, 14, DATEADD(DAY, -157, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -153, @BugunSaat)), N'Tamamlandi'),
(80, 87, DATEADD(HOUR, 14, DATEADD(DAY, -157, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -155, @BugunSaat)), N'Tamamlandi'),
(81, 88, DATEADD(HOUR, 14, DATEADD(DAY, -157, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -150, @BugunSaat)), N'Tamamlandi'),
(82, 89, DATEADD(HOUR, 14, DATEADD(DAY, -156, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -153, @BugunSaat)), N'Tamamlandi'),
(83, 90, DATEADD(HOUR, 14, DATEADD(DAY, -156, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -151, @BugunSaat)), N'Tamamlandi'),
(84, 91, DATEADD(HOUR, 14, DATEADD(DAY, -156, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -153, @BugunSaat)), N'Tamamlandi'),
(85, 92, DATEADD(HOUR, 14, DATEADD(DAY, -156, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -153, @BugunSaat)), N'Tamamlandi'),
(86, 93, DATEADD(HOUR, 14, DATEADD(DAY, -156, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -153, @BugunSaat)), N'Tamamlandi'),
(87, 94, DATEADD(HOUR, 14, DATEADD(DAY, -156, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -152, @BugunSaat)), N'Tamamlandi'),
(88, 95, DATEADD(HOUR, 14, DATEADD(DAY, -155, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -150, @BugunSaat)), N'Tamamlandi'),
(89, 96, DATEADD(HOUR, 14, DATEADD(DAY, -155, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -154, @BugunSaat)), N'Tamamlandi'),
(90, 97, DATEADD(HOUR, 14, DATEADD(DAY, -154, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -152, @BugunSaat)), N'Tamamlandi'),
(91, 98, DATEADD(HOUR, 14, DATEADD(DAY, -154, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -152, @BugunSaat)), N'Tamamlandi'),
(92, 99, DATEADD(HOUR, 14, DATEADD(DAY, -154, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -149, @BugunSaat)), N'Tamamlandi'),
(93, 100, DATEADD(HOUR, 14, DATEADD(DAY, -154, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -149, @BugunSaat)), N'Tamamlandi'),
(94, 101, DATEADD(HOUR, 14, DATEADD(DAY, -154, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -151, @BugunSaat)), N'Tamamlandi'),
(95, 102, DATEADD(HOUR, 14, DATEADD(DAY, -153, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -148, @BugunSaat)), N'Tamamlandi'),
(96, 103, DATEADD(HOUR, 14, DATEADD(DAY, -153, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -150, @BugunSaat)), N'Tamamlandi'),
(97, 104, DATEADD(HOUR, 14, DATEADD(DAY, -152, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -150, @BugunSaat)), N'Tamamlandi'),
(98, 105, DATEADD(HOUR, 14, DATEADD(DAY, -152, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -150, @BugunSaat)), N'Tamamlandi'),
(99, 106, DATEADD(HOUR, 14, DATEADD(DAY, -151, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -144, @BugunSaat)), N'Tamamlandi'),
(100, 108, DATEADD(HOUR, 14, DATEADD(DAY, -151, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -148, @BugunSaat)), N'Tamamlandi'),
(101, 109, DATEADD(HOUR, 14, DATEADD(DAY, -150, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -143, @BugunSaat)), N'Tamamlandi'),
(102, 110, DATEADD(HOUR, 14, DATEADD(DAY, -150, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -143, @BugunSaat)), N'Tamamlandi'),
(103, 111, DATEADD(HOUR, 14, DATEADD(DAY, -150, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -148, @BugunSaat)), N'Tamamlandi'),
(104, 112, DATEADD(HOUR, 14, DATEADD(DAY, -150, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -143, @BugunSaat)), N'Tamamlandi'),
(105, 114, DATEADD(HOUR, 14, DATEADD(DAY, -149, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -148, @BugunSaat)), N'Tamamlandi'),
(106, 115, DATEADD(HOUR, 14, DATEADD(DAY, -149, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -147, @BugunSaat)), N'Tamamlandi'),
(107, 116, DATEADD(HOUR, 14, DATEADD(DAY, -149, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -148, @BugunSaat)), N'Tamamlandi'),
(108, 117, DATEADD(HOUR, 14, DATEADD(DAY, -149, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -147, @BugunSaat)), N'Tamamlandi'),
(109, 118, DATEADD(HOUR, 14, DATEADD(DAY, -148, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -146, @BugunSaat)), N'Tamamlandi'),
(110, 119, DATEADD(HOUR, 14, DATEADD(DAY, -148, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -146, @BugunSaat)), N'Tamamlandi'),
(111, 120, DATEADD(HOUR, 14, DATEADD(DAY, -148, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -146, @BugunSaat)), N'Tamamlandi'),
(112, 121, DATEADD(HOUR, 14, DATEADD(DAY, -148, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -145, @BugunSaat)), N'Tamamlandi'),
(113, 122, DATEADD(HOUR, 14, DATEADD(DAY, -148, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -141, @BugunSaat)), N'Tamamlandi'),
(114, 123, DATEADD(HOUR, 14, DATEADD(DAY, -148, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -146, @BugunSaat)), N'Tamamlandi'),
(115, 124, DATEADD(HOUR, 14, DATEADD(DAY, -147, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -140, @BugunSaat)), N'Tamamlandi'),
(116, 125, DATEADD(HOUR, 14, DATEADD(DAY, -147, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -142, @BugunSaat)), N'Tamamlandi'),
(117, 126, DATEADD(HOUR, 14, DATEADD(DAY, -146, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -142, @BugunSaat)), N'Tamamlandi'),
(118, 127, DATEADD(HOUR, 14, DATEADD(DAY, -146, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -142, @BugunSaat)), N'Tamamlandi'),
(119, 128, DATEADD(HOUR, 14, DATEADD(DAY, -146, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -143, @BugunSaat)), N'Tamamlandi'),
(120, 129, DATEADD(HOUR, 14, DATEADD(DAY, -146, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -142, @BugunSaat)), N'Tamamlandi'),
(121, 130, DATEADD(HOUR, 14, DATEADD(DAY, -145, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -144, @BugunSaat)), N'Tamamlandi'),
(122, 131, DATEADD(HOUR, 14, DATEADD(DAY, -145, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -142, @BugunSaat)), N'Tamamlandi'),
(123, 132, DATEADD(HOUR, 14, DATEADD(DAY, -145, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -138, @BugunSaat)), N'Tamamlandi'),
(124, 133, DATEADD(HOUR, 14, DATEADD(DAY, -145, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -143, @BugunSaat)), N'Tamamlandi'),
(125, 134, DATEADD(HOUR, 14, DATEADD(DAY, -145, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -144, @BugunSaat)), N'Tamamlandi'),
(126, 135, DATEADD(HOUR, 14, DATEADD(DAY, -144, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -141, @BugunSaat)), N'Tamamlandi'),
(127, 136, DATEADD(HOUR, 14, DATEADD(DAY, -144, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -140, @BugunSaat)), N'Tamamlandi'),
(128, 137, DATEADD(HOUR, 14, DATEADD(DAY, -143, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -139, @BugunSaat)), N'Tamamlandi'),
(129, 138, DATEADD(HOUR, 14, DATEADD(DAY, -143, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -140, @BugunSaat)), N'Tamamlandi'),
(130, 139, DATEADD(HOUR, 14, DATEADD(DAY, -143, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -139, @BugunSaat)), N'Tamamlandi'),
(131, 140, DATEADD(HOUR, 14, DATEADD(DAY, -143, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -136, @BugunSaat)), N'Tamamlandi'),
(132, 141, DATEADD(HOUR, 14, DATEADD(DAY, -143, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -140, @BugunSaat)), N'Tamamlandi'),
(133, 142, DATEADD(HOUR, 14, DATEADD(DAY, -142, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -140, @BugunSaat)), N'Tamamlandi'),
(134, 143, DATEADD(HOUR, 14, DATEADD(DAY, -142, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -139, @BugunSaat)), N'Tamamlandi'),
(135, 144, DATEADD(HOUR, 14, DATEADD(DAY, -141, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -136, @BugunSaat)), N'Tamamlandi'),
(136, 146, DATEADD(HOUR, 14, DATEADD(DAY, -140, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -138, @BugunSaat)), N'Tamamlandi'),
(137, 147, DATEADD(HOUR, 14, DATEADD(DAY, -140, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -138, @BugunSaat)), N'Tamamlandi'),
(138, 148, DATEADD(HOUR, 14, DATEADD(DAY, -140, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -135, @BugunSaat)), N'Tamamlandi'),
(139, 149, DATEADD(HOUR, 14, DATEADD(DAY, -139, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -134, @BugunSaat)), N'Tamamlandi'),
(140, 150, DATEADD(HOUR, 14, DATEADD(DAY, -139, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -138, @BugunSaat)), N'Tamamlandi'),
(141, 151, DATEADD(HOUR, 14, DATEADD(DAY, -139, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -138, @BugunSaat)), N'Tamamlandi'),
(142, 152, DATEADD(HOUR, 14, DATEADD(DAY, -139, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -135, @BugunSaat)), N'Tamamlandi'),
(143, 153, DATEADD(HOUR, 14, DATEADD(DAY, -139, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -136, @BugunSaat)), N'Tamamlandi'),
(144, 154, DATEADD(HOUR, 14, DATEADD(DAY, -138, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -135, @BugunSaat)), N'Tamamlandi'),
(145, 155, DATEADD(HOUR, 14, DATEADD(DAY, -138, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -134, @BugunSaat)), N'Tamamlandi'),
(146, 156, DATEADD(HOUR, 14, DATEADD(DAY, -138, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -134, @BugunSaat)), N'Tamamlandi'),
(147, 157, DATEADD(HOUR, 14, DATEADD(DAY, -138, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -135, @BugunSaat)), N'Tamamlandi'),
(148, 158, DATEADD(HOUR, 14, DATEADD(DAY, -137, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -136, @BugunSaat)), N'Tamamlandi'),
(149, 159, DATEADD(HOUR, 14, DATEADD(DAY, -137, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -134, @BugunSaat)), N'Tamamlandi'),
(150, 160, DATEADD(HOUR, 14, DATEADD(DAY, -137, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -130, @BugunSaat)), N'Tamamlandi'),
(151, 161, DATEADD(HOUR, 14, DATEADD(DAY, -136, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -134, @BugunSaat)), N'Tamamlandi'),
(152, 162, DATEADD(HOUR, 14, DATEADD(DAY, -136, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -131, @BugunSaat)), N'Tamamlandi'),
(153, 163, DATEADD(HOUR, 14, DATEADD(DAY, -136, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -132, @BugunSaat)), N'Tamamlandi'),
(154, 164, DATEADD(HOUR, 14, DATEADD(DAY, -135, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -132, @BugunSaat)), N'Tamamlandi'),
(155, 165, DATEADD(HOUR, 14, DATEADD(DAY, -135, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -131, @BugunSaat)), N'Tamamlandi'),
(156, 166, DATEADD(HOUR, 14, DATEADD(DAY, -135, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -132, @BugunSaat)), N'Tamamlandi'),
(157, 167, DATEADD(HOUR, 14, DATEADD(DAY, -135, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -128, @BugunSaat)), N'Tamamlandi'),
(158, 168, DATEADD(HOUR, 14, DATEADD(DAY, -135, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -130, @BugunSaat)), N'Tamamlandi'),
(159, 169, DATEADD(HOUR, 14, DATEADD(DAY, -134, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -132, @BugunSaat)), N'Tamamlandi'),
(160, 170, DATEADD(HOUR, 14, DATEADD(DAY, -134, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -129, @BugunSaat)), N'Tamamlandi'),
(161, 171, DATEADD(HOUR, 14, DATEADD(DAY, -134, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -127, @BugunSaat)), N'Tamamlandi'),
(162, 172, DATEADD(HOUR, 14, DATEADD(DAY, -134, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -132, @BugunSaat)), N'Tamamlandi'),
(163, 173, DATEADD(HOUR, 14, DATEADD(DAY, -134, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -132, @BugunSaat)), N'Tamamlandi'),
(164, 174, DATEADD(HOUR, 14, DATEADD(DAY, -133, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -130, @BugunSaat)), N'Tamamlandi'),
(165, 175, DATEADD(HOUR, 14, DATEADD(DAY, -133, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -131, @BugunSaat)), N'Tamamlandi'),
(166, 176, DATEADD(HOUR, 14, DATEADD(DAY, -132, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -127, @BugunSaat)), N'Tamamlandi'),
(167, 178, DATEADD(HOUR, 14, DATEADD(DAY, -132, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -129, @BugunSaat)), N'Tamamlandi'),
(168, 179, DATEADD(HOUR, 14, DATEADD(DAY, -131, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -130, @BugunSaat)), N'Tamamlandi'),
(169, 180, DATEADD(HOUR, 14, DATEADD(DAY, -131, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -130, @BugunSaat)), N'Tamamlandi'),
(170, 181, DATEADD(HOUR, 14, DATEADD(DAY, -131, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -128, @BugunSaat)), N'Tamamlandi'),
(171, 182, DATEADD(HOUR, 14, DATEADD(DAY, -130, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -127, @BugunSaat)), N'Tamamlandi'),
(172, 183, DATEADD(HOUR, 14, DATEADD(DAY, -129, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -126, @BugunSaat)), N'Tamamlandi'),
(173, 184, DATEADD(HOUR, 14, DATEADD(DAY, -129, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -126, @BugunSaat)), N'Tamamlandi'),
(174, 185, DATEADD(HOUR, 14, DATEADD(DAY, -129, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -125, @BugunSaat)), N'Tamamlandi'),
(175, 186, DATEADD(HOUR, 14, DATEADD(DAY, -128, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -127, @BugunSaat)), N'Tamamlandi'),
(176, 187, DATEADD(HOUR, 14, DATEADD(DAY, -128, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -126, @BugunSaat)), N'Tamamlandi'),
(177, 188, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -126, @BugunSaat)), N'Tamamlandi'),
(178, 189, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -125, @BugunSaat)), N'Tamamlandi'),
(179, 190, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -125, @BugunSaat)), N'Tamamlandi'),
(180, 192, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -124, @BugunSaat)), N'Tamamlandi'),
(181, 193, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -126, @BugunSaat)), N'Tamamlandi'),
(182, 194, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -122, @BugunSaat)), N'Tamamlandi'),
(183, 195, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -122, @BugunSaat)), N'Tamamlandi'),
(184, 196, DATEADD(HOUR, 14, DATEADD(DAY, -127, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -124, @BugunSaat)), N'Tamamlandi'),
(185, 198, DATEADD(HOUR, 14, DATEADD(DAY, -126, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -121, @BugunSaat)), N'Tamamlandi'),
(186, 199, DATEADD(HOUR, 14, DATEADD(DAY, -125, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -118, @BugunSaat)), N'Tamamlandi'),
(187, 200, DATEADD(HOUR, 14, DATEADD(DAY, -125, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -123, @BugunSaat)), N'Tamamlandi'),
(188, 201, DATEADD(HOUR, 14, DATEADD(DAY, -125, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -124, @BugunSaat)), N'Tamamlandi'),
(189, 202, DATEADD(HOUR, 14, DATEADD(DAY, -125, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -118, @BugunSaat)), N'Tamamlandi'),
(190, 203, DATEADD(HOUR, 14, DATEADD(DAY, -125, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -124, @BugunSaat)), N'Tamamlandi'),
(191, 204, DATEADD(HOUR, 14, DATEADD(DAY, -125, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -124, @BugunSaat)), N'Tamamlandi'),
(192, 206, DATEADD(HOUR, 14, DATEADD(DAY, -124, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -120, @BugunSaat)), N'Tamamlandi'),
(193, 207, DATEADD(HOUR, 14, DATEADD(DAY, -124, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -122, @BugunSaat)), N'Tamamlandi'),
(194, 208, DATEADD(HOUR, 14, DATEADD(DAY, -123, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -116, @BugunSaat)), N'Tamamlandi'),
(195, 209, DATEADD(HOUR, 14, DATEADD(DAY, -123, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -121, @BugunSaat)), N'Tamamlandi'),
(196, 210, DATEADD(HOUR, 14, DATEADD(DAY, -123, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -119, @BugunSaat)), N'Tamamlandi'),
(197, 212, DATEADD(HOUR, 14, DATEADD(DAY, -123, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -120, @BugunSaat)), N'Tamamlandi'),
(198, 213, DATEADD(HOUR, 14, DATEADD(DAY, -122, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -120, @BugunSaat)), N'Tamamlandi'),
(199, 214, DATEADD(HOUR, 14, DATEADD(DAY, -122, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -120, @BugunSaat)), N'Tamamlandi'),
(200, 215, DATEADD(HOUR, 14, DATEADD(DAY, -122, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -119, @BugunSaat)), N'Tamamlandi'),
(201, 216, DATEADD(HOUR, 14, DATEADD(DAY, -121, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -116, @BugunSaat)), N'Tamamlandi'),
(202, 218, DATEADD(HOUR, 14, DATEADD(DAY, -120, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -118, @BugunSaat)), N'Tamamlandi'),
(203, 219, DATEADD(HOUR, 14, DATEADD(DAY, -119, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -114, @BugunSaat)), N'Tamamlandi'),
(204, 221, DATEADD(HOUR, 14, DATEADD(DAY, -119, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -115, @BugunSaat)), N'Tamamlandi'),
(205, 222, DATEADD(HOUR, 14, DATEADD(DAY, -119, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -117, @BugunSaat)), N'Tamamlandi'),
(206, 223, DATEADD(HOUR, 14, DATEADD(DAY, -118, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -115, @BugunSaat)), N'Tamamlandi'),
(207, 224, DATEADD(HOUR, 14, DATEADD(DAY, -118, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -115, @BugunSaat)), N'Tamamlandi'),
(208, 225, DATEADD(HOUR, 14, DATEADD(DAY, -117, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -115, @BugunSaat)), N'Tamamlandi'),
(209, 226, DATEADD(HOUR, 14, DATEADD(DAY, -117, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -112, @BugunSaat)), N'Tamamlandi'),
(210, 227, DATEADD(HOUR, 14, DATEADD(DAY, -117, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -113, @BugunSaat)), N'Tamamlandi'),
(211, 228, DATEADD(HOUR, 14, DATEADD(DAY, -116, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -111, @BugunSaat)), N'Tamamlandi'),
(212, 229, DATEADD(HOUR, 14, DATEADD(DAY, -116, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -115, @BugunSaat)), N'Tamamlandi'),
(213, 230, DATEADD(HOUR, 14, DATEADD(DAY, -116, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -113, @BugunSaat)), N'Tamamlandi'),
(214, 231, DATEADD(HOUR, 14, DATEADD(DAY, -115, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -112, @BugunSaat)), N'Tamamlandi'),
(215, 232, DATEADD(HOUR, 14, DATEADD(DAY, -114, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -111, @BugunSaat)), N'Tamamlandi'),
(216, 233, DATEADD(HOUR, 14, DATEADD(DAY, -114, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -112, @BugunSaat)), N'Tamamlandi'),
(217, 234, DATEADD(HOUR, 14, DATEADD(DAY, -114, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -110, @BugunSaat)), N'Tamamlandi'),
(218, 235, DATEADD(HOUR, 14, DATEADD(DAY, -114, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -112, @BugunSaat)), N'Tamamlandi'),
(219, 236, DATEADD(HOUR, 14, DATEADD(DAY, -113, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -111, @BugunSaat)), N'Tamamlandi'),
(220, 237, DATEADD(HOUR, 14, DATEADD(DAY, -113, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -112, @BugunSaat)), N'Tamamlandi'),
(221, 238, DATEADD(HOUR, 14, DATEADD(DAY, -112, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -107, @BugunSaat)), N'Tamamlandi'),
(222, 239, DATEADD(HOUR, 14, DATEADD(DAY, -112, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -105, @BugunSaat)), N'Tamamlandi'),
(223, 240, DATEADD(HOUR, 14, DATEADD(DAY, -112, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -109, @BugunSaat)), N'Tamamlandi'),
(224, 241, DATEADD(HOUR, 14, DATEADD(DAY, -112, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -107, @BugunSaat)), N'Tamamlandi'),
(225, 242, DATEADD(HOUR, 14, DATEADD(DAY, -112, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -108, @BugunSaat)), N'Tamamlandi'),
(226, 243, DATEADD(HOUR, 14, DATEADD(DAY, -111, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -106, @BugunSaat)), N'Tamamlandi'),
(227, 244, DATEADD(HOUR, 14, DATEADD(DAY, -111, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -109, @BugunSaat)), N'Tamamlandi'),
(228, 245, DATEADD(HOUR, 14, DATEADD(DAY, -111, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -108, @BugunSaat)), N'Tamamlandi'),
(229, 246, DATEADD(HOUR, 14, DATEADD(DAY, -111, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -108, @BugunSaat)), N'Tamamlandi'),
(230, 247, DATEADD(HOUR, 14, DATEADD(DAY, -110, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -108, @BugunSaat)), N'Tamamlandi'),
(231, 248, DATEADD(HOUR, 14, DATEADD(DAY, -110, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -103, @BugunSaat)), N'Tamamlandi'),
(232, 249, DATEADD(HOUR, 14, DATEADD(DAY, -110, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -108, @BugunSaat)), N'Tamamlandi'),
(233, 250, DATEADD(HOUR, 14, DATEADD(DAY, -110, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -105, @BugunSaat)), N'Tamamlandi'),
(234, 251, DATEADD(HOUR, 14, DATEADD(DAY, -109, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -106, @BugunSaat)), N'Tamamlandi'),
(235, 252, DATEADD(HOUR, 14, DATEADD(DAY, -109, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -106, @BugunSaat)), N'Tamamlandi'),
(236, 253, DATEADD(HOUR, 14, DATEADD(DAY, -108, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -101, @BugunSaat)), N'Tamamlandi'),
(237, 254, DATEADD(HOUR, 14, DATEADD(DAY, -108, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -107, @BugunSaat)), N'Tamamlandi'),
(238, 255, DATEADD(HOUR, 14, DATEADD(DAY, -108, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -104, @BugunSaat)), N'Tamamlandi'),
(239, 256, DATEADD(HOUR, 14, DATEADD(DAY, -108, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -107, @BugunSaat)), N'Tamamlandi'),
(240, 257, DATEADD(HOUR, 14, DATEADD(DAY, -107, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -104, @BugunSaat)), N'Tamamlandi'),
(241, 258, DATEADD(HOUR, 14, DATEADD(DAY, -107, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -104, @BugunSaat)), N'Tamamlandi'),
(242, 259, DATEADD(HOUR, 14, DATEADD(DAY, -107, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -104, @BugunSaat)), N'Tamamlandi'),
(243, 260, DATEADD(HOUR, 14, DATEADD(DAY, -106, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -105, @BugunSaat)), N'Tamamlandi'),
(244, 261, DATEADD(HOUR, 14, DATEADD(DAY, -106, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -104, @BugunSaat)), N'Tamamlandi'),
(245, 262, DATEADD(HOUR, 14, DATEADD(DAY, -105, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -101, @BugunSaat)), N'Tamamlandi'),
(246, 263, DATEADD(HOUR, 14, DATEADD(DAY, -105, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -102, @BugunSaat)), N'Tamamlandi'),
(247, 265, DATEADD(HOUR, 14, DATEADD(DAY, -104, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -97, @BugunSaat)), N'Tamamlandi'),
(248, 266, DATEADD(HOUR, 14, DATEADD(DAY, -104, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -100, @BugunSaat)), N'Tamamlandi'),
(249, 268, DATEADD(HOUR, 14, DATEADD(DAY, -104, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -102, @BugunSaat)), N'Tamamlandi'),
(250, 269, DATEADD(HOUR, 14, DATEADD(DAY, -103, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -101, @BugunSaat)), N'Tamamlandi'),
(251, 270, DATEADD(HOUR, 14, DATEADD(DAY, -103, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -102, @BugunSaat)), N'Tamamlandi'),
(252, 271, DATEADD(HOUR, 14, DATEADD(DAY, -103, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -98, @BugunSaat)), N'Tamamlandi'),
(253, 272, DATEADD(HOUR, 14, DATEADD(DAY, -102, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -97, @BugunSaat)), N'Tamamlandi'),
(254, 273, DATEADD(HOUR, 14, DATEADD(DAY, -102, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -100, @BugunSaat)), N'Tamamlandi'),
(255, 274, DATEADD(HOUR, 14, DATEADD(DAY, -102, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -95, @BugunSaat)), N'Tamamlandi'),
(256, 275, DATEADD(HOUR, 14, DATEADD(DAY, -102, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -99, @BugunSaat)), N'Tamamlandi'),
(257, 276, DATEADD(HOUR, 14, DATEADD(DAY, -101, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -94, @BugunSaat)), N'Tamamlandi'),
(258, 277, DATEADD(HOUR, 14, DATEADD(DAY, -101, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -94, @BugunSaat)), N'Tamamlandi'),
(259, 278, DATEADD(HOUR, 14, DATEADD(DAY, -100, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -99, @BugunSaat)), N'Tamamlandi'),
(260, 279, DATEADD(HOUR, 14, DATEADD(DAY, -100, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -95, @BugunSaat)), N'Tamamlandi'),
(261, 280, DATEADD(HOUR, 14, DATEADD(DAY, -100, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -95, @BugunSaat)), N'Tamamlandi'),
(262, 281, DATEADD(HOUR, 14, DATEADD(DAY, -100, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -97, @BugunSaat)), N'Tamamlandi'),
(263, 282, DATEADD(HOUR, 14, DATEADD(DAY, -100, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -93, @BugunSaat)), N'Tamamlandi'),
(264, 284, DATEADD(HOUR, 14, DATEADD(DAY, -99, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -97, @BugunSaat)), N'Tamamlandi'),
(265, 286, DATEADD(HOUR, 14, DATEADD(DAY, -99, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -95, @BugunSaat)), N'Tamamlandi'),
(266, 287, DATEADD(HOUR, 14, DATEADD(DAY, -98, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -97, @BugunSaat)), N'Tamamlandi'),
(267, 288, DATEADD(HOUR, 14, DATEADD(DAY, -98, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -94, @BugunSaat)), N'Tamamlandi'),
(268, 289, DATEADD(HOUR, 14, DATEADD(DAY, -98, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -94, @BugunSaat)), N'Tamamlandi'),
(269, 290, DATEADD(HOUR, 14, DATEADD(DAY, -97, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -94, @BugunSaat)), N'Tamamlandi'),
(270, 291, DATEADD(HOUR, 14, DATEADD(DAY, -96, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -91, @BugunSaat)), N'Tamamlandi'),
(271, 292, DATEADD(HOUR, 14, DATEADD(DAY, -96, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -94, @BugunSaat)), N'Tamamlandi'),
(272, 293, DATEADD(HOUR, 14, DATEADD(DAY, -96, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -93, @BugunSaat)), N'Tamamlandi'),
(273, 295, DATEADD(HOUR, 14, DATEADD(DAY, -95, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -92, @BugunSaat)), N'Tamamlandi'),
(274, 296, DATEADD(HOUR, 14, DATEADD(DAY, -95, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -90, @BugunSaat)), N'Tamamlandi'),
(275, 297, DATEADD(HOUR, 14, DATEADD(DAY, -94, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -90, @BugunSaat)), N'Tamamlandi'),
(276, 298, DATEADD(HOUR, 14, DATEADD(DAY, -94, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -91, @BugunSaat)), N'Tamamlandi'),
(277, 300, DATEADD(HOUR, 14, DATEADD(DAY, -93, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -91, @BugunSaat)), N'Tamamlandi'),
(278, 302, DATEADD(HOUR, 14, DATEADD(DAY, -92, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -91, @BugunSaat)), N'Tamamlandi'),
(279, 303, DATEADD(HOUR, 14, DATEADD(DAY, -92, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -91, @BugunSaat)), N'Tamamlandi'),
(280, 304, DATEADD(HOUR, 14, DATEADD(DAY, -92, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -91, @BugunSaat)), N'Tamamlandi'),
(281, 305, DATEADD(HOUR, 14, DATEADD(DAY, -92, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -89, @BugunSaat)), N'Tamamlandi'),
(282, 306, DATEADD(HOUR, 14, DATEADD(DAY, -91, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -86, @BugunSaat)), N'Tamamlandi'),
(283, 307, DATEADD(HOUR, 14, DATEADD(DAY, -91, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -84, @BugunSaat)), N'Tamamlandi'),
(284, 308, DATEADD(HOUR, 14, DATEADD(DAY, -91, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -89, @BugunSaat)), N'Tamamlandi'),
(285, 309, DATEADD(HOUR, 14, DATEADD(DAY, -90, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -88, @BugunSaat)), N'Tamamlandi'),
(286, 310, DATEADD(HOUR, 14, DATEADD(DAY, -89, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -87, @BugunSaat)), N'Tamamlandi'),
(287, 311, DATEADD(HOUR, 14, DATEADD(DAY, -89, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -87, @BugunSaat)), N'Tamamlandi'),
(288, 312, DATEADD(HOUR, 14, DATEADD(DAY, -89, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -85, @BugunSaat)), N'Tamamlandi'),
(289, 313, DATEADD(HOUR, 14, DATEADD(DAY, -89, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -86, @BugunSaat)), N'Tamamlandi'),
(290, 315, DATEADD(HOUR, 14, DATEADD(DAY, -88, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -86, @BugunSaat)), N'Tamamlandi'),
(291, 316, DATEADD(HOUR, 14, DATEADD(DAY, -88, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -85, @BugunSaat)), N'Tamamlandi'),
(292, 317, DATEADD(HOUR, 14, DATEADD(DAY, -87, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -84, @BugunSaat)), N'Tamamlandi'),
(293, 319, DATEADD(HOUR, 14, DATEADD(DAY, -87, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -86, @BugunSaat)), N'Tamamlandi'),
(294, 320, DATEADD(HOUR, 14, DATEADD(DAY, -87, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -82, @BugunSaat)), N'Tamamlandi'),
(295, 321, DATEADD(HOUR, 14, DATEADD(DAY, -87, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -85, @BugunSaat)), N'Tamamlandi'),
(296, 322, DATEADD(HOUR, 14, DATEADD(DAY, -86, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -82, @BugunSaat)), N'Tamamlandi'),
(297, 324, DATEADD(HOUR, 14, DATEADD(DAY, -86, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -79, @BugunSaat)), N'Tamamlandi'),
(298, 326, DATEADD(HOUR, 14, DATEADD(DAY, -85, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -80, @BugunSaat)), N'Tamamlandi'),
(299, 327, DATEADD(HOUR, 14, DATEADD(DAY, -85, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -82, @BugunSaat)), N'Tamamlandi'),
(300, 328, DATEADD(HOUR, 14, DATEADD(DAY, -84, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -81, @BugunSaat)), N'Tamamlandi'),
(301, 329, DATEADD(HOUR, 14, DATEADD(DAY, -84, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -77, @BugunSaat)), N'Tamamlandi'),
(302, 330, DATEADD(HOUR, 14, DATEADD(DAY, -84, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -83, @BugunSaat)), N'Tamamlandi'),
(303, 331, DATEADD(HOUR, 14, DATEADD(DAY, -83, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -82, @BugunSaat)), N'Tamamlandi'),
(304, 332, DATEADD(HOUR, 14, DATEADD(DAY, -83, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -82, @BugunSaat)), N'Tamamlandi'),
(305, 333, DATEADD(HOUR, 14, DATEADD(DAY, -82, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -75, @BugunSaat)), N'Tamamlandi'),
(306, 334, DATEADD(HOUR, 14, DATEADD(DAY, -82, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -80, @BugunSaat)), N'Tamamlandi'),
(307, 335, DATEADD(HOUR, 14, DATEADD(DAY, -82, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -79, @BugunSaat)), N'Tamamlandi'),
(308, 336, DATEADD(HOUR, 14, DATEADD(DAY, -82, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -78, @BugunSaat)), N'Tamamlandi'),
(309, 338, DATEADD(HOUR, 14, DATEADD(DAY, -81, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -77, @BugunSaat)), N'Tamamlandi'),
(310, 339, DATEADD(HOUR, 14, DATEADD(DAY, -81, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -78, @BugunSaat)), N'Tamamlandi'),
(311, 340, DATEADD(HOUR, 14, DATEADD(DAY, -80, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -76, @BugunSaat)), N'Tamamlandi'),
(312, 341, DATEADD(HOUR, 14, DATEADD(DAY, -80, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -77, @BugunSaat)), N'Tamamlandi'),
(313, 342, DATEADD(HOUR, 14, DATEADD(DAY, -80, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -78, @BugunSaat)), N'Tamamlandi'),
(314, 343, DATEADD(HOUR, 14, DATEADD(DAY, -80, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -78, @BugunSaat)), N'Tamamlandi'),
(315, 344, DATEADD(HOUR, 14, DATEADD(DAY, -79, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -76, @BugunSaat)), N'Tamamlandi'),
(316, 345, DATEADD(HOUR, 14, DATEADD(DAY, -79, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -74, @BugunSaat)), N'Tamamlandi'),
(317, 346, DATEADD(HOUR, 14, DATEADD(DAY, -78, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -73, @BugunSaat)), N'Tamamlandi'),
(318, 347, DATEADD(HOUR, 14, DATEADD(DAY, -78, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -74, @BugunSaat)), N'Tamamlandi'),
(319, 348, DATEADD(HOUR, 14, DATEADD(DAY, -78, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -77, @BugunSaat)), N'Tamamlandi'),
(320, 349, DATEADD(HOUR, 14, DATEADD(DAY, -77, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -74, @BugunSaat)), N'Tamamlandi'),
(321, 350, DATEADD(HOUR, 14, DATEADD(DAY, -77, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -75, @BugunSaat)), N'Tamamlandi'),
(322, 351, DATEADD(HOUR, 14, DATEADD(DAY, -77, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -72, @BugunSaat)), N'Tamamlandi'),
(323, 352, DATEADD(HOUR, 14, DATEADD(DAY, -77, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -75, @BugunSaat)), N'Tamamlandi'),
(324, 353, DATEADD(HOUR, 14, DATEADD(DAY, -77, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -74, @BugunSaat)), N'Tamamlandi'),
(325, 354, DATEADD(HOUR, 14, DATEADD(DAY, -76, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -73, @BugunSaat)), N'Tamamlandi'),
(326, 355, DATEADD(HOUR, 14, DATEADD(DAY, -75, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -70, @BugunSaat)), N'Tamamlandi'),
(327, 356, DATEADD(HOUR, 14, DATEADD(DAY, -75, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -72, @BugunSaat)), N'Tamamlandi'),
(328, 357, DATEADD(HOUR, 14, DATEADD(DAY, -75, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -70, @BugunSaat)), N'Tamamlandi'),
(329, 358, DATEADD(HOUR, 14, DATEADD(DAY, -74, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -72, @BugunSaat)), N'Tamamlandi'),
(330, 359, DATEADD(HOUR, 14, DATEADD(DAY, -74, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -71, @BugunSaat)), N'Tamamlandi'),
(331, 360, DATEADD(HOUR, 14, DATEADD(DAY, -74, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -71, @BugunSaat)), N'Tamamlandi'),
(332, 361, DATEADD(HOUR, 14, DATEADD(DAY, -74, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -67, @BugunSaat)), N'Tamamlandi'),
(333, 362, DATEADD(HOUR, 14, DATEADD(DAY, -74, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -69, @BugunSaat)), N'Tamamlandi'),
(334, 363, DATEADD(HOUR, 14, DATEADD(DAY, -73, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -72, @BugunSaat)), N'Tamamlandi'),
(335, 364, DATEADD(HOUR, 14, DATEADD(DAY, -73, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -68, @BugunSaat)), N'Tamamlandi'),
(336, 365, DATEADD(HOUR, 14, DATEADD(DAY, -72, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -69, @BugunSaat)), N'Tamamlandi'),
(337, 366, DATEADD(HOUR, 14, DATEADD(DAY, -72, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -67, @BugunSaat)), N'Tamamlandi'),
(338, 367, DATEADD(HOUR, 14, DATEADD(DAY, -72, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -68, @BugunSaat)), N'Tamamlandi'),
(339, 368, DATEADD(HOUR, 14, DATEADD(DAY, -72, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -69, @BugunSaat)), N'Tamamlandi'),
(340, 369, DATEADD(HOUR, 14, DATEADD(DAY, -71, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(341, 370, DATEADD(HOUR, 14, DATEADD(DAY, -71, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -67, @BugunSaat)), N'Tamamlandi'),
(342, 371, DATEADD(HOUR, 14, DATEADD(DAY, -71, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -68, @BugunSaat)), N'Tamamlandi'),
(343, 372, DATEADD(HOUR, 14, DATEADD(DAY, -71, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -68, @BugunSaat)), N'Tamamlandi'),
(344, 374, DATEADD(HOUR, 14, DATEADD(DAY, -70, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -67, @BugunSaat)), N'Tamamlandi'),
(345, 377, DATEADD(HOUR, 14, DATEADD(DAY, -70, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -66, @BugunSaat)), N'Tamamlandi'),
(346, 378, DATEADD(HOUR, 14, DATEADD(DAY, -69, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(347, 379, DATEADD(HOUR, 14, DATEADD(DAY, -69, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -65, @BugunSaat)), N'Tamamlandi'),
(348, 380, DATEADD(HOUR, 14, DATEADD(DAY, -69, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -65, @BugunSaat)), N'Tamamlandi'),
(349, 382, DATEADD(HOUR, 14, DATEADD(DAY, -68, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(350, 383, DATEADD(HOUR, 14, DATEADD(DAY, -68, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(351, 384, DATEADD(HOUR, 14, DATEADD(DAY, -67, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(352, 385, DATEADD(HOUR, 14, DATEADD(DAY, -67, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(353, 386, DATEADD(HOUR, 14, DATEADD(DAY, -66, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -61, @BugunSaat)), N'Tamamlandi'),
(354, 387, DATEADD(HOUR, 14, DATEADD(DAY, -66, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -61, @BugunSaat)), N'Tamamlandi'),
(355, 388, DATEADD(HOUR, 14, DATEADD(DAY, -66, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -59, @BugunSaat)), N'Tamamlandi'),
(356, 389, DATEADD(HOUR, 14, DATEADD(DAY, -66, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -65, @BugunSaat)), N'Tamamlandi'),
(357, 390, DATEADD(HOUR, 14, DATEADD(DAY, -66, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -64, @BugunSaat)), N'Tamamlandi'),
(358, 391, DATEADD(HOUR, 14, DATEADD(DAY, -65, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -63, @BugunSaat)), N'Tamamlandi'),
(359, 392, DATEADD(HOUR, 14, DATEADD(DAY, -65, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -62, @BugunSaat)), N'Tamamlandi'),
(360, 393, DATEADD(HOUR, 14, DATEADD(DAY, -64, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -62, @BugunSaat)), N'Tamamlandi'),
(361, 394, DATEADD(HOUR, 14, DATEADD(DAY, -63, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -59, @BugunSaat)), N'Tamamlandi'),
(362, 395, DATEADD(HOUR, 14, DATEADD(DAY, -63, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -56, @BugunSaat)), N'Tamamlandi'),
(363, 396, DATEADD(HOUR, 14, DATEADD(DAY, -62, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -60, @BugunSaat)), N'Tamamlandi'),
(364, 397, DATEADD(HOUR, 14, DATEADD(DAY, -62, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -60, @BugunSaat)), N'Tamamlandi'),
(365, 398, DATEADD(HOUR, 14, DATEADD(DAY, -62, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -59, @BugunSaat)), N'Tamamlandi'),
(366, 399, DATEADD(HOUR, 14, DATEADD(DAY, -62, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -60, @BugunSaat)), N'Tamamlandi'),
(367, 401, DATEADD(HOUR, 14, DATEADD(DAY, -61, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -58, @BugunSaat)), N'Tamamlandi'),
(368, 402, DATEADD(HOUR, 14, DATEADD(DAY, -61, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -54, @BugunSaat)), N'Tamamlandi'),
(369, 403, DATEADD(HOUR, 14, DATEADD(DAY, -61, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -58, @BugunSaat)), N'Tamamlandi'),
(370, 404, DATEADD(HOUR, 14, DATEADD(DAY, -61, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -57, @BugunSaat)), N'Tamamlandi'),
(371, 405, DATEADD(HOUR, 14, DATEADD(DAY, -60, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -58, @BugunSaat)), N'Tamamlandi'),
(372, 406, DATEADD(HOUR, 14, DATEADD(DAY, -60, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -59, @BugunSaat)), N'Tamamlandi'),
(373, 407, DATEADD(HOUR, 14, DATEADD(DAY, -59, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(374, 409, DATEADD(HOUR, 14, DATEADD(DAY, -59, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -57, @BugunSaat)), N'Tamamlandi'),
(375, 410, DATEADD(HOUR, 14, DATEADD(DAY, -58, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -55, @BugunSaat)), N'Tamamlandi'),
(376, 411, DATEADD(HOUR, 14, DATEADD(DAY, -58, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -56, @BugunSaat)), N'Tamamlandi'),
(377, 412, DATEADD(HOUR, 14, DATEADD(DAY, -58, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -53, @BugunSaat)), N'Tamamlandi'),
(378, 413, DATEADD(HOUR, 14, DATEADD(DAY, -57, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -54, @BugunSaat)), N'Tamamlandi'),
(379, 414, DATEADD(HOUR, 14, DATEADD(DAY, -57, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -55, @BugunSaat)), N'Tamamlandi'),
(380, 415, DATEADD(HOUR, 14, DATEADD(DAY, -57, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -54, @BugunSaat)), N'Tamamlandi'),
(381, 416, DATEADD(HOUR, 14, DATEADD(DAY, -57, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -54, @BugunSaat)), N'Tamamlandi'),
(382, 417, DATEADD(HOUR, 14, DATEADD(DAY, -57, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(383, 418, DATEADD(HOUR, 14, DATEADD(DAY, -57, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(384, 419, DATEADD(HOUR, 14, DATEADD(DAY, -56, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -49, @BugunSaat)), N'Tamamlandi'),
(385, 420, DATEADD(HOUR, 14, DATEADD(DAY, -56, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -54, @BugunSaat)), N'Tamamlandi'),
(386, 421, DATEADD(HOUR, 14, DATEADD(DAY, -56, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -55, @BugunSaat)), N'Tamamlandi'),
(387, 422, DATEADD(HOUR, 14, DATEADD(DAY, -55, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(388, 423, DATEADD(HOUR, 14, DATEADD(DAY, -55, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -51, @BugunSaat)), N'Tamamlandi'),
(389, 424, DATEADD(HOUR, 14, DATEADD(DAY, -55, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -53, @BugunSaat)), N'Tamamlandi'),
(390, 425, DATEADD(HOUR, 14, DATEADD(DAY, -54, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(391, 426, DATEADD(HOUR, 14, DATEADD(DAY, -54, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -49, @BugunSaat)), N'Tamamlandi'),
(392, 427, DATEADD(HOUR, 14, DATEADD(DAY, -54, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(393, 428, DATEADD(HOUR, 14, DATEADD(DAY, -54, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -49, @BugunSaat)), N'Tamamlandi'),
(394, 429, DATEADD(HOUR, 14, DATEADD(DAY, -54, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -52, @BugunSaat)), N'Tamamlandi'),
(395, 430, DATEADD(HOUR, 14, DATEADD(DAY, -53, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -50, @BugunSaat)), N'Tamamlandi'),
(396, 431, DATEADD(HOUR, 14, DATEADD(DAY, -53, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -51, @BugunSaat)), N'Tamamlandi'),
(397, 432, DATEADD(HOUR, 14, DATEADD(DAY, -52, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -49, @BugunSaat)), N'Tamamlandi'),
(398, 433, DATEADD(HOUR, 14, DATEADD(DAY, -52, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -47, @BugunSaat)), N'Tamamlandi'),
(399, 434, DATEADD(HOUR, 14, DATEADD(DAY, -52, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -48, @BugunSaat)), N'Tamamlandi'),
(400, 435, DATEADD(HOUR, 14, DATEADD(DAY, -51, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -49, @BugunSaat)), N'Tamamlandi'),
(401, 436, DATEADD(HOUR, 14, DATEADD(DAY, -51, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -50, @BugunSaat)), N'Tamamlandi'),
(402, 437, DATEADD(HOUR, 14, DATEADD(DAY, -51, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -49, @BugunSaat)), N'Tamamlandi'),
(403, 439, DATEADD(HOUR, 14, DATEADD(DAY, -51, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -50, @BugunSaat)), N'Tamamlandi'),
(404, 440, DATEADD(HOUR, 14, DATEADD(DAY, -50, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -46, @BugunSaat)), N'Tamamlandi'),
(405, 441, DATEADD(HOUR, 14, DATEADD(DAY, -50, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -47, @BugunSaat)), N'Tamamlandi'),
(406, 442, DATEADD(HOUR, 14, DATEADD(DAY, -50, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -43, @BugunSaat)), N'Tamamlandi'),
(407, 443, DATEADD(HOUR, 14, DATEADD(DAY, -49, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -46, @BugunSaat)), N'Tamamlandi'),
(408, 444, DATEADD(HOUR, 14, DATEADD(DAY, -49, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -46, @BugunSaat)), N'Tamamlandi'),
(409, 445, DATEADD(HOUR, 14, DATEADD(DAY, -49, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -47, @BugunSaat)), N'Tamamlandi'),
(410, 446, DATEADD(HOUR, 14, DATEADD(DAY, -48, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -41, @BugunSaat)), N'Tamamlandi'),
(411, 447, DATEADD(HOUR, 14, DATEADD(DAY, -48, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -43, @BugunSaat)), N'Tamamlandi'),
(412, 448, DATEADD(HOUR, 14, DATEADD(DAY, -48, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -46, @BugunSaat)), N'Tamamlandi'),
(413, 449, DATEADD(HOUR, 14, DATEADD(DAY, -47, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -45, @BugunSaat)), N'Tamamlandi'),
(414, 450, DATEADD(HOUR, 14, DATEADD(DAY, -47, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -45, @BugunSaat)), N'Tamamlandi'),
(415, 451, DATEADD(HOUR, 14, DATEADD(DAY, -46, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -43, @BugunSaat)), N'Tamamlandi'),
(416, 453, DATEADD(HOUR, 14, DATEADD(DAY, -46, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -45, @BugunSaat)), N'Tamamlandi'),
(417, 454, DATEADD(HOUR, 14, DATEADD(DAY, -45, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -43, @BugunSaat)), N'Tamamlandi'),
(418, 456, DATEADD(HOUR, 14, DATEADD(DAY, -45, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -42, @BugunSaat)), N'Tamamlandi'),
(419, 457, DATEADD(HOUR, 14, DATEADD(DAY, -45, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -42, @BugunSaat)), N'Tamamlandi'),
(420, 458, DATEADD(HOUR, 14, DATEADD(DAY, -44, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -42, @BugunSaat)), N'Tamamlandi'),
(421, 459, DATEADD(HOUR, 14, DATEADD(DAY, -44, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -42, @BugunSaat)), N'Tamamlandi'),
(422, 460, DATEADD(HOUR, 14, DATEADD(DAY, -44, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -41, @BugunSaat)), N'Tamamlandi'),
(423, 461, DATEADD(HOUR, 14, DATEADD(DAY, -44, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -42, @BugunSaat)), N'Tamamlandi'),
(424, 463, DATEADD(HOUR, 14, DATEADD(DAY, -43, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -40, @BugunSaat)), N'Tamamlandi'),
(425, 464, DATEADD(HOUR, 14, DATEADD(DAY, -43, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -38, @BugunSaat)), N'Tamamlandi'),
(426, 465, DATEADD(HOUR, 14, DATEADD(DAY, -43, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -40, @BugunSaat)), N'Tamamlandi'),
(427, 466, DATEADD(HOUR, 14, DATEADD(DAY, -43, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -38, @BugunSaat)), N'Tamamlandi'),
(428, 468, DATEADD(HOUR, 14, DATEADD(DAY, -41, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -38, @BugunSaat)), N'Tamamlandi'),
(429, 469, DATEADD(HOUR, 14, DATEADD(DAY, -41, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -34, @BugunSaat)), N'Tamamlandi'),
(430, 470, DATEADD(HOUR, 14, DATEADD(DAY, -40, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -33, @BugunSaat)), N'Tamamlandi'),
(431, 471, DATEADD(HOUR, 14, DATEADD(DAY, -39, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -32, @BugunSaat)), N'Tamamlandi'),
(432, 472, DATEADD(HOUR, 14, DATEADD(DAY, -39, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -38, @BugunSaat)), N'Tamamlandi'),
(433, 473, DATEADD(HOUR, 14, DATEADD(DAY, -39, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -35, @BugunSaat)), N'Tamamlandi'),
(434, 474, DATEADD(HOUR, 14, DATEADD(DAY, -39, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -35, @BugunSaat)), N'Tamamlandi'),
(435, 475, DATEADD(HOUR, 14, DATEADD(DAY, -38, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -31, @BugunSaat)), N'Tamamlandi'),
(436, 476, DATEADD(HOUR, 14, DATEADD(DAY, -38, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -35, @BugunSaat)), N'Tamamlandi'),
(437, 477, DATEADD(HOUR, 14, DATEADD(DAY, -38, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -34, @BugunSaat)), N'Tamamlandi'),
(438, 478, DATEADD(HOUR, 14, DATEADD(DAY, -37, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -35, @BugunSaat)), N'Tamamlandi'),
(439, 479, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -33, @BugunSaat)), N'Tamamlandi'),
(440, 480, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -34, @BugunSaat)), N'Tamamlandi'),
(441, 481, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -29, @BugunSaat)), N'Tamamlandi'),
(442, 482, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -31, @BugunSaat)), N'Tamamlandi'),
(443, 483, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -34, @BugunSaat)), N'Tamamlandi'),
(444, 484, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -34, @BugunSaat)), N'Tamamlandi'),
(445, 485, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -33, @BugunSaat)), N'Tamamlandi'),
(446, 486, DATEADD(HOUR, 14, DATEADD(DAY, -36, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -29, @BugunSaat)), N'Tamamlandi'),
(447, 487, DATEADD(HOUR, 14, DATEADD(DAY, -35, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -31, @BugunSaat)), N'Tamamlandi'),
(448, 488, DATEADD(HOUR, 14, DATEADD(DAY, -35, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -34, @BugunSaat)), N'Tamamlandi'),
(449, 489, DATEADD(HOUR, 14, DATEADD(DAY, -34, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -33, @BugunSaat)), N'Tamamlandi'),
(450, 491, DATEADD(HOUR, 14, DATEADD(DAY, -33, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -30, @BugunSaat)), N'Tamamlandi'),
(451, 492, DATEADD(HOUR, 14, DATEADD(DAY, -33, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -31, @BugunSaat)), N'Tamamlandi'),
(452, 493, DATEADD(HOUR, 14, DATEADD(DAY, -33, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -31, @BugunSaat)), N'Tamamlandi'),
(453, 495, DATEADD(HOUR, 14, DATEADD(DAY, -32, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -29, @BugunSaat)), N'Tamamlandi'),
(454, 496, DATEADD(HOUR, 14, DATEADD(DAY, -31, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -29, @BugunSaat)), N'Tamamlandi'),
(455, 497, DATEADD(HOUR, 14, DATEADD(DAY, -31, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -26, @BugunSaat)), N'Tamamlandi'),
(456, 499, DATEADD(HOUR, 14, DATEADD(DAY, -30, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -28, @BugunSaat)), N'Tamamlandi'),
(457, 500, DATEADD(HOUR, 14, DATEADD(DAY, -30, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -26, @BugunSaat)), N'Tamamlandi'),
(458, 501, DATEADD(HOUR, 14, DATEADD(DAY, -30, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -29, @BugunSaat)), N'Tamamlandi'),
(459, 502, DATEADD(HOUR, 14, DATEADD(DAY, -30, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -28, @BugunSaat)), N'Tamamlandi'),
(460, 503, DATEADD(HOUR, 14, DATEADD(DAY, -29, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -27, @BugunSaat)), N'Tamamlandi'),
(461, 504, DATEADD(HOUR, 14, DATEADD(DAY, -29, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -27, @BugunSaat)), N'Tamamlandi'),
(462, 505, DATEADD(HOUR, 14, DATEADD(DAY, -29, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -27, @BugunSaat)), N'Tamamlandi'),
(463, 506, DATEADD(HOUR, 14, DATEADD(DAY, -29, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -22, @BugunSaat)), N'Tamamlandi'),
(464, 507, DATEADD(HOUR, 14, DATEADD(DAY, -29, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -28, @BugunSaat)), N'Tamamlandi'),
(465, 508, DATEADD(HOUR, 14, DATEADD(DAY, -28, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -25, @BugunSaat)), N'Tamamlandi'),
(466, 509, DATEADD(HOUR, 14, DATEADD(DAY, -28, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -25, @BugunSaat)), N'Tamamlandi'),
(467, 510, DATEADD(HOUR, 14, DATEADD(DAY, -28, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -24, @BugunSaat)), N'Tamamlandi'),
(468, 511, DATEADD(HOUR, 14, DATEADD(DAY, -28, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -23, @BugunSaat)), N'Tamamlandi'),
(469, 513, DATEADD(HOUR, 14, DATEADD(DAY, -27, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -20, @BugunSaat)), N'Tamamlandi'),
(470, 514, DATEADD(HOUR, 14, DATEADD(DAY, -26, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -23, @BugunSaat)), N'Tamamlandi'),
(471, 515, DATEADD(HOUR, 14, DATEADD(DAY, -26, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -24, @BugunSaat)), N'Tamamlandi'),
(472, 516, DATEADD(HOUR, 14, DATEADD(DAY, -26, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -24, @BugunSaat)), N'Tamamlandi'),
(473, 517, DATEADD(HOUR, 14, DATEADD(DAY, -26, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -23, @BugunSaat)), N'Tamamlandi'),
(474, 518, DATEADD(HOUR, 14, DATEADD(DAY, -26, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -19, @BugunSaat)), N'Tamamlandi'),
(475, 519, DATEADD(HOUR, 14, DATEADD(DAY, -26, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -24, @BugunSaat)), N'Tamamlandi'),
(476, 520, DATEADD(HOUR, 14, DATEADD(DAY, -24, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -22, @BugunSaat)), N'Tamamlandi'),
(477, 521, DATEADD(HOUR, 14, DATEADD(DAY, -24, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -23, @BugunSaat)), N'Tamamlandi'),
(478, 522, DATEADD(HOUR, 14, DATEADD(DAY, -24, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -20, @BugunSaat)), N'Tamamlandi'),
(479, 523, DATEADD(HOUR, 14, DATEADD(DAY, -24, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -22, @BugunSaat)), N'Tamamlandi'),
(480, 524, DATEADD(HOUR, 14, DATEADD(DAY, -23, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -16, @BugunSaat)), N'Tamamlandi'),
(481, 525, DATEADD(HOUR, 14, DATEADD(DAY, -23, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -16, @BugunSaat)), N'Tamamlandi'),
(482, 526, DATEADD(HOUR, 14, DATEADD(DAY, -23, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -20, @BugunSaat)), N'Tamamlandi'),
(483, 527, DATEADD(HOUR, 14, DATEADD(DAY, -23, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -20, @BugunSaat)), N'Tamamlandi'),
(484, 528, DATEADD(HOUR, 14, DATEADD(DAY, -22, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -18, @BugunSaat)), N'Tamamlandi'),
(485, 529, DATEADD(HOUR, 14, DATEADD(DAY, -22, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -20, @BugunSaat)), N'Tamamlandi'),
(486, 531, DATEADD(HOUR, 14, DATEADD(DAY, -21, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -20, @BugunSaat)), N'Tamamlandi'),
(487, 532, DATEADD(HOUR, 14, DATEADD(DAY, -21, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -17, @BugunSaat)), N'Tamamlandi'),
(488, 533, DATEADD(HOUR, 14, DATEADD(DAY, -20, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -17, @BugunSaat)), N'Tamamlandi'),
(489, 534, DATEADD(HOUR, 14, DATEADD(DAY, -20, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -15, @BugunSaat)), N'Tamamlandi'),
(490, 535, DATEADD(HOUR, 14, DATEADD(DAY, -20, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -18, @BugunSaat)), N'Tamamlandi'),
(491, 536, DATEADD(HOUR, 14, DATEADD(DAY, -20, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -18, @BugunSaat)), N'Tamamlandi'),
(492, 537, DATEADD(HOUR, 14, DATEADD(DAY, -19, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -15, @BugunSaat)), N'Tamamlandi'),
(493, 538, DATEADD(HOUR, 14, DATEADD(DAY, -19, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -12, @BugunSaat)), N'Tamamlandi'),
(494, 539, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -14, @BugunSaat)), N'Tamamlandi'),
(495, 541, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -16, @BugunSaat)), N'Tamamlandi'),
(496, 542, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -13, @BugunSaat)), N'Tamamlandi'),
(497, 543, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -16, @BugunSaat)), N'Tamamlandi'),
(498, 544, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -15, @BugunSaat)), N'Tamamlandi'),
(499, 545, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -14, @BugunSaat)), N'Tamamlandi'),
(500, 546, DATEADD(HOUR, 14, DATEADD(DAY, -18, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -14, @BugunSaat)), N'Tamamlandi'),
(501, 547, DATEADD(HOUR, 14, DATEADD(DAY, -17, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -15, @BugunSaat)), N'Tamamlandi'),
(502, 549, DATEADD(HOUR, 14, DATEADD(DAY, -16, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -12, @BugunSaat)), N'Tamamlandi'),
(503, 550, DATEADD(HOUR, 14, DATEADD(DAY, -16, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -14, @BugunSaat)), N'Tamamlandi'),
(504, 552, DATEADD(HOUR, 14, DATEADD(DAY, -15, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -12, @BugunSaat)), N'Tamamlandi'),
(505, 553, DATEADD(HOUR, 14, DATEADD(DAY, -15, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -12, @BugunSaat)), N'Tamamlandi'),
(506, 555, DATEADD(HOUR, 14, DATEADD(DAY, -15, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -13, @BugunSaat)), N'Tamamlandi'),
(507, 557, DATEADD(HOUR, 14, DATEADD(DAY, -14, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -12, @BugunSaat)), N'Tamamlandi'),
(508, 558, DATEADD(HOUR, 14, DATEADD(DAY, -13, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -11, @BugunSaat)), N'Tamamlandi'),
(509, 559, DATEADD(HOUR, 14, DATEADD(DAY, -13, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -10, @BugunSaat)), N'Tamamlandi'),
(510, 560, DATEADD(HOUR, 14, DATEADD(DAY, -13, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -10, @BugunSaat)), N'Tamamlandi'),
(511, 561, DATEADD(HOUR, 14, DATEADD(DAY, -12, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -11, @BugunSaat)), N'Tamamlandi'),
(512, 562, DATEADD(HOUR, 14, DATEADD(DAY, -12, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -9, @BugunSaat)), N'Tamamlandi'),
(513, 563, DATEADD(HOUR, 14, DATEADD(DAY, -11, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -9, @BugunSaat)), N'Tamamlandi'),
(514, 564, DATEADD(HOUR, 14, DATEADD(DAY, -11, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -7, @BugunSaat)), N'Tamamlandi'),
(515, 566, DATEADD(HOUR, 14, DATEADD(DAY, -10, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(516, 567, DATEADD(HOUR, 14, DATEADD(DAY, -10, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -5, @BugunSaat)), N'Tamamlandi'),
(517, 568, DATEADD(HOUR, 14, DATEADD(DAY, -10, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(518, 569, DATEADD(HOUR, 14, DATEADD(DAY, -9, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -5, @BugunSaat)), N'Tamamlandi'),
(519, 570, DATEADD(HOUR, 14, DATEADD(DAY, -9, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -6, @BugunSaat)), N'Tamamlandi'),
(520, 571, DATEADD(HOUR, 14, DATEADD(DAY, -9, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -6, @BugunSaat)), N'Tamamlandi'),
(521, 572, DATEADD(HOUR, 14, DATEADD(DAY, -9, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -6, @BugunSaat)), N'Tamamlandi'),
(522, 573, DATEADD(HOUR, 14, DATEADD(DAY, -9, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(523, 574, DATEADD(HOUR, 14, DATEADD(DAY, -8, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(524, 575, DATEADD(HOUR, 14, DATEADD(DAY, -8, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -6, @BugunSaat)), N'Tamamlandi'),
(525, 576, DATEADD(HOUR, 14, DATEADD(DAY, -8, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(526, 577, DATEADD(HOUR, 14, DATEADD(DAY, -8, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -5, @BugunSaat)), N'Tamamlandi'),
(527, 578, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(528, 579, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -5, @BugunSaat)), N'Tamamlandi'),
(529, 580, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(530, 581, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(531, 582, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -2, @BugunSaat)), N'Tamamlandi'),
(532, 583, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(533, 584, DATEADD(HOUR, 14, DATEADD(DAY, -7, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(534, 585, DATEADD(HOUR, 14, DATEADD(DAY, -6, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -4, @BugunSaat)), N'Tamamlandi'),
(535, 587, DATEADD(HOUR, 14, DATEADD(DAY, -6, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(536, 588, DATEADD(HOUR, 14, DATEADD(DAY, -5, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(537, 589, DATEADD(HOUR, 14, DATEADD(DAY, -5, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -3, @BugunSaat)), N'Tamamlandi'),
(538, 590, DATEADD(HOUR, 14, DATEADD(DAY, -4, @BugunSaat)), NULL, N'Aktif'),
(539, 591, DATEADD(HOUR, 14, DATEADD(DAY, -3, @BugunSaat)), NULL, N'Aktif'),
(540, 592, DATEADD(HOUR, 14, DATEADD(DAY, -3, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -1, @BugunSaat)), N'Tamamlandi'),
(541, 593, DATEADD(HOUR, 14, DATEADD(DAY, -3, @BugunSaat)), NULL, N'Aktif'),
(542, 594, DATEADD(HOUR, 14, DATEADD(DAY, -3, @BugunSaat)), NULL, N'Aktif'),
(543, 595, DATEADD(HOUR, 14, DATEADD(DAY, -3, @BugunSaat)), DATEADD(HOUR, 11, DATEADD(DAY, -1, @BugunSaat)), N'Tamamlandi'),
(544, 596, DATEADD(HOUR, 14, DATEADD(DAY, -3, @BugunSaat)), NULL, N'Aktif'),
(545, 597, DATEADD(HOUR, 14, DATEADD(DAY, -2, @BugunSaat)), NULL, N'Aktif'),
(546, 598, DATEADD(HOUR, 14, DATEADD(DAY, -1, @BugunSaat)), NULL, N'Aktif'),
(547, 599, DATEADD(HOUR, 14, DATEADD(DAY, -1, @BugunSaat)), NULL, N'Aktif'),
(548, 600, DATEADD(HOUR, 14, DATEADD(DAY, -1, @BugunSaat)), NULL, N'Aktif');
SET IDENTITY_INSERT dbo.Konaklama OFF;
SET IDENTITY_INSERT dbo.KonaklamaHizmeti ON;
INSERT INTO dbo.KonaklamaHizmeti (KonaklamaHizmetiId, KonaklamaId, EkHizmetId, Adet, UygulananBirimFiyat, Tarih) VALUES
(1, 2, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -179, @BugunSaat))),
(2, 3, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -180, @BugunSaat))),
(3, 4, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -178, @BugunSaat))),
(4, 4, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -180, @BugunSaat))),
(5, 6, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -177, @BugunSaat))),
(6, 7, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -178, @BugunSaat))),
(7, 9, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -177, @BugunSaat))),
(8, 9, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -178, @BugunSaat))),
(9, 13, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -176, @BugunSaat))),
(10, 13, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -177, @BugunSaat))),
(11, 14, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -178, @BugunSaat))),
(12, 15, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -174, @BugunSaat))),
(13, 16, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -176, @BugunSaat))),
(14, 18, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -174, @BugunSaat))),
(15, 18, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -177, @BugunSaat))),
(16, 18, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -171, @BugunSaat))),
(17, 21, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -174, @BugunSaat))),
(18, 22, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -176, @BugunSaat))),
(19, 22, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -175, @BugunSaat))),
(20, 23, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -176, @BugunSaat))),
(21, 23, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -175, @BugunSaat))),
(22, 23, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -175, @BugunSaat))),
(23, 24, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -175, @BugunSaat))),
(24, 25, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -175, @BugunSaat))),
(25, 25, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -176, @BugunSaat))),
(26, 27, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -173, @BugunSaat))),
(27, 27, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -174, @BugunSaat))),
(28, 28, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -173, @BugunSaat))),
(29, 28, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -172, @BugunSaat))),
(30, 28, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -172, @BugunSaat))),
(31, 29, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -175, @BugunSaat))),
(32, 31, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -174, @BugunSaat))),
(33, 32, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -169, @BugunSaat))),
(34, 32, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -170, @BugunSaat))),
(35, 33, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -170, @BugunSaat))),
(36, 33, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -172, @BugunSaat))),
(37, 33, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -173, @BugunSaat))),
(38, 34, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -169, @BugunSaat))),
(39, 34, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -169, @BugunSaat))),
(40, 34, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -170, @BugunSaat))),
(41, 36, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -166, @BugunSaat))),
(42, 36, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -167, @BugunSaat))),
(43, 37, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -170, @BugunSaat))),
(44, 38, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -170, @BugunSaat))),
(45, 38, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -171, @BugunSaat))),
(46, 39, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -169, @BugunSaat))),
(47, 43, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -167, @BugunSaat))),
(48, 43, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -168, @BugunSaat))),
(49, 43, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -167, @BugunSaat))),
(50, 44, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -168, @BugunSaat))),
(51, 44, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -166, @BugunSaat))),
(52, 45, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -165, @BugunSaat))),
(53, 45, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -168, @BugunSaat))),
(54, 45, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(55, 48, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -166, @BugunSaat))),
(56, 48, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -165, @BugunSaat))),
(57, 49, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(58, 49, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -160, @BugunSaat))),
(59, 49, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -159, @BugunSaat))),
(60, 51, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -165, @BugunSaat))),
(61, 51, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(62, 52, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(63, 52, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -159, @BugunSaat))),
(64, 53, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(65, 53, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(66, 53, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -165, @BugunSaat))),
(67, 58, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -162, @BugunSaat))),
(68, 61, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -161, @BugunSaat))),
(69, 61, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -163, @BugunSaat))),
(70, 61, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -160, @BugunSaat))),
(71, 63, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -160, @BugunSaat))),
(72, 64, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -160, @BugunSaat))),
(73, 64, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -161, @BugunSaat))),
(74, 64, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -160, @BugunSaat))),
(75, 65, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -159, @BugunSaat))),
(76, 67, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -161, @BugunSaat))),
(77, 69, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -159, @BugunSaat))),
(78, 72, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -157, @BugunSaat))),
(79, 73, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -157, @BugunSaat))),
(80, 77, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -157, @BugunSaat))),
(81, 77, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -157, @BugunSaat))),
(82, 80, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -156, @BugunSaat))),
(83, 82, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -156, @BugunSaat))),
(84, 82, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -156, @BugunSaat))),
(85, 83, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -156, @BugunSaat))),
(86, 83, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -151, @BugunSaat))),
(87, 83, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -151, @BugunSaat))),
(88, 85, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -155, @BugunSaat))),
(89, 85, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -155, @BugunSaat))),
(90, 85, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -153, @BugunSaat))),
(91, 86, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -156, @BugunSaat))),
(92, 87, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -155, @BugunSaat))),
(93, 87, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -155, @BugunSaat))),
(94, 89, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -155, @BugunSaat))),
(95, 89, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -154, @BugunSaat))),
(96, 90, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -154, @BugunSaat))),
(97, 90, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -154, @BugunSaat))),
(98, 91, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -152, @BugunSaat))),
(99, 91, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -154, @BugunSaat))),
(100, 91, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -153, @BugunSaat))),
(101, 93, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -152, @BugunSaat))),
(102, 93, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -153, @BugunSaat))),
(103, 93, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -150, @BugunSaat))),
(104, 94, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -151, @BugunSaat))),
(105, 94, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -152, @BugunSaat))),
(106, 97, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -152, @BugunSaat))),
(107, 97, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -150, @BugunSaat))),
(108, 97, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -150, @BugunSaat))),
(109, 99, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -145, @BugunSaat))),
(110, 99, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -145, @BugunSaat))),
(111, 100, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -150, @BugunSaat))),
(112, 100, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -149, @BugunSaat))),
(113, 100, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -149, @BugunSaat))),
(114, 103, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -149, @BugunSaat))),
(115, 104, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -146, @BugunSaat))),
(116, 105, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -148, @BugunSaat))),
(117, 107, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -148, @BugunSaat))),
(118, 107, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -148, @BugunSaat))),
(119, 107, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -149, @BugunSaat))),
(120, 108, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -148, @BugunSaat))),
(121, 109, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -147, @BugunSaat))),
(122, 109, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -147, @BugunSaat))),
(123, 109, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -146, @BugunSaat))),
(124, 110, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -146, @BugunSaat))),
(125, 113, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -148, @BugunSaat))),
(126, 113, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -144, @BugunSaat))),
(127, 113, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -148, @BugunSaat))),
(128, 116, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -146, @BugunSaat))),
(129, 118, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -146, @BugunSaat))),
(130, 120, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -144, @BugunSaat))),
(131, 121, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -145, @BugunSaat))),
(132, 124, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -143, @BugunSaat))),
(133, 126, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -141, @BugunSaat))),
(134, 126, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -141, @BugunSaat))),
(135, 126, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -144, @BugunSaat))),
(136, 128, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -143, @BugunSaat))),
(137, 131, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -141, @BugunSaat))),
(138, 131, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -139, @BugunSaat))),
(139, 132, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -141, @BugunSaat))),
(140, 133, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -141, @BugunSaat))),
(141, 133, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -140, @BugunSaat))),
(142, 133, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -140, @BugunSaat))),
(143, 134, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -142, @BugunSaat))),
(144, 134, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -140, @BugunSaat))),
(145, 135, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -140, @BugunSaat))),
(146, 135, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -138, @BugunSaat))),
(147, 135, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -141, @BugunSaat))),
(148, 137, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -138, @BugunSaat))),
(149, 138, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -139, @BugunSaat))),
(150, 138, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -137, @BugunSaat))),
(151, 138, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -137, @BugunSaat))),
(152, 141, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -139, @BugunSaat))),
(153, 141, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -138, @BugunSaat))),
(154, 142, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -139, @BugunSaat))),
(155, 144, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -137, @BugunSaat))),
(156, 144, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -135, @BugunSaat))),
(157, 145, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -138, @BugunSaat))),
(158, 145, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -137, @BugunSaat))),
(159, 146, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -135, @BugunSaat))),
(160, 146, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -136, @BugunSaat))),
(161, 147, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -135, @BugunSaat))),
(162, 148, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -136, @BugunSaat))),
(163, 152, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(164, 152, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(165, 152, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -136, @BugunSaat))),
(166, 154, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -134, @BugunSaat))),
(167, 154, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -132, @BugunSaat))),
(168, 156, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -135, @BugunSaat))),
(169, 156, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -133, @BugunSaat))),
(170, 156, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -134, @BugunSaat))),
(171, 158, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -132, @BugunSaat))),
(172, 160, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -132, @BugunSaat))),
(173, 160, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -133, @BugunSaat))),
(174, 160, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(175, 161, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -133, @BugunSaat))),
(176, 161, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(177, 163, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -134, @BugunSaat))),
(178, 164, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -130, @BugunSaat))),
(179, 165, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(180, 166, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -130, @BugunSaat))),
(181, 166, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(182, 168, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(183, 169, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(184, 169, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -131, @BugunSaat))),
(185, 172, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -126, @BugunSaat))),
(186, 173, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -128, @BugunSaat))),
(187, 173, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -129, @BugunSaat))),
(188, 174, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -126, @BugunSaat))),
(189, 176, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -127, @BugunSaat))),
(190, 178, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -125, @BugunSaat))),
(191, 179, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -126, @BugunSaat))),
(192, 179, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -127, @BugunSaat))),
(193, 179, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -126, @BugunSaat))),
(194, 180, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -126, @BugunSaat))),
(195, 180, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -125, @BugunSaat))),
(196, 187, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -124, @BugunSaat))),
(197, 189, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -121, @BugunSaat))),
(198, 190, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -124, @BugunSaat))),
(199, 190, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -125, @BugunSaat))),
(200, 191, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -124, @BugunSaat))),
(201, 191, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -125, @BugunSaat))),
(202, 192, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -121, @BugunSaat))),
(203, 192, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -120, @BugunSaat))),
(204, 192, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -121, @BugunSaat))),
(205, 193, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -122, @BugunSaat))),
(206, 194, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -121, @BugunSaat))),
(207, 194, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -122, @BugunSaat))),
(208, 194, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -119, @BugunSaat))),
(209, 195, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -121, @BugunSaat))),
(210, 197, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -123, @BugunSaat))),
(211, 197, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -120, @BugunSaat))),
(212, 197, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -120, @BugunSaat))),
(213, 202, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -118, @BugunSaat))),
(214, 202, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -118, @BugunSaat))),
(215, 203, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -114, @BugunSaat))),
(216, 204, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -118, @BugunSaat))),
(217, 204, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -115, @BugunSaat))),
(218, 205, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -117, @BugunSaat))),
(219, 205, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -119, @BugunSaat))),
(220, 207, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -115, @BugunSaat))),
(221, 208, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -115, @BugunSaat))),
(222, 210, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -113, @BugunSaat))),
(223, 211, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -115, @BugunSaat))),
(224, 211, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -112, @BugunSaat))),
(225, 212, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -116, @BugunSaat))),
(226, 213, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -115, @BugunSaat))),
(227, 214, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -112, @BugunSaat))),
(228, 215, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -114, @BugunSaat))),
(229, 216, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -112, @BugunSaat))),
(230, 217, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -113, @BugunSaat))),
(231, 218, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -114, @BugunSaat))),
(232, 219, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -112, @BugunSaat))),
(233, 220, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -113, @BugunSaat))),
(234, 220, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -113, @BugunSaat))),
(235, 223, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -111, @BugunSaat))),
(236, 224, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -112, @BugunSaat))),
(237, 225, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -109, @BugunSaat))),
(238, 225, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -112, @BugunSaat))),
(239, 227, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(240, 227, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(241, 227, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -109, @BugunSaat))),
(242, 228, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -108, @BugunSaat))),
(243, 228, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -111, @BugunSaat))),
(244, 230, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -108, @BugunSaat))),
(245, 230, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(246, 230, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -109, @BugunSaat))),
(247, 231, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(248, 232, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(249, 232, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(250, 232, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -109, @BugunSaat))),
(251, 233, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -110, @BugunSaat))),
(252, 236, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -104, @BugunSaat))),
(253, 237, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -107, @BugunSaat))),
(254, 238, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -108, @BugunSaat))),
(255, 238, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -106, @BugunSaat))),
(256, 238, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -107, @BugunSaat))),
(257, 240, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -104, @BugunSaat))),
(258, 241, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -107, @BugunSaat))),
(259, 241, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -106, @BugunSaat))),
(260, 241, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -104, @BugunSaat))),
(261, 242, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -107, @BugunSaat))),
(262, 242, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -106, @BugunSaat))),
(263, 243, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -106, @BugunSaat))),
(264, 244, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -106, @BugunSaat))),
(265, 246, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -104, @BugunSaat))),
(266, 246, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -102, @BugunSaat))),
(267, 246, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -102, @BugunSaat))),
(268, 247, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -104, @BugunSaat))),
(269, 247, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -103, @BugunSaat))),
(270, 248, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -100, @BugunSaat))),
(271, 248, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -102, @BugunSaat))),
(272, 249, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -102, @BugunSaat))),
(273, 249, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -103, @BugunSaat))),
(274, 250, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -102, @BugunSaat))),
(275, 251, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -103, @BugunSaat))),
(276, 251, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -103, @BugunSaat))),
(277, 252, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -100, @BugunSaat))),
(278, 252, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -100, @BugunSaat))),
(279, 252, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -99, @BugunSaat))),
(280, 253, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -98, @BugunSaat))),
(281, 254, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -100, @BugunSaat))),
(282, 255, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -102, @BugunSaat))),
(283, 255, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -96, @BugunSaat))),
(284, 255, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -95, @BugunSaat))),
(285, 256, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -101, @BugunSaat))),
(286, 257, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -101, @BugunSaat))),
(287, 257, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -96, @BugunSaat))),
(288, 258, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -96, @BugunSaat))),
(289, 258, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -95, @BugunSaat))),
(290, 258, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -101, @BugunSaat))),
(291, 260, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -100, @BugunSaat))),
(292, 260, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -95, @BugunSaat))),
(293, 261, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -95, @BugunSaat))),
(294, 261, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -99, @BugunSaat))),
(295, 261, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -97, @BugunSaat))),
(296, 263, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -93, @BugunSaat))),
(297, 263, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -93, @BugunSaat))),
(298, 263, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -93, @BugunSaat))),
(299, 264, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -97, @BugunSaat))),
(300, 264, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -99, @BugunSaat))),
(301, 264, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -97, @BugunSaat))),
(302, 266, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -98, @BugunSaat))),
(303, 269, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -94, @BugunSaat))),
(304, 272, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -96, @BugunSaat))),
(305, 273, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -94, @BugunSaat))),
(306, 274, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(307, 274, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -93, @BugunSaat))),
(308, 274, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(309, 275, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -93, @BugunSaat))),
(310, 275, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -90, @BugunSaat))),
(311, 277, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(312, 278, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -91, @BugunSaat))),
(313, 279, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(314, 279, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(315, 279, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(316, 280, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -92, @BugunSaat))),
(317, 281, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -90, @BugunSaat))),
(318, 281, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -89, @BugunSaat))),
(319, 281, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -89, @BugunSaat))),
(320, 283, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -90, @BugunSaat))),
(321, 283, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -86, @BugunSaat))),
(322, 283, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -90, @BugunSaat))),
(323, 284, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -89, @BugunSaat))),
(324, 284, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -89, @BugunSaat))),
(325, 285, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -88, @BugunSaat))),
(326, 285, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -88, @BugunSaat))),
(327, 285, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -90, @BugunSaat))),
(328, 286, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -87, @BugunSaat))),
(329, 286, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -88, @BugunSaat))),
(330, 288, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -86, @BugunSaat))),
(331, 289, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -86, @BugunSaat))),
(332, 289, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -89, @BugunSaat))),
(333, 289, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -87, @BugunSaat))),
(334, 290, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -86, @BugunSaat))),
(335, 290, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -86, @BugunSaat))),
(336, 291, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -85, @BugunSaat))),
(337, 291, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -87, @BugunSaat))),
(338, 291, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -88, @BugunSaat))),
(339, 292, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -85, @BugunSaat))),
(340, 294, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -87, @BugunSaat))),
(341, 294, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -87, @BugunSaat))),
(342, 294, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(343, 296, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(344, 296, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(345, 300, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(346, 300, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(347, 302, 1, 1, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -83, @BugunSaat))),
(348, 302, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -84, @BugunSaat))),
(349, 303, 4, 1, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(350, 303, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(351, 303, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(352, 304, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(353, 304, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -82, @BugunSaat))),
(354, 305, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -76, @BugunSaat))),
(355, 305, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -79, @BugunSaat))),
(356, 307, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -80, @BugunSaat))),
(357, 308, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -78, @BugunSaat))),
(358, 309, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -78, @BugunSaat))),
(359, 312, 2, 3, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -77, @BugunSaat))),
(360, 314, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -79, @BugunSaat))),
(361, 315, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -78, @BugunSaat))),
(362, 315, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -77, @BugunSaat))),
(363, 315, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -78, @BugunSaat))),
(364, 316, 6, 1, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -78, @BugunSaat))),
(365, 316, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -79, @BugunSaat))),
(366, 318, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -76, @BugunSaat))),
(367, 319, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -78, @BugunSaat))),
(368, 319, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -77, @BugunSaat))),
(369, 320, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -76, @BugunSaat))),
(370, 320, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -74, @BugunSaat))),
(371, 321, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -76, @BugunSaat))),
(372, 321, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -75, @BugunSaat))),
(373, 324, 6, 3, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -75, @BugunSaat))),
(374, 325, 3, 1, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -74, @BugunSaat))),
(375, 327, 4, 3, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -73, @BugunSaat))),
(376, 327, 8, 1, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -74, @BugunSaat))),
(377, 329, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -73, @BugunSaat))),
(378, 330, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -71, @BugunSaat))),
(379, 330, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -71, @BugunSaat))),
(380, 335, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -68, @BugunSaat))),
(381, 336, 2, 1, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -71, @BugunSaat))),
(382, 337, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -71, @BugunSaat))),
(383, 339, 5, 1, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -71, @BugunSaat))),
(384, 340, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -64, @BugunSaat))),
(385, 341, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -70, @BugunSaat))),
(386, 343, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -70, @BugunSaat))),
(387, 345, 3, 3, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -69, @BugunSaat))),
(388, 346, 7, 1, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -66, @BugunSaat))),
(389, 347, 7, 2, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -67, @BugunSaat))),
(390, 348, 6, 2, 552.5, DATEADD(HOUR, 20, DATEADD(DAY, -66, @BugunSaat))),
(391, 349, 8, 3, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -68, @BugunSaat))),
(392, 350, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -64, @BugunSaat))),
(393, 352, 8, 2, 425.0, DATEADD(HOUR, 20, DATEADD(DAY, -65, @BugunSaat))),
(394, 352, 3, 2, 187.0, DATEADD(HOUR, 20, DATEADD(DAY, -65, @BugunSaat))),
(395, 352, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -67, @BugunSaat))),
(396, 354, 4, 2, 1020.0, DATEADD(HOUR, 20, DATEADD(DAY, -65, @BugunSaat))),
(397, 354, 2, 2, 153.0, DATEADD(HOUR, 20, DATEADD(DAY, -62, @BugunSaat))),
(398, 355, 5, 3, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -62, @BugunSaat))),
(399, 356, 1, 3, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -66, @BugunSaat))),
(400, 357, 7, 3, 127.5, DATEADD(HOUR, 20, DATEADD(DAY, -66, @BugunSaat))),
(401, 361, 5, 2, 765.0, DATEADD(HOUR, 20, DATEADD(DAY, -63, @BugunSaat))),
(402, 361, 1, 2, 212.5, DATEADD(HOUR, 20, DATEADD(DAY, -62, @BugunSaat))),
(403, 362, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -59, @BugunSaat))),
(404, 367, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -59, @BugunSaat))),
(405, 370, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -58, @BugunSaat))),
(406, 371, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -58, @BugunSaat))),
(407, 372, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -60, @BugunSaat))),
(408, 372, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -60, @BugunSaat))),
(409, 372, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -60, @BugunSaat))),
(410, 373, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -59, @BugunSaat))),
(411, 373, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -59, @BugunSaat))),
(412, 374, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -57, @BugunSaat))),
(413, 375, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -58, @BugunSaat))),
(414, 378, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -57, @BugunSaat))),
(415, 379, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -57, @BugunSaat))),
(416, 379, 3, 1, 220, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(417, 380, 3, 1, 220, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(418, 382, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(419, 383, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -53, @BugunSaat))),
(420, 383, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -55, @BugunSaat))),
(421, 383, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(422, 384, 5, 2, 900, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(423, 384, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -49, @BugunSaat))),
(424, 385, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(425, 385, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(426, 386, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -55, @BugunSaat))),
(427, 386, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(428, 386, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -56, @BugunSaat))),
(429, 388, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(430, 389, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -55, @BugunSaat))),
(431, 391, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -53, @BugunSaat))),
(432, 393, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(433, 393, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(434, 393, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(435, 394, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(436, 396, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -51, @BugunSaat))),
(437, 397, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -52, @BugunSaat))),
(438, 400, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -50, @BugunSaat))),
(439, 400, 5, 2, 900, DATEADD(HOUR, 20, DATEADD(DAY, -49, @BugunSaat))),
(440, 400, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -50, @BugunSaat))),
(441, 403, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -51, @BugunSaat))),
(442, 404, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -49, @BugunSaat))),
(443, 405, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -48, @BugunSaat))),
(444, 406, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -46, @BugunSaat))),
(445, 407, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -49, @BugunSaat))),
(446, 407, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -48, @BugunSaat))),
(447, 407, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -49, @BugunSaat))),
(448, 409, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -48, @BugunSaat))),
(449, 414, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -47, @BugunSaat))),
(450, 414, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -46, @BugunSaat))),
(451, 417, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -43, @BugunSaat))),
(452, 421, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -44, @BugunSaat))),
(453, 421, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -42, @BugunSaat))),
(454, 422, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -43, @BugunSaat))),
(455, 422, 3, 2, 220, DATEADD(HOUR, 20, DATEADD(DAY, -43, @BugunSaat))),
(456, 422, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -41, @BugunSaat))),
(457, 424, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -40, @BugunSaat))),
(458, 424, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -40, @BugunSaat))),
(459, 424, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -41, @BugunSaat))),
(460, 425, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -41, @BugunSaat))),
(461, 425, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -38, @BugunSaat))),
(462, 427, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -41, @BugunSaat))),
(463, 428, 3, 2, 220, DATEADD(HOUR, 20, DATEADD(DAY, -38, @BugunSaat))),
(464, 429, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -41, @BugunSaat))),
(465, 429, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(466, 431, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -39, @BugunSaat))),
(467, 431, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(468, 432, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -39, @BugunSaat))),
(469, 432, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -38, @BugunSaat))),
(470, 433, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -38, @BugunSaat))),
(471, 434, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -38, @BugunSaat))),
(472, 434, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -35, @BugunSaat))),
(473, 435, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(474, 435, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(475, 436, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -36, @BugunSaat))),
(476, 437, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -38, @BugunSaat))),
(477, 437, 3, 2, 220, DATEADD(HOUR, 20, DATEADD(DAY, -36, @BugunSaat))),
(478, 439, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -36, @BugunSaat))),
(479, 439, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -35, @BugunSaat))),
(480, 439, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -36, @BugunSaat))),
(481, 440, 5, 2, 900, DATEADD(HOUR, 20, DATEADD(DAY, -35, @BugunSaat))),
(482, 440, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -36, @BugunSaat))),
(483, 440, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(484, 441, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -30, @BugunSaat))),
(485, 441, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(486, 441, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -29, @BugunSaat))),
(487, 442, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(488, 442, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(489, 442, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(490, 443, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(491, 445, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(492, 445, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(493, 445, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(494, 446, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(495, 446, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -31, @BugunSaat))),
(496, 446, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(497, 447, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -35, @BugunSaat))),
(498, 447, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(499, 447, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(500, 448, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -34, @BugunSaat))),
(501, 449, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(502, 449, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(503, 449, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(504, 450, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(505, 450, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(506, 450, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -31, @BugunSaat))),
(507, 451, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -31, @BugunSaat))),
(508, 452, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -33, @BugunSaat))),
(509, 452, 4, 3, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(510, 452, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -31, @BugunSaat))),
(511, 453, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -32, @BugunSaat))),
(512, 454, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -31, @BugunSaat))),
(513, 456, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -30, @BugunSaat))),
(514, 456, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -28, @BugunSaat))),
(515, 456, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -29, @BugunSaat))),
(516, 458, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -29, @BugunSaat))),
(517, 459, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -30, @BugunSaat))),
(518, 460, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -29, @BugunSaat))),
(519, 460, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -29, @BugunSaat))),
(520, 461, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -28, @BugunSaat))),
(521, 463, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -22, @BugunSaat))),
(522, 465, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -26, @BugunSaat))),
(523, 465, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -28, @BugunSaat))),
(524, 467, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -25, @BugunSaat))),
(525, 467, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -27, @BugunSaat))),
(526, 467, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -25, @BugunSaat))),
(527, 469, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(528, 470, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(529, 471, 4, 3, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(530, 471, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -25, @BugunSaat))),
(531, 472, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(532, 472, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(533, 473, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(534, 476, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(535, 476, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(536, 476, 3, 1, 220, DATEADD(HOUR, 20, DATEADD(DAY, -22, @BugunSaat))),
(537, 477, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -24, @BugunSaat))),
(538, 477, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(539, 477, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(540, 479, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(541, 479, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(542, 481, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -18, @BugunSaat))),
(543, 481, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -22, @BugunSaat))),
(544, 481, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -19, @BugunSaat))),
(545, 483, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -23, @BugunSaat))),
(546, 485, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -21, @BugunSaat))),
(547, 485, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -20, @BugunSaat))),
(548, 485, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -20, @BugunSaat))),
(549, 486, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -20, @BugunSaat))),
(550, 487, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -20, @BugunSaat))),
(551, 487, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -21, @BugunSaat))),
(552, 488, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -19, @BugunSaat))),
(553, 488, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -20, @BugunSaat))),
(554, 488, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -20, @BugunSaat))),
(555, 490, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -19, @BugunSaat))),
(556, 493, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -13, @BugunSaat))),
(557, 494, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -14, @BugunSaat))),
(558, 494, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -16, @BugunSaat))),
(559, 494, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -15, @BugunSaat))),
(560, 495, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -17, @BugunSaat))),
(561, 495, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -18, @BugunSaat))),
(562, 495, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -16, @BugunSaat))),
(563, 497, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -17, @BugunSaat))),
(564, 497, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -16, @BugunSaat))),
(565, 497, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -17, @BugunSaat))),
(566, 499, 3, 1, 220, DATEADD(HOUR, 20, DATEADD(DAY, -17, @BugunSaat))),
(567, 499, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -16, @BugunSaat))),
(568, 502, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -13, @BugunSaat))),
(569, 503, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -15, @BugunSaat))),
(570, 503, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -14, @BugunSaat))),
(571, 505, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -12, @BugunSaat))),
(572, 506, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -13, @BugunSaat))),
(573, 507, 3, 2, 220, DATEADD(HOUR, 20, DATEADD(DAY, -14, @BugunSaat))),
(574, 507, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -12, @BugunSaat))),
(575, 508, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -11, @BugunSaat))),
(576, 508, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -11, @BugunSaat))),
(577, 508, 6, 3, 650, DATEADD(HOUR, 20, DATEADD(DAY, -13, @BugunSaat))),
(578, 509, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -11, @BugunSaat))),
(579, 510, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -11, @BugunSaat))),
(580, 511, 3, 2, 220, DATEADD(HOUR, 20, DATEADD(DAY, -12, @BugunSaat))),
(581, 511, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -11, @BugunSaat))),
(582, 512, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -11, @BugunSaat))),
(583, 512, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -12, @BugunSaat))),
(584, 512, 1, 3, 250, DATEADD(HOUR, 20, DATEADD(DAY, -10, @BugunSaat))),
(585, 513, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -10, @BugunSaat))),
(586, 515, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -8, @BugunSaat))),
(587, 515, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -4, @BugunSaat))),
(588, 516, 4, 3, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -10, @BugunSaat))),
(589, 517, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -10, @BugunSaat))),
(590, 518, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -9, @BugunSaat))),
(591, 520, 2, 3, 180, DATEADD(HOUR, 20, DATEADD(DAY, -9, @BugunSaat))),
(592, 521, 3, 1, 220, DATEADD(HOUR, 20, DATEADD(DAY, -9, @BugunSaat))),
(593, 521, 4, 2, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -6, @BugunSaat))),
(594, 522, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -8, @BugunSaat))),
(595, 526, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -8, @BugunSaat))),
(596, 526, 4, 3, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -7, @BugunSaat))),
(597, 528, 2, 1, 180, DATEADD(HOUR, 20, DATEADD(DAY, -7, @BugunSaat))),
(598, 532, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -5, @BugunSaat))),
(599, 532, 7, 1, 150, DATEADD(HOUR, 20, DATEADD(DAY, -6, @BugunSaat))),
(600, 534, 5, 2, 900, DATEADD(HOUR, 20, DATEADD(DAY, -6, @BugunSaat))),
(601, 534, 8, 2, 500, DATEADD(HOUR, 20, DATEADD(DAY, -5, @BugunSaat))),
(602, 535, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -5, @BugunSaat))),
(603, 536, 7, 2, 150, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(604, 537, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -5, @BugunSaat))),
(605, 538, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(606, 538, 6, 1, 650, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(607, 538, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -4, @BugunSaat))),
(608, 539, 6, 2, 650, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(609, 539, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -2, @BugunSaat))),
(610, 539, 5, 1, 900, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(611, 541, 8, 1, 500, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(612, 541, 4, 1, 1200, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(613, 542, 3, 2, 220, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(614, 543, 2, 2, 180, DATEADD(HOUR, 20, DATEADD(DAY, -3, @BugunSaat))),
(615, 544, 8, 3, 500, DATEADD(HOUR, 20, DATEADD(DAY, -1, @BugunSaat))),
(616, 544, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -2, @BugunSaat))),
(617, 545, 7, 3, 150, DATEADD(HOUR, 20, DATEADD(DAY, -1, @BugunSaat))),
(618, 545, 1, 2, 250, DATEADD(HOUR, 20, DATEADD(DAY, -1, @BugunSaat))),
(619, 545, 3, 3, 220, DATEADD(HOUR, 20, DATEADD(DAY, -2, @BugunSaat))),
(620, 547, 1, 1, 250, DATEADD(HOUR, 20, DATEADD(DAY, -1, @BugunSaat))),
(621, 547, 3, 1, 220, DATEADD(HOUR, 20, DATEADD(DAY, -1, @BugunSaat))),
(622, 548, 5, 3, 900, DATEADD(HOUR, 20, DATEADD(DAY, -1, @BugunSaat)));
SET IDENTITY_INSERT dbo.KonaklamaHizmeti OFF;

-- Tamamlanan her konaklamanin odemesi: gecelik fiyatlar + ek hizmetler
INSERT INTO dbo.Odeme (KonaklamaId, Tutar, OdemeYontemi, OdemeTarihi)
SELECT k.KonaklamaId,
       f.OdaTutari + ISNULL(h.HizmetTutari, 0),
       CASE k.KonaklamaId % 3 WHEN 0 THEN N'Nakit' WHEN 1 THEN N'KrediKarti' ELSE N'Havale' END,
       k.CheckOutZamani
FROM dbo.Konaklama AS k
JOIN dbo.Rezervasyon AS r ON r.RezervasyonId = k.RezervasyonId
JOIN dbo.Oda AS o ON o.OdaId = r.OdaId
CROSS APPLY (SELECT SUM(g.GecelikFiyat) AS OdaTutari
             FROM dbo.fn_GeceFiyatlari(o.OdaTipiId, r.GirisTarihi, r.CikisTarihi) AS g) AS f
OUTER APPLY (SELECT SUM(kh.Adet * kh.UygulananBirimFiyat) AS HizmetTutari
             FROM dbo.KonaklamaHizmeti AS kh
             WHERE kh.KonaklamaId = k.KonaklamaId) AS h
WHERE k.Durum = N'Tamamlandi';

SET IDENTITY_INSERT dbo.TemizlikKaydi ON;
INSERT INTO dbo.TemizlikKaydi (TemizlikKaydiId, OdaId, PersonelId, TemizlikTarihi, Aciklama) VALUES
(1, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -179, @BugunSaat)), N'Çıkış sonrası temizlik'),
(2, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -176, @BugunSaat)), N'Çıkış sonrası temizlik'),
(3, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -179, @BugunSaat)), N'Çıkış sonrası temizlik'),
(4, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -178, @BugunSaat)), N'Çıkış sonrası temizlik'),
(5, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -178, @BugunSaat)), N'Çıkış sonrası temizlik'),
(6, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -177, @BugunSaat)), N'Çıkış sonrası temizlik'),
(7, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -178, @BugunSaat)), N'Çıkış sonrası temizlik'),
(8, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -175, @BugunSaat)), N'Çıkış sonrası temizlik'),
(9, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -176, @BugunSaat)), N'Çıkış sonrası temizlik'),
(10, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -176, @BugunSaat)), N'Çıkış sonrası temizlik'),
(11, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -175, @BugunSaat)), N'Çıkış sonrası temizlik'),
(12, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -175, @BugunSaat)), N'Çıkış sonrası temizlik'),
(13, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -174, @BugunSaat)), N'Çıkış sonrası temizlik'),
(14, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -176, @BugunSaat)), N'Çıkış sonrası temizlik'),
(15, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -174, @BugunSaat)), N'Çıkış sonrası temizlik'),
(16, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -176, @BugunSaat)), N'Çıkış sonrası temizlik'),
(17, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -170, @BugunSaat)), N'Çıkış sonrası temizlik'),
(18, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -170, @BugunSaat)), N'Çıkış sonrası temizlik'),
(19, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -176, @BugunSaat)), N'Çıkış sonrası temizlik'),
(20, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -170, @BugunSaat)), N'Çıkış sonrası temizlik'),
(21, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -173, @BugunSaat)), N'Çıkış sonrası temizlik'),
(22, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(23, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -175, @BugunSaat)), N'Çıkış sonrası temizlik'),
(24, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -174, @BugunSaat)), N'Çıkış sonrası temizlik'),
(25, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -171, @BugunSaat)), N'Çıkış sonrası temizlik'),
(26, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(27, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -173, @BugunSaat)), N'Çıkış sonrası temizlik'),
(28, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -172, @BugunSaat)), N'Çıkış sonrası temizlik'),
(29, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -173, @BugunSaat)), N'Çıkış sonrası temizlik'),
(30, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -171, @BugunSaat)), N'Çıkış sonrası temizlik'),
(31, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -173, @BugunSaat)), N'Çıkış sonrası temizlik'),
(32, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -168, @BugunSaat)), N'Çıkış sonrası temizlik'),
(33, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -170, @BugunSaat)), N'Çıkış sonrası temizlik'),
(34, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(35, 8, 4, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(36, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -165, @BugunSaat)), N'Çıkış sonrası temizlik'),
(37, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(38, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(39, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -169, @BugunSaat)), N'Çıkış sonrası temizlik'),
(40, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -165, @BugunSaat)), N'Çıkış sonrası temizlik'),
(41, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -168, @BugunSaat)), N'Çıkış sonrası temizlik'),
(42, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -165, @BugunSaat)), N'Çıkış sonrası temizlik'),
(43, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -167, @BugunSaat)), N'Çıkış sonrası temizlik'),
(44, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -166, @BugunSaat)), N'Çıkış sonrası temizlik'),
(45, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -163, @BugunSaat)), N'Çıkış sonrası temizlik'),
(46, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -165, @BugunSaat)), N'Çıkış sonrası temizlik'),
(47, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -165, @BugunSaat)), N'Çıkış sonrası temizlik'),
(48, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -165, @BugunSaat)), N'Çıkış sonrası temizlik'),
(49, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -159, @BugunSaat)), N'Çıkış sonrası temizlik'),
(50, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -162, @BugunSaat)), N'Çıkış sonrası temizlik'),
(51, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -163, @BugunSaat)), N'Çıkış sonrası temizlik'),
(52, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -159, @BugunSaat)), N'Çıkış sonrası temizlik'),
(53, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -163, @BugunSaat)), N'Çıkış sonrası temizlik'),
(54, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -160, @BugunSaat)), N'Çıkış sonrası temizlik'),
(55, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -161, @BugunSaat)), N'Çıkış sonrası temizlik'),
(56, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -162, @BugunSaat)), N'Çıkış sonrası temizlik'),
(57, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -160, @BugunSaat)), N'Çıkış sonrası temizlik'),
(58, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -162, @BugunSaat)), N'Çıkış sonrası temizlik'),
(59, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -159, @BugunSaat)), N'Çıkış sonrası temizlik'),
(60, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -159, @BugunSaat)), N'Çıkış sonrası temizlik'),
(61, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -160, @BugunSaat)), N'Çıkış sonrası temizlik'),
(62, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -161, @BugunSaat)), N'Çıkış sonrası temizlik'),
(63, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -160, @BugunSaat)), N'Çıkış sonrası temizlik'),
(64, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -160, @BugunSaat)), N'Çıkış sonrası temizlik'),
(65, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -159, @BugunSaat)), N'Çıkış sonrası temizlik'),
(66, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -160, @BugunSaat)), N'Çıkış sonrası temizlik'),
(67, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -159, @BugunSaat)), N'Çıkış sonrası temizlik'),
(68, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -158, @BugunSaat)), N'Çıkış sonrası temizlik'),
(69, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -158, @BugunSaat)), N'Çıkış sonrası temizlik'),
(70, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -158, @BugunSaat)), N'Çıkış sonrası temizlik'),
(71, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -157, @BugunSaat)), N'Çıkış sonrası temizlik'),
(72, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -157, @BugunSaat)), N'Çıkış sonrası temizlik'),
(73, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -156, @BugunSaat)), N'Çıkış sonrası temizlik'),
(74, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -152, @BugunSaat)), N'Çıkış sonrası temizlik'),
(75, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -157, @BugunSaat)), N'Çıkış sonrası temizlik'),
(76, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -157, @BugunSaat)), N'Çıkış sonrası temizlik'),
(77, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -156, @BugunSaat)), N'Çıkış sonrası temizlik'),
(78, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -154, @BugunSaat)), N'Çıkış sonrası temizlik'),
(79, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -153, @BugunSaat)), N'Çıkış sonrası temizlik'),
(80, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -155, @BugunSaat)), N'Çıkış sonrası temizlik'),
(81, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -150, @BugunSaat)), N'Çıkış sonrası temizlik'),
(82, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -153, @BugunSaat)), N'Çıkış sonrası temizlik'),
(83, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -151, @BugunSaat)), N'Çıkış sonrası temizlik'),
(84, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -153, @BugunSaat)), N'Çıkış sonrası temizlik'),
(85, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -153, @BugunSaat)), N'Çıkış sonrası temizlik'),
(86, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -153, @BugunSaat)), N'Çıkış sonrası temizlik'),
(87, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -152, @BugunSaat)), N'Çıkış sonrası temizlik'),
(88, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -150, @BugunSaat)), N'Çıkış sonrası temizlik'),
(89, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -154, @BugunSaat)), N'Çıkış sonrası temizlik'),
(90, 8, 4, DATEADD(HOUR, 13, DATEADD(DAY, -152, @BugunSaat)), N'Çıkış sonrası temizlik'),
(91, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -152, @BugunSaat)), N'Çıkış sonrası temizlik'),
(92, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -149, @BugunSaat)), N'Çıkış sonrası temizlik'),
(93, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -149, @BugunSaat)), N'Çıkış sonrası temizlik'),
(94, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -151, @BugunSaat)), N'Çıkış sonrası temizlik'),
(95, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -148, @BugunSaat)), N'Çıkış sonrası temizlik'),
(96, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -150, @BugunSaat)), N'Çıkış sonrası temizlik'),
(97, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -150, @BugunSaat)), N'Çıkış sonrası temizlik'),
(98, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -150, @BugunSaat)), N'Çıkış sonrası temizlik'),
(99, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -144, @BugunSaat)), N'Çıkış sonrası temizlik'),
(100, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -148, @BugunSaat)), N'Çıkış sonrası temizlik'),
(101, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -143, @BugunSaat)), N'Çıkış sonrası temizlik'),
(102, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -143, @BugunSaat)), N'Çıkış sonrası temizlik'),
(103, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -148, @BugunSaat)), N'Çıkış sonrası temizlik'),
(104, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -143, @BugunSaat)), N'Çıkış sonrası temizlik'),
(105, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -148, @BugunSaat)), N'Çıkış sonrası temizlik'),
(106, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -147, @BugunSaat)), N'Çıkış sonrası temizlik'),
(107, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -148, @BugunSaat)), N'Çıkış sonrası temizlik'),
(108, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -147, @BugunSaat)), N'Çıkış sonrası temizlik'),
(109, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -146, @BugunSaat)), N'Çıkış sonrası temizlik'),
(110, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -146, @BugunSaat)), N'Çıkış sonrası temizlik'),
(111, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -146, @BugunSaat)), N'Çıkış sonrası temizlik'),
(112, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -145, @BugunSaat)), N'Çıkış sonrası temizlik'),
(113, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -141, @BugunSaat)), N'Çıkış sonrası temizlik'),
(114, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -146, @BugunSaat)), N'Çıkış sonrası temizlik'),
(115, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -140, @BugunSaat)), N'Çıkış sonrası temizlik'),
(116, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -142, @BugunSaat)), N'Çıkış sonrası temizlik'),
(117, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -142, @BugunSaat)), N'Çıkış sonrası temizlik'),
(118, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -142, @BugunSaat)), N'Çıkış sonrası temizlik'),
(119, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -143, @BugunSaat)), N'Çıkış sonrası temizlik'),
(120, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -142, @BugunSaat)), N'Çıkış sonrası temizlik'),
(121, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -144, @BugunSaat)), N'Çıkış sonrası temizlik'),
(122, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -142, @BugunSaat)), N'Çıkış sonrası temizlik'),
(123, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -138, @BugunSaat)), N'Çıkış sonrası temizlik'),
(124, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -143, @BugunSaat)), N'Çıkış sonrası temizlik'),
(125, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -144, @BugunSaat)), N'Çıkış sonrası temizlik'),
(126, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -141, @BugunSaat)), N'Çıkış sonrası temizlik'),
(127, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -140, @BugunSaat)), N'Çıkış sonrası temizlik'),
(128, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -139, @BugunSaat)), N'Çıkış sonrası temizlik'),
(129, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -140, @BugunSaat)), N'Çıkış sonrası temizlik'),
(130, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -139, @BugunSaat)), N'Çıkış sonrası temizlik'),
(131, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -136, @BugunSaat)), N'Çıkış sonrası temizlik'),
(132, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -140, @BugunSaat)), N'Çıkış sonrası temizlik'),
(133, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -140, @BugunSaat)), N'Çıkış sonrası temizlik'),
(134, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -139, @BugunSaat)), N'Çıkış sonrası temizlik'),
(135, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -136, @BugunSaat)), N'Çıkış sonrası temizlik'),
(136, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -138, @BugunSaat)), N'Çıkış sonrası temizlik'),
(137, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -138, @BugunSaat)), N'Çıkış sonrası temizlik'),
(138, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -135, @BugunSaat)), N'Çıkış sonrası temizlik'),
(139, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -134, @BugunSaat)), N'Çıkış sonrası temizlik'),
(140, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -138, @BugunSaat)), N'Çıkış sonrası temizlik'),
(141, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -138, @BugunSaat)), N'Çıkış sonrası temizlik'),
(142, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -135, @BugunSaat)), N'Çıkış sonrası temizlik'),
(143, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -136, @BugunSaat)), N'Çıkış sonrası temizlik'),
(144, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -135, @BugunSaat)), N'Çıkış sonrası temizlik'),
(145, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -134, @BugunSaat)), N'Çıkış sonrası temizlik'),
(146, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -134, @BugunSaat)), N'Çıkış sonrası temizlik'),
(147, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -135, @BugunSaat)), N'Çıkış sonrası temizlik'),
(148, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -136, @BugunSaat)), N'Çıkış sonrası temizlik'),
(149, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -134, @BugunSaat)), N'Çıkış sonrası temizlik'),
(150, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -130, @BugunSaat)), N'Çıkış sonrası temizlik'),
(151, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -134, @BugunSaat)), N'Çıkış sonrası temizlik'),
(152, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -131, @BugunSaat)), N'Çıkış sonrası temizlik'),
(153, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -132, @BugunSaat)), N'Çıkış sonrası temizlik'),
(154, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -132, @BugunSaat)), N'Çıkış sonrası temizlik'),
(155, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -131, @BugunSaat)), N'Çıkış sonrası temizlik'),
(156, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -132, @BugunSaat)), N'Çıkış sonrası temizlik'),
(157, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -128, @BugunSaat)), N'Çıkış sonrası temizlik'),
(158, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -130, @BugunSaat)), N'Çıkış sonrası temizlik'),
(159, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -132, @BugunSaat)), N'Çıkış sonrası temizlik'),
(160, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -129, @BugunSaat)), N'Çıkış sonrası temizlik'),
(161, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -127, @BugunSaat)), N'Çıkış sonrası temizlik'),
(162, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -132, @BugunSaat)), N'Çıkış sonrası temizlik'),
(163, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -132, @BugunSaat)), N'Çıkış sonrası temizlik'),
(164, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -130, @BugunSaat)), N'Çıkış sonrası temizlik'),
(165, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -131, @BugunSaat)), N'Çıkış sonrası temizlik'),
(166, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -127, @BugunSaat)), N'Çıkış sonrası temizlik'),
(167, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -129, @BugunSaat)), N'Çıkış sonrası temizlik'),
(168, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -130, @BugunSaat)), N'Çıkış sonrası temizlik'),
(169, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -130, @BugunSaat)), N'Çıkış sonrası temizlik'),
(170, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -128, @BugunSaat)), N'Çıkış sonrası temizlik'),
(171, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -127, @BugunSaat)), N'Çıkış sonrası temizlik'),
(172, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -126, @BugunSaat)), N'Çıkış sonrası temizlik'),
(173, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -126, @BugunSaat)), N'Çıkış sonrası temizlik'),
(174, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -125, @BugunSaat)), N'Çıkış sonrası temizlik'),
(175, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -127, @BugunSaat)), N'Çıkış sonrası temizlik'),
(176, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -126, @BugunSaat)), N'Çıkış sonrası temizlik'),
(177, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -126, @BugunSaat)), N'Çıkış sonrası temizlik'),
(178, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -125, @BugunSaat)), N'Çıkış sonrası temizlik'),
(179, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -125, @BugunSaat)), N'Çıkış sonrası temizlik'),
(180, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -124, @BugunSaat)), N'Çıkış sonrası temizlik'),
(181, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -126, @BugunSaat)), N'Çıkış sonrası temizlik'),
(182, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -122, @BugunSaat)), N'Çıkış sonrası temizlik'),
(183, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -122, @BugunSaat)), N'Çıkış sonrası temizlik'),
(184, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -124, @BugunSaat)), N'Çıkış sonrası temizlik'),
(185, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -121, @BugunSaat)), N'Çıkış sonrası temizlik'),
(186, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -118, @BugunSaat)), N'Çıkış sonrası temizlik'),
(187, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -123, @BugunSaat)), N'Çıkış sonrası temizlik'),
(188, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -124, @BugunSaat)), N'Çıkış sonrası temizlik'),
(189, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -118, @BugunSaat)), N'Çıkış sonrası temizlik'),
(190, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -124, @BugunSaat)), N'Çıkış sonrası temizlik'),
(191, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -124, @BugunSaat)), N'Çıkış sonrası temizlik'),
(192, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -120, @BugunSaat)), N'Çıkış sonrası temizlik'),
(193, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -122, @BugunSaat)), N'Çıkış sonrası temizlik'),
(194, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -116, @BugunSaat)), N'Çıkış sonrası temizlik'),
(195, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -121, @BugunSaat)), N'Çıkış sonrası temizlik'),
(196, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -119, @BugunSaat)), N'Çıkış sonrası temizlik'),
(197, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -120, @BugunSaat)), N'Çıkış sonrası temizlik'),
(198, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -120, @BugunSaat)), N'Çıkış sonrası temizlik'),
(199, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -120, @BugunSaat)), N'Çıkış sonrası temizlik'),
(200, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -119, @BugunSaat)), N'Çıkış sonrası temizlik'),
(201, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -116, @BugunSaat)), N'Çıkış sonrası temizlik'),
(202, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -118, @BugunSaat)), N'Çıkış sonrası temizlik'),
(203, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -114, @BugunSaat)), N'Çıkış sonrası temizlik'),
(204, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -115, @BugunSaat)), N'Çıkış sonrası temizlik'),
(205, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -117, @BugunSaat)), N'Çıkış sonrası temizlik'),
(206, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -115, @BugunSaat)), N'Çıkış sonrası temizlik'),
(207, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -115, @BugunSaat)), N'Çıkış sonrası temizlik'),
(208, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -115, @BugunSaat)), N'Çıkış sonrası temizlik'),
(209, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -112, @BugunSaat)), N'Çıkış sonrası temizlik'),
(210, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -113, @BugunSaat)), N'Çıkış sonrası temizlik'),
(211, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -111, @BugunSaat)), N'Çıkış sonrası temizlik'),
(212, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -115, @BugunSaat)), N'Çıkış sonrası temizlik'),
(213, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -113, @BugunSaat)), N'Çıkış sonrası temizlik'),
(214, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -112, @BugunSaat)), N'Çıkış sonrası temizlik'),
(215, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -111, @BugunSaat)), N'Çıkış sonrası temizlik'),
(216, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -112, @BugunSaat)), N'Çıkış sonrası temizlik'),
(217, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -110, @BugunSaat)), N'Çıkış sonrası temizlik'),
(218, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -112, @BugunSaat)), N'Çıkış sonrası temizlik'),
(219, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -111, @BugunSaat)), N'Çıkış sonrası temizlik'),
(220, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -112, @BugunSaat)), N'Çıkış sonrası temizlik'),
(221, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -107, @BugunSaat)), N'Çıkış sonrası temizlik'),
(222, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -105, @BugunSaat)), N'Çıkış sonrası temizlik'),
(223, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -109, @BugunSaat)), N'Çıkış sonrası temizlik'),
(224, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -107, @BugunSaat)), N'Çıkış sonrası temizlik'),
(225, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -108, @BugunSaat)), N'Çıkış sonrası temizlik'),
(226, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -106, @BugunSaat)), N'Çıkış sonrası temizlik'),
(227, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -109, @BugunSaat)), N'Çıkış sonrası temizlik'),
(228, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -108, @BugunSaat)), N'Çıkış sonrası temizlik'),
(229, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -108, @BugunSaat)), N'Çıkış sonrası temizlik'),
(230, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -108, @BugunSaat)), N'Çıkış sonrası temizlik'),
(231, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -103, @BugunSaat)), N'Çıkış sonrası temizlik'),
(232, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -108, @BugunSaat)), N'Çıkış sonrası temizlik'),
(233, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -105, @BugunSaat)), N'Çıkış sonrası temizlik'),
(234, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -106, @BugunSaat)), N'Çıkış sonrası temizlik'),
(235, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -106, @BugunSaat)), N'Çıkış sonrası temizlik'),
(236, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -101, @BugunSaat)), N'Çıkış sonrası temizlik'),
(237, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -107, @BugunSaat)), N'Çıkış sonrası temizlik'),
(238, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -104, @BugunSaat)), N'Çıkış sonrası temizlik'),
(239, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -107, @BugunSaat)), N'Çıkış sonrası temizlik'),
(240, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -104, @BugunSaat)), N'Çıkış sonrası temizlik'),
(241, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -104, @BugunSaat)), N'Çıkış sonrası temizlik'),
(242, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -104, @BugunSaat)), N'Çıkış sonrası temizlik'),
(243, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -105, @BugunSaat)), N'Çıkış sonrası temizlik'),
(244, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -104, @BugunSaat)), N'Çıkış sonrası temizlik'),
(245, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -101, @BugunSaat)), N'Çıkış sonrası temizlik'),
(246, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -102, @BugunSaat)), N'Çıkış sonrası temizlik'),
(247, 8, 4, DATEADD(HOUR, 13, DATEADD(DAY, -97, @BugunSaat)), N'Çıkış sonrası temizlik'),
(248, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -100, @BugunSaat)), N'Çıkış sonrası temizlik'),
(249, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -102, @BugunSaat)), N'Çıkış sonrası temizlik'),
(250, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -101, @BugunSaat)), N'Çıkış sonrası temizlik'),
(251, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -102, @BugunSaat)), N'Çıkış sonrası temizlik'),
(252, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -98, @BugunSaat)), N'Çıkış sonrası temizlik'),
(253, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -97, @BugunSaat)), N'Çıkış sonrası temizlik'),
(254, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -100, @BugunSaat)), N'Çıkış sonrası temizlik'),
(255, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -95, @BugunSaat)), N'Çıkış sonrası temizlik'),
(256, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -99, @BugunSaat)), N'Çıkış sonrası temizlik'),
(257, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -94, @BugunSaat)), N'Çıkış sonrası temizlik'),
(258, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -94, @BugunSaat)), N'Çıkış sonrası temizlik'),
(259, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -99, @BugunSaat)), N'Çıkış sonrası temizlik'),
(260, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -95, @BugunSaat)), N'Çıkış sonrası temizlik'),
(261, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -95, @BugunSaat)), N'Çıkış sonrası temizlik'),
(262, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -97, @BugunSaat)), N'Çıkış sonrası temizlik'),
(263, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -93, @BugunSaat)), N'Çıkış sonrası temizlik'),
(264, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -97, @BugunSaat)), N'Çıkış sonrası temizlik'),
(265, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -95, @BugunSaat)), N'Çıkış sonrası temizlik'),
(266, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -97, @BugunSaat)), N'Çıkış sonrası temizlik'),
(267, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -94, @BugunSaat)), N'Çıkış sonrası temizlik'),
(268, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -94, @BugunSaat)), N'Çıkış sonrası temizlik'),
(269, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -94, @BugunSaat)), N'Çıkış sonrası temizlik'),
(270, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -91, @BugunSaat)), N'Çıkış sonrası temizlik'),
(271, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -94, @BugunSaat)), N'Çıkış sonrası temizlik'),
(272, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -93, @BugunSaat)), N'Çıkış sonrası temizlik'),
(273, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -92, @BugunSaat)), N'Çıkış sonrası temizlik'),
(274, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -90, @BugunSaat)), N'Çıkış sonrası temizlik'),
(275, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -90, @BugunSaat)), N'Çıkış sonrası temizlik'),
(276, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -91, @BugunSaat)), N'Çıkış sonrası temizlik'),
(277, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -91, @BugunSaat)), N'Çıkış sonrası temizlik'),
(278, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -91, @BugunSaat)), N'Çıkış sonrası temizlik'),
(279, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -91, @BugunSaat)), N'Çıkış sonrası temizlik'),
(280, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -91, @BugunSaat)), N'Çıkış sonrası temizlik'),
(281, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -89, @BugunSaat)), N'Çıkış sonrası temizlik'),
(282, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -86, @BugunSaat)), N'Çıkış sonrası temizlik'),
(283, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -84, @BugunSaat)), N'Çıkış sonrası temizlik'),
(284, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -89, @BugunSaat)), N'Çıkış sonrası temizlik'),
(285, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -88, @BugunSaat)), N'Çıkış sonrası temizlik'),
(286, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -87, @BugunSaat)), N'Çıkış sonrası temizlik'),
(287, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -87, @BugunSaat)), N'Çıkış sonrası temizlik'),
(288, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -85, @BugunSaat)), N'Çıkış sonrası temizlik'),
(289, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -86, @BugunSaat)), N'Çıkış sonrası temizlik'),
(290, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -86, @BugunSaat)), N'Çıkış sonrası temizlik'),
(291, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -85, @BugunSaat)), N'Çıkış sonrası temizlik'),
(292, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -84, @BugunSaat)), N'Çıkış sonrası temizlik'),
(293, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -86, @BugunSaat)), N'Çıkış sonrası temizlik'),
(294, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -82, @BugunSaat)), N'Çıkış sonrası temizlik'),
(295, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -85, @BugunSaat)), N'Çıkış sonrası temizlik'),
(296, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -82, @BugunSaat)), N'Çıkış sonrası temizlik'),
(297, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -79, @BugunSaat)), N'Çıkış sonrası temizlik'),
(298, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -80, @BugunSaat)), N'Çıkış sonrası temizlik'),
(299, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -82, @BugunSaat)), N'Çıkış sonrası temizlik'),
(300, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -81, @BugunSaat)), N'Çıkış sonrası temizlik'),
(301, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -77, @BugunSaat)), N'Çıkış sonrası temizlik'),
(302, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -83, @BugunSaat)), N'Çıkış sonrası temizlik'),
(303, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -82, @BugunSaat)), N'Çıkış sonrası temizlik'),
(304, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -82, @BugunSaat)), N'Çıkış sonrası temizlik'),
(305, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -75, @BugunSaat)), N'Çıkış sonrası temizlik'),
(306, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -80, @BugunSaat)), N'Çıkış sonrası temizlik'),
(307, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -79, @BugunSaat)), N'Çıkış sonrası temizlik'),
(308, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -78, @BugunSaat)), N'Çıkış sonrası temizlik'),
(309, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -77, @BugunSaat)), N'Çıkış sonrası temizlik'),
(310, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -78, @BugunSaat)), N'Çıkış sonrası temizlik'),
(311, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -76, @BugunSaat)), N'Çıkış sonrası temizlik'),
(312, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -77, @BugunSaat)), N'Çıkış sonrası temizlik'),
(313, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -78, @BugunSaat)), N'Çıkış sonrası temizlik'),
(314, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -78, @BugunSaat)), N'Çıkış sonrası temizlik'),
(315, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -76, @BugunSaat)), N'Çıkış sonrası temizlik'),
(316, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -74, @BugunSaat)), N'Çıkış sonrası temizlik'),
(317, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -73, @BugunSaat)), N'Çıkış sonrası temizlik'),
(318, 8, 4, DATEADD(HOUR, 13, DATEADD(DAY, -74, @BugunSaat)), N'Çıkış sonrası temizlik'),
(319, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -77, @BugunSaat)), N'Çıkış sonrası temizlik'),
(320, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -74, @BugunSaat)), N'Çıkış sonrası temizlik'),
(321, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -75, @BugunSaat)), N'Çıkış sonrası temizlik'),
(322, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -72, @BugunSaat)), N'Çıkış sonrası temizlik'),
(323, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -75, @BugunSaat)), N'Çıkış sonrası temizlik'),
(324, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -74, @BugunSaat)), N'Çıkış sonrası temizlik'),
(325, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -73, @BugunSaat)), N'Çıkış sonrası temizlik'),
(326, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -70, @BugunSaat)), N'Çıkış sonrası temizlik'),
(327, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -72, @BugunSaat)), N'Çıkış sonrası temizlik'),
(328, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -70, @BugunSaat)), N'Çıkış sonrası temizlik'),
(329, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -72, @BugunSaat)), N'Çıkış sonrası temizlik'),
(330, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -71, @BugunSaat)), N'Çıkış sonrası temizlik'),
(331, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -71, @BugunSaat)), N'Çıkış sonrası temizlik'),
(332, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -67, @BugunSaat)), N'Çıkış sonrası temizlik'),
(333, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -69, @BugunSaat)), N'Çıkış sonrası temizlik'),
(334, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -72, @BugunSaat)), N'Çıkış sonrası temizlik'),
(335, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -68, @BugunSaat)), N'Çıkış sonrası temizlik'),
(336, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -69, @BugunSaat)), N'Çıkış sonrası temizlik'),
(337, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -67, @BugunSaat)), N'Çıkış sonrası temizlik'),
(338, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -68, @BugunSaat)), N'Çıkış sonrası temizlik'),
(339, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -69, @BugunSaat)), N'Çıkış sonrası temizlik'),
(340, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(341, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -67, @BugunSaat)), N'Çıkış sonrası temizlik'),
(342, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -68, @BugunSaat)), N'Çıkış sonrası temizlik'),
(343, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -68, @BugunSaat)), N'Çıkış sonrası temizlik'),
(344, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -67, @BugunSaat)), N'Çıkış sonrası temizlik'),
(345, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -66, @BugunSaat)), N'Çıkış sonrası temizlik'),
(346, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(347, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -65, @BugunSaat)), N'Çıkış sonrası temizlik'),
(348, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -65, @BugunSaat)), N'Çıkış sonrası temizlik'),
(349, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(350, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(351, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(352, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(353, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -61, @BugunSaat)), N'Çıkış sonrası temizlik'),
(354, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -61, @BugunSaat)), N'Çıkış sonrası temizlik'),
(355, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -59, @BugunSaat)), N'Çıkış sonrası temizlik'),
(356, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -65, @BugunSaat)), N'Çıkış sonrası temizlik'),
(357, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -64, @BugunSaat)), N'Çıkış sonrası temizlik'),
(358, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -63, @BugunSaat)), N'Çıkış sonrası temizlik'),
(359, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -62, @BugunSaat)), N'Çıkış sonrası temizlik'),
(360, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -62, @BugunSaat)), N'Çıkış sonrası temizlik'),
(361, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -59, @BugunSaat)), N'Çıkış sonrası temizlik'),
(362, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -56, @BugunSaat)), N'Çıkış sonrası temizlik'),
(363, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -60, @BugunSaat)), N'Çıkış sonrası temizlik'),
(364, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -60, @BugunSaat)), N'Çıkış sonrası temizlik'),
(365, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -59, @BugunSaat)), N'Çıkış sonrası temizlik'),
(366, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -60, @BugunSaat)), N'Çıkış sonrası temizlik'),
(367, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -58, @BugunSaat)), N'Çıkış sonrası temizlik'),
(368, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -54, @BugunSaat)), N'Çıkış sonrası temizlik'),
(369, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -58, @BugunSaat)), N'Çıkış sonrası temizlik'),
(370, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -57, @BugunSaat)), N'Çıkış sonrası temizlik'),
(371, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -58, @BugunSaat)), N'Çıkış sonrası temizlik'),
(372, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -59, @BugunSaat)), N'Çıkış sonrası temizlik'),
(373, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(374, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -57, @BugunSaat)), N'Çıkış sonrası temizlik'),
(375, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -55, @BugunSaat)), N'Çıkış sonrası temizlik'),
(376, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -56, @BugunSaat)), N'Çıkış sonrası temizlik'),
(377, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -53, @BugunSaat)), N'Çıkış sonrası temizlik'),
(378, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -54, @BugunSaat)), N'Çıkış sonrası temizlik'),
(379, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -55, @BugunSaat)), N'Çıkış sonrası temizlik'),
(380, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -54, @BugunSaat)), N'Çıkış sonrası temizlik'),
(381, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -54, @BugunSaat)), N'Çıkış sonrası temizlik'),
(382, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(383, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(384, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -49, @BugunSaat)), N'Çıkış sonrası temizlik'),
(385, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -54, @BugunSaat)), N'Çıkış sonrası temizlik'),
(386, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -55, @BugunSaat)), N'Çıkış sonrası temizlik'),
(387, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(388, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -51, @BugunSaat)), N'Çıkış sonrası temizlik'),
(389, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -53, @BugunSaat)), N'Çıkış sonrası temizlik'),
(390, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(391, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -49, @BugunSaat)), N'Çıkış sonrası temizlik'),
(392, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(393, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -49, @BugunSaat)), N'Çıkış sonrası temizlik'),
(394, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -52, @BugunSaat)), N'Çıkış sonrası temizlik'),
(395, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -50, @BugunSaat)), N'Çıkış sonrası temizlik'),
(396, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -51, @BugunSaat)), N'Çıkış sonrası temizlik'),
(397, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -49, @BugunSaat)), N'Çıkış sonrası temizlik'),
(398, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -47, @BugunSaat)), N'Çıkış sonrası temizlik'),
(399, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -48, @BugunSaat)), N'Çıkış sonrası temizlik'),
(400, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -49, @BugunSaat)), N'Çıkış sonrası temizlik'),
(401, 8, 4, DATEADD(HOUR, 13, DATEADD(DAY, -50, @BugunSaat)), N'Çıkış sonrası temizlik'),
(402, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -49, @BugunSaat)), N'Çıkış sonrası temizlik'),
(403, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -50, @BugunSaat)), N'Çıkış sonrası temizlik'),
(404, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -46, @BugunSaat)), N'Çıkış sonrası temizlik'),
(405, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -47, @BugunSaat)), N'Çıkış sonrası temizlik'),
(406, 14, 4, DATEADD(HOUR, 13, DATEADD(DAY, -43, @BugunSaat)), N'Çıkış sonrası temizlik'),
(407, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -46, @BugunSaat)), N'Çıkış sonrası temizlik'),
(408, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -46, @BugunSaat)), N'Çıkış sonrası temizlik'),
(409, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -47, @BugunSaat)), N'Çıkış sonrası temizlik'),
(410, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -41, @BugunSaat)), N'Çıkış sonrası temizlik'),
(411, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -43, @BugunSaat)), N'Çıkış sonrası temizlik'),
(412, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -46, @BugunSaat)), N'Çıkış sonrası temizlik'),
(413, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -45, @BugunSaat)), N'Çıkış sonrası temizlik'),
(414, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -45, @BugunSaat)), N'Çıkış sonrası temizlik'),
(415, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -43, @BugunSaat)), N'Çıkış sonrası temizlik'),
(416, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -45, @BugunSaat)), N'Çıkış sonrası temizlik'),
(417, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -43, @BugunSaat)), N'Çıkış sonrası temizlik'),
(418, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -42, @BugunSaat)), N'Çıkış sonrası temizlik'),
(419, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -42, @BugunSaat)), N'Çıkış sonrası temizlik'),
(420, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -42, @BugunSaat)), N'Çıkış sonrası temizlik'),
(421, 9, 5, DATEADD(HOUR, 13, DATEADD(DAY, -42, @BugunSaat)), N'Çıkış sonrası temizlik'),
(422, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -41, @BugunSaat)), N'Çıkış sonrası temizlik'),
(423, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -42, @BugunSaat)), N'Çıkış sonrası temizlik'),
(424, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -40, @BugunSaat)), N'Çıkış sonrası temizlik'),
(425, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -38, @BugunSaat)), N'Çıkış sonrası temizlik'),
(426, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -40, @BugunSaat)), N'Çıkış sonrası temizlik'),
(427, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -38, @BugunSaat)), N'Çıkış sonrası temizlik'),
(428, 1, 4, DATEADD(HOUR, 13, DATEADD(DAY, -38, @BugunSaat)), N'Çıkış sonrası temizlik'),
(429, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -34, @BugunSaat)), N'Çıkış sonrası temizlik'),
(430, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -33, @BugunSaat)), N'Çıkış sonrası temizlik'),
(431, 6, 4, DATEADD(HOUR, 13, DATEADD(DAY, -32, @BugunSaat)), N'Çıkış sonrası temizlik'),
(432, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -38, @BugunSaat)), N'Çıkış sonrası temizlik'),
(433, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -35, @BugunSaat)), N'Çıkış sonrası temizlik'),
(434, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -35, @BugunSaat)), N'Çıkış sonrası temizlik'),
(435, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -31, @BugunSaat)), N'Çıkış sonrası temizlik'),
(436, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -35, @BugunSaat)), N'Çıkış sonrası temizlik'),
(437, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -34, @BugunSaat)), N'Çıkış sonrası temizlik'),
(438, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -35, @BugunSaat)), N'Çıkış sonrası temizlik'),
(439, 5, 5, DATEADD(HOUR, 13, DATEADD(DAY, -33, @BugunSaat)), N'Çıkış sonrası temizlik'),
(440, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -34, @BugunSaat)), N'Çıkış sonrası temizlik'),
(441, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -29, @BugunSaat)), N'Çıkış sonrası temizlik'),
(442, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -31, @BugunSaat)), N'Çıkış sonrası temizlik'),
(443, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -34, @BugunSaat)), N'Çıkış sonrası temizlik'),
(444, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -34, @BugunSaat)), N'Çıkış sonrası temizlik'),
(445, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -33, @BugunSaat)), N'Çıkış sonrası temizlik'),
(446, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -29, @BugunSaat)), N'Çıkış sonrası temizlik'),
(447, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -31, @BugunSaat)), N'Çıkış sonrası temizlik'),
(448, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -34, @BugunSaat)), N'Çıkış sonrası temizlik'),
(449, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -33, @BugunSaat)), N'Çıkış sonrası temizlik'),
(450, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -30, @BugunSaat)), N'Çıkış sonrası temizlik'),
(451, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -31, @BugunSaat)), N'Çıkış sonrası temizlik'),
(452, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -31, @BugunSaat)), N'Çıkış sonrası temizlik'),
(453, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -29, @BugunSaat)), N'Çıkış sonrası temizlik'),
(454, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -29, @BugunSaat)), N'Çıkış sonrası temizlik'),
(455, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -26, @BugunSaat)), N'Çıkış sonrası temizlik'),
(456, 7, 4, DATEADD(HOUR, 13, DATEADD(DAY, -28, @BugunSaat)), N'Çıkış sonrası temizlik'),
(457, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -26, @BugunSaat)), N'Çıkış sonrası temizlik'),
(458, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -29, @BugunSaat)), N'Çıkış sonrası temizlik'),
(459, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -28, @BugunSaat)), N'Çıkış sonrası temizlik'),
(460, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -27, @BugunSaat)), N'Çıkış sonrası temizlik'),
(461, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -27, @BugunSaat)), N'Çıkış sonrası temizlik'),
(462, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -27, @BugunSaat)), N'Çıkış sonrası temizlik'),
(463, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -22, @BugunSaat)), N'Çıkış sonrası temizlik'),
(464, 18, 5, DATEADD(HOUR, 13, DATEADD(DAY, -28, @BugunSaat)), N'Çıkış sonrası temizlik'),
(465, 3, 5, DATEADD(HOUR, 13, DATEADD(DAY, -25, @BugunSaat)), N'Çıkış sonrası temizlik'),
(466, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -25, @BugunSaat)), N'Çıkış sonrası temizlik'),
(467, 12, 5, DATEADD(HOUR, 13, DATEADD(DAY, -24, @BugunSaat)), N'Çıkış sonrası temizlik'),
(468, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -23, @BugunSaat)), N'Çıkış sonrası temizlik'),
(469, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -20, @BugunSaat)), N'Çıkış sonrası temizlik'),
(470, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -23, @BugunSaat)), N'Çıkış sonrası temizlik'),
(471, 16, 5, DATEADD(HOUR, 13, DATEADD(DAY, -24, @BugunSaat)), N'Çıkış sonrası temizlik'),
(472, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -24, @BugunSaat)), N'Çıkış sonrası temizlik'),
(473, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -23, @BugunSaat)), N'Çıkış sonrası temizlik'),
(474, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -19, @BugunSaat)), N'Çıkış sonrası temizlik'),
(475, 24, 5, DATEADD(HOUR, 13, DATEADD(DAY, -24, @BugunSaat)), N'Çıkış sonrası temizlik'),
(476, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -22, @BugunSaat)), N'Çıkış sonrası temizlik'),
(477, 13, 4, DATEADD(HOUR, 13, DATEADD(DAY, -23, @BugunSaat)), N'Çıkış sonrası temizlik'),
(478, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -20, @BugunSaat)), N'Çıkış sonrası temizlik'),
(479, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -22, @BugunSaat)), N'Çıkış sonrası temizlik'),
(480, 2, 4, DATEADD(HOUR, 13, DATEADD(DAY, -16, @BugunSaat)), N'Çıkış sonrası temizlik'),
(481, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -16, @BugunSaat)), N'Çıkış sonrası temizlik'),
(482, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -20, @BugunSaat)), N'Çıkış sonrası temizlik'),
(483, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -20, @BugunSaat)), N'Çıkış sonrası temizlik'),
(484, 8, 4, DATEADD(HOUR, 13, DATEADD(DAY, -18, @BugunSaat)), N'Çıkış sonrası temizlik'),
(485, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -20, @BugunSaat)), N'Çıkış sonrası temizlik'),
(486, 10, 4, DATEADD(HOUR, 13, DATEADD(DAY, -20, @BugunSaat)), N'Çıkış sonrası temizlik'),
(487, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -17, @BugunSaat)), N'Çıkış sonrası temizlik'),
(488, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -17, @BugunSaat)), N'Çıkış sonrası temizlik'),
(489, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -15, @BugunSaat)), N'Çıkış sonrası temizlik'),
(490, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -18, @BugunSaat)), N'Çıkış sonrası temizlik'),
(491, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -18, @BugunSaat)), N'Çıkış sonrası temizlik'),
(492, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -15, @BugunSaat)), N'Çıkış sonrası temizlik'),
(493, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -12, @BugunSaat)), N'Çıkış sonrası temizlik'),
(494, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -14, @BugunSaat)), N'Çıkış sonrası temizlik'),
(495, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -16, @BugunSaat)), N'Çıkış sonrası temizlik'),
(496, 15, 5, DATEADD(HOUR, 13, DATEADD(DAY, -13, @BugunSaat)), N'Çıkış sonrası temizlik'),
(497, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -16, @BugunSaat)), N'Çıkış sonrası temizlik'),
(498, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -15, @BugunSaat)), N'Çıkış sonrası temizlik'),
(499, 21, 4, DATEADD(HOUR, 13, DATEADD(DAY, -14, @BugunSaat)), N'Çıkış sonrası temizlik'),
(500, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -14, @BugunSaat)), N'Çıkış sonrası temizlik'),
(501, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -15, @BugunSaat)), N'Çıkış sonrası temizlik'),
(502, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -12, @BugunSaat)), N'Çıkış sonrası temizlik'),
(503, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -14, @BugunSaat)), N'Çıkış sonrası temizlik'),
(504, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -12, @BugunSaat)), N'Çıkış sonrası temizlik'),
(505, 17, 4, DATEADD(HOUR, 13, DATEADD(DAY, -12, @BugunSaat)), N'Çıkış sonrası temizlik'),
(506, 22, 4, DATEADD(HOUR, 13, DATEADD(DAY, -13, @BugunSaat)), N'Çıkış sonrası temizlik'),
(507, 20, 4, DATEADD(HOUR, 13, DATEADD(DAY, -12, @BugunSaat)), N'Çıkış sonrası temizlik'),
(508, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -11, @BugunSaat)), N'Çıkış sonrası temizlik'),
(509, 19, 4, DATEADD(HOUR, 13, DATEADD(DAY, -10, @BugunSaat)), N'Çıkış sonrası temizlik'),
(510, 23, 4, DATEADD(HOUR, 13, DATEADD(DAY, -10, @BugunSaat)), N'Çıkış sonrası temizlik'),
(511, 4, 5, DATEADD(HOUR, 13, DATEADD(DAY, -11, @BugunSaat)), N'Çıkış sonrası temizlik'),
(512, 7, 5, DATEADD(HOUR, 13, DATEADD(DAY, -9, @BugunSaat)), N'Çıkış sonrası temizlik'),
(513, 11, 4, DATEADD(HOUR, 13, DATEADD(DAY, -9, @BugunSaat)), N'Çıkış sonrası temizlik'),
(514, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -7, @BugunSaat)), N'Çıkış sonrası temizlik'),
(515, 13, 5, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik'),
(516, 19, 5, DATEADD(HOUR, 13, DATEADD(DAY, -5, @BugunSaat)), N'Çıkış sonrası temizlik'),
(517, 24, 4, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik'),
(518, 3, 4, DATEADD(HOUR, 13, DATEADD(DAY, -5, @BugunSaat)), N'Çıkış sonrası temizlik'),
(519, 8, 5, DATEADD(HOUR, 13, DATEADD(DAY, -6, @BugunSaat)), N'Çıkış sonrası temizlik'),
(520, 9, 4, DATEADD(HOUR, 13, DATEADD(DAY, -6, @BugunSaat)), N'Çıkış sonrası temizlik'),
(521, 11, 5, DATEADD(HOUR, 13, DATEADD(DAY, -6, @BugunSaat)), N'Çıkış sonrası temizlik'),
(522, 12, 4, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(523, 5, 4, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(524, 14, 5, DATEADD(HOUR, 13, DATEADD(DAY, -6, @BugunSaat)), N'Çıkış sonrası temizlik'),
(525, 18, 4, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(526, 21, 5, DATEADD(HOUR, 13, DATEADD(DAY, -5, @BugunSaat)), N'Çıkış sonrası temizlik'),
(527, 2, 5, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik'),
(528, 6, 5, DATEADD(HOUR, 13, DATEADD(DAY, -5, @BugunSaat)), N'Çıkış sonrası temizlik'),
(529, 10, 5, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(530, 15, 4, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(531, 16, 4, DATEADD(HOUR, 13, DATEADD(DAY, -2, @BugunSaat)), N'Çıkış sonrası temizlik'),
(532, 17, 5, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik'),
(533, 20, 5, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(534, 1, 5, DATEADD(HOUR, 13, DATEADD(DAY, -4, @BugunSaat)), N'Çıkış sonrası temizlik'),
(535, 22, 5, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik'),
(536, 4, 4, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik'),
(537, 23, 5, DATEADD(HOUR, 13, DATEADD(DAY, -3, @BugunSaat)), N'Çıkış sonrası temizlik');
SET IDENTITY_INSERT dbo.TemizlikKaydi OFF;

UPDATE dbo.Oda SET Durum = N'Temizlikte' WHERE OdaId IN (4, 10);
UPDATE dbo.Oda SET Durum = N'Bakimda' WHERE OdaId = 24;

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
SELECT (SELECT COUNT(*) FROM dbo.Oda) AS Oda,
       (SELECT COUNT(*) FROM dbo.Misafir) AS Misafir,
       (SELECT COUNT(*) FROM dbo.Rezervasyon) AS Rezervasyon,
       (SELECT COUNT(*) FROM dbo.Odeme) AS Odeme,
       (SELECT COUNT(*) FROM sys.triggers WHERE parent_class = 1) AS TriggerSayisi;
GO
SET NOEXEC OFF;
GO
