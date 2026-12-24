namespace OtelApi.Entities;

public class Rezervasyon
{
    public int RezervasyonId { get; set; }
    public int MisafirId { get; set; }
    public int OdaId { get; set; }
    public DateTime RezervasyonTarihi { get; set; }
    public DateTime GirisTarihi { get; set; }
    public DateTime CikisTarihi { get; set; }
    public string Durum { get; set; } = string.Empty;
}