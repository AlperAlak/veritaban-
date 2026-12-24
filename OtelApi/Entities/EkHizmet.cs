namespace OtelApi.Entities;

public class EkHizmet
{
    public int EkHizmetId { get; set; }
    public string HizmetAdi { get; set; } = string.Empty;
    public decimal BirimFiyat { get; set; }
}