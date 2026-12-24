namespace OtelApi.Entities;

public class Kullanici
{
    public int KullaniciId { get; set; }
    public string Email { get; set; } = string.Empty;
    public string SifreHash { get; set; } = string.Empty;
    public string Rol { get; set; } = string.Empty;
    public DateTime OlusturmaTarihi { get; set; }
}