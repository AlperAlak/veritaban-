namespace OtelApi.Entities;

public class Konaklama
{
    public int KonaklamaId { get; set; }
    public int RezervasyonId { get; set; }
    public DateTime CheckInZamani { get; set; }
    public DateTime? CheckOutZamani { get; set; }
    public string Durum { get; set; } = string.Empty;
}