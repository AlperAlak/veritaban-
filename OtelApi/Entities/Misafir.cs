namespace OtelApi.Entities;

public class Misafir
{
    public int MisafirId { get; set; }
    public int? KullaniciId { get; set; }
    public string Ad { get; set; } = string.Empty;
    public string Soyad { get; set; } = string.Empty;
    public string TcNo { get; set; } = string.Empty;
    public string? Telefon { get; set; }
}