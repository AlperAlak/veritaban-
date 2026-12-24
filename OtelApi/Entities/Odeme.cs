namespace OtelApi.Entities;

public class Odeme
{
    public int OdemeId { get; set; }
    public int KonaklamaId { get; set; }
    public decimal Tutar { get; set; }
    public string OdemeYontemi { get; set; } = string.Empty;
    public DateTime OdemeTarihi { get; set; }
}