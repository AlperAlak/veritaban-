namespace OtelApi.Entities;

public class Personel
{
    public int PersonelId { get; set; }
    public int KullaniciId { get; set; }
    public string Ad { get; set; } = string.Empty;
    public string Soyad { get; set; } = string.Empty;
    public string Gorev { get; set; } = string.Empty;
    public string? Telefon { get; set; }
}