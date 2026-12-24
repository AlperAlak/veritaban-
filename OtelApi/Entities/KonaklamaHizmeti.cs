namespace OtelApi.Entities;

public class KonaklamaHizmeti
{
    public int KonaklamaHizmetiId { get; set; }
    public int KonaklamaId { get; set; }
    public int EkHizmetId { get; set; }
    public int Adet { get; set; }
    public decimal UygulananBirimFiyat { get; set; }
    public DateTime Tarih { get; set; }
}