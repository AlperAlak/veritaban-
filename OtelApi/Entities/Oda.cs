namespace OtelApi.Entities;

public class Oda
{
    public int OdaId { get; set; }
    public int OdaTipiId { get; set; }
    public string OdaNo { get; set; } = string.Empty;
    public int Kat { get; set; }
    public string Durum { get; set; } = "Bos";
}