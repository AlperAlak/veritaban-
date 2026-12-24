namespace OtelApi.Dtos;

public record RezervasyonIstek(int OdaId, DateTime Giris, DateTime Cikis);

public class RezervasyonDto
{
    public int RezervasyonId { get; set; }
    public string OdaNo { get; set; } = string.Empty;
    public string TipAdi { get; set; } = string.Empty;
    public DateTime GirisTarihi { get; set; }
    public DateTime CikisTarihi { get; set; }
    public string Durum { get; set; } = string.Empty;
    public decimal? OdaTutari { get; set; }
    public bool IptalEdilebilir { get; set; }
}