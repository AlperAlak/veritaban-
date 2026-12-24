namespace OtelApi.Entities;

public class OdaTipi
{
    public int OdaTipiId { get; set; }
    public string TipAdi { get; set; } = string.Empty;
    public int Kapasite { get; set; }
    public string? Aciklama { get; set; }
}