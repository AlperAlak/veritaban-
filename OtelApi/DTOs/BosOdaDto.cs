namespace OtelApi.Dtos;

public class BosOdaDto
{
    public int OdaId { get; set; }
    public string OdaNo { get; set; } = string.Empty;
    public int Kat { get; set; }
    public int OdaTipiId { get; set; }
    public string TipAdi { get; set; } = string.Empty;
    public int Kapasite { get; set; }
    public int GeceSayisi { get; set; }
    public decimal? ToplamFiyat { get; set; }
}