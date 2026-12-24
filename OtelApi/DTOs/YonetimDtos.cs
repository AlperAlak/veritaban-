using System.Text.Json.Serialization;

namespace OtelApi.Dtos;

public class PersonelDto
{
    public int PersonelId { get; set; }
    public string Ad { get; set; } = string.Empty;
    public string Soyad { get; set; } = string.Empty;
    public string Gorev { get; set; } = string.Empty;
    public string? Telefon { get; set; }
    public string Email { get; set; } = string.Empty;
    public string Rol { get; set; } = string.Empty;
    public string? Sifre { get; set; }

    [JsonIgnore] // Hash hiçbir zaman dışarı gönderilmez
    public string? SifreHash { get; set; }
}

public class RaporSatiriDto
{
    public string OdaTipi { get; set; } = string.Empty;
    public int OdaSayisi { get; set; }
    public int DoluOdaGece { get; set; }
    public int KullanilabilirOdaGece { get; set; }
    public decimal DolulukYuzde { get; set; }
    public decimal Gelir { get; set; }
}