using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using OtelApi.Dtos;
using OtelApi.Repositories;

namespace OtelApi.Services;

public class AuthService(KullaniciRepository repo, IConfiguration ayarlar)
{    public async Task Kaydol(KayitIstek istek)
    {
        if (string.IsNullOrWhiteSpace(istek.Ad) || string.IsNullOrWhiteSpace(istek.Soyad))
            throw new ArgumentException("Ad ve soyad boş olamaz.");
        if (!System.Text.RegularExpressions.Regex.IsMatch(istek.TcNo, @"^[1-9][0-9]{10}\z"))
            throw new ArgumentException("TC No 11 haneli olmalı ve 0 ile başlamamalı.");
        if (!System.Text.RegularExpressions.Regex.IsMatch(istek.Email, @"^[^@\s]+@[^@\s]+\.[^@\s]+\z"))
            throw new ArgumentException("Geçerli bir e-posta yaz.");
        if (istek.Sifre.Length < 8)
            throw new ArgumentException("Şifre en az 8 karakter olmalı.");

        await repo.MisafirKaydet(istek, BCrypt.Net.BCrypt.HashPassword(istek.Sifre));
    }
    // Bilgiler doğruysa token, yanlışsa null döner
    public async Task<string?> GirisYap(GirisIstek istek)
    {
        var kullanici = await repo.EmailIleGetir(istek.Email);
        if (kullanici is null || !BCrypt.Net.BCrypt.Verify(istek.Sifre, kullanici.SifreHash))
            return null;

        // Token'ın içine yazılan bilgiler
        var bilgiler = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, kullanici.KullaniciId.ToString()),
            new Claim(ClaimTypes.Email, kullanici.Email),
            new Claim(ClaimTypes.Role, kullanici.Rol)
        };

        var anahtar = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(ayarlar["Jwt:Anahtar"]!));
        var token = new JwtSecurityToken(
            claims: bilgiler,
            expires: DateTime.UtcNow.AddHours(8),
            signingCredentials: new SigningCredentials(anahtar, SecurityAlgorithms.HmacSha256));

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}