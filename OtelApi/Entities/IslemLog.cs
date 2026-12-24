namespace OtelApi.Entities;

public class IslemLog
{
    public long LogId { get; set; }
    public int? KullaniciId { get; set; }
    public string TabloAdi { get; set; } = string.Empty;
    public int KayitId { get; set; }
    public string IslemTipi { get; set; } = string.Empty;
    public string? EskiVeri { get; set; }
    public string? YeniVeri { get; set; }
    public DateTime Tarih { get; set; }
}