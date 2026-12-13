USE [master]
GO
/****** Object:  Database [OtelSistemDB]    Script Date: 8.12.2026 20:50:15 ******/
CREATE DATABASE [OtelSistemDB]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'OtelSistemDB', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\OtelSistemDB.mdf' , SIZE = 8192KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'OtelSistemDB_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\OtelSistemDB_log.ldf' , SIZE = 8192KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
 WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF
GO
ALTER DATABASE [OtelSistemDB] SET COMPATIBILITY_LEVEL = 160
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [OtelSistemDB].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [OtelSistemDB] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [OtelSistemDB] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [OtelSistemDB] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [OtelSistemDB] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [OtelSistemDB] SET ARITHABORT OFF 
GO
ALTER DATABASE [OtelSistemDB] SET AUTO_CLOSE OFF 
GO
ALTER DATABASE [OtelSistemDB] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [OtelSistemDB] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [OtelSistemDB] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [OtelSistemDB] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [OtelSistemDB] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [OtelSistemDB] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [OtelSistemDB] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [OtelSistemDB] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [OtelSistemDB] SET  DISABLE_BROKER 
GO
ALTER DATABASE [OtelSistemDB] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [OtelSistemDB] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [OtelSistemDB] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [OtelSistemDB] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [OtelSistemDB] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [OtelSistemDB] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [OtelSistemDB] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [OtelSistemDB] SET RECOVERY SIMPLE 
GO
ALTER DATABASE [OtelSistemDB] SET  MULTI_USER 
GO
ALTER DATABASE [OtelSistemDB] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [OtelSistemDB] SET DB_CHAINING OFF 
GO
ALTER DATABASE [OtelSistemDB] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [OtelSistemDB] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [OtelSistemDB] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [OtelSistemDB] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
ALTER DATABASE [OtelSistemDB] SET QUERY_STORE = ON
GO
ALTER DATABASE [OtelSistemDB] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [OtelSistemDB]
GO
/****** Object:  Table [dbo].[SezonFiyati]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  UserDefinedFunction [dbo].[fn_GeceFiyatlari]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[EkHizmet]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[IslemLog]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[Konaklama]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[KonaklamaHizmeti]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[Kullanici]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[Misafir]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[Oda]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[OdaTipi]    Script Date: 8.12.2026 20:50:15 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OdaTipi](
	[OdaTipiId] [int] IDENTITY(1,1) NOT NULL,
	[TipAdi] [nvarchar](50) NOT NULL,
	[Kapasite] [int] NOT NULL,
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
/****** Object:  Table [dbo].[Odeme]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[Personel]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[Rezervasyon]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  Table [dbo].[TemizlikKaydi]    Script Date: 8.12.2026 20:50:15 ******/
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
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_IslemLog_Tablo_Kayit]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_IslemLog_Tablo_Kayit] ON [dbo].[IslemLog]
(
	[TabloAdi] ASC,
	[KayitId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_IslemLog_Tarih]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_IslemLog_Tarih] ON [dbo].[IslemLog]
(
	[Tarih] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_KonaklamaHizmeti_KonaklamaId]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_KonaklamaHizmeti_KonaklamaId] ON [dbo].[KonaklamaHizmeti]
(
	[KonaklamaId] ASC
)
INCLUDE([EkHizmetId],[Adet],[UygulananBirimFiyat]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_Misafir_KullaniciId]    Script Date: 8.12.2026 20:50:15 ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_Misafir_KullaniciId] ON [dbo].[Misafir]
(
	[KullaniciId] ASC
)
WHERE ([KullaniciId] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Oda_OdaTipiId]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_Oda_OdaTipiId] ON [dbo].[Oda]
(
	[OdaTipiId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Odeme_KonaklamaId]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_Odeme_KonaklamaId] ON [dbo].[Odeme]
(
	[KonaklamaId] ASC
)
INCLUDE([Tutar],[OdemeTarihi]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Rezervasyon_MisafirId]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_Rezervasyon_MisafirId] ON [dbo].[Rezervasyon]
(
	[MisafirId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Rezervasyon_Oda_Tarih]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_Rezervasyon_Oda_Tarih] ON [dbo].[Rezervasyon]
(
	[OdaId] ASC,
	[GirisTarihi] ASC,
	[CikisTarihi] ASC
)
INCLUDE([Durum]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Rezervasyon_Tarih]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_Rezervasyon_Tarih] ON [dbo].[Rezervasyon]
(
	[GirisTarihi] ASC,
	[CikisTarihi] ASC
)
INCLUDE([OdaId],[Durum]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_SezonFiyati_Tip_Baslangic]    Script Date: 8.12.2026 20:50:15 ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_SezonFiyati_Tip_Baslangic] ON [dbo].[SezonFiyati]
(
	[OdaTipiId] ASC,
	[BaslangicTarihi] ASC
)
INCLUDE([BitisTarihi],[GecelikFiyat]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TemizlikKaydi_Oda_Tarih]    Script Date: 8.12.2026 20:50:15 ******/
CREATE NONCLUSTERED INDEX [IX_TemizlikKaydi_Oda_Tarih] ON [dbo].[TemizlikKaydi]
(
	[OdaId] ASC,
	[TemizlikTarihi] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TemizlikKaydi_PersonelId]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  StoredProcedure [dbo].[usp_AylikDolulukGelirRaporu]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  StoredProcedure [dbo].[usp_BosOdalariGetir]    Script Date: 8.12.2026 20:50:15 ******/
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
/****** Object:  StoredProcedure [dbo].[usp_KonaklamaToplamTutar]    Script Date: 8.12.2026 20:50:15 ******/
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [dbo].[vw_BugunGirisCikis]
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER VIEW [dbo].[vw_OdaDurumVeTemizlik]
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
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE OR ALTER PROCEDURE [dbo].[usp_CheckOut]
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
USE [master]
GO
ALTER DATABASE [OtelSistemDB] SET  READ_WRITE 
GO