namespace OtelApi.Dtos;

public record HizmetIstek(int EkHizmetId, int Adet);
public record OdemeIstek(decimal Tutar, string OdemeYontemi);
public record CheckOutIstek(string OdemeYontemi);

public class AktifKonaklamaDto
{
    public int KonaklamaId { get; set; }
    public string OdaNo { get; set; } = string.Empty;
    public string MisafirAdSoyad { get; set; } = string.Empty;
    public DateTime CheckInZamani { get; set; }
    public DateTime CikisTarihi { get; set; }
}

public class HesapDto
{
    public int KonaklamaId { get; set; }
    public int GeceSayisi { get; set; }
    public decimal OdaTutari { get; set; }
    public decimal EkHizmetTutari { get; set; }
    public decimal ToplamTutar { get; set; }
    public decimal OdenenTutar { get; set; }
    public decimal KalanBorc { get; set; }
}

public class HizmetDto
{
    public int EkHizmetId { get; set; }
    public string HizmetAdi { get; set; } = string.Empty;
    public decimal BirimFiyat { get; set; }
}