namespace OtelApi.Entities;

public class SezonFiyati
{
    public int SezonFiyatiId { get; set; }
    public int OdaTipiId { get; set; }
    public DateTime BaslangicTarihi { get; set; }
    public DateTime BitisTarihi { get; set; }
    public decimal GecelikFiyat { get; set; }
}