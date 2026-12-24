namespace OtelApi.Dtos;

public class GunlukIslemDto
{
    public string IslemTipi { get; set; } = string.Empty;
    public int RezervasyonId { get; set; }
    public int? KonaklamaId { get; set; }
    public string OdaNo { get; set; } = string.Empty;
    public string OdaTipi { get; set; } = string.Empty;
    public string MisafirAdSoyad { get; set; } = string.Empty;
    public string? Telefon { get; set; }
    public string Durum { get; set; } = string.Empty;
}

public class OdaDurumDto
{
    public int OdaId { get; set; }
    public string OdaNo { get; set; } = string.Empty;
    public string OdaTipi { get; set; } = string.Empty;
    public string GuncelDurum { get; set; } = string.Empty;
    public DateTime? SonTemizlikTarihi { get; set; }
    public string? TemizleyenPersonel { get; set; }
}