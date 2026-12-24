namespace OtelApi.Entities;

public class TemizlikKaydi
{
    public int TemizlikKaydiId { get; set; }
    public int OdaId { get; set; }
    public int PersonelId { get; set; }
    public DateTime TemizlikTarihi { get; set; }
    public string? Aciklama { get; set; }
}