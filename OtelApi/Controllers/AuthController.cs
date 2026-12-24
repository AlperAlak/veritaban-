using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OtelApi.Dtos;
using OtelApi.Services;

namespace OtelApi.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController(AuthService servis) : ControllerBase
{    [HttpPost("kayit")]
    public async Task<IActionResult> Kayit(KayitIstek istek)
    {
        try
        {
            await servis.Kaydol(istek);
            return Ok(new { mesaj = "Kayıt oluşturuldu." });
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
        catch (Microsoft.Data.SqlClient.SqlException hata) when (hata.Number is 2627 or 2601)
        {
            // Veritabanındaki UNIQUE kuralı: aynı e-posta veya TC ikinci kez yazılamaz
            return Conflict(new { mesaj = "Bu e-posta veya TC No zaten kayıtlı." });
        }
    }
    [HttpPost("giris")]
    public async Task<IActionResult> Giris(GirisIstek istek)
    {
        var token = await servis.GirisYap(istek);
        return token is null
            ? Unauthorized(new { mesaj = "E-posta veya şifre hatalı." })
            : Ok(new { token });
    }

    // Yalnızca geçerli token'ı olan görebilir
    [Authorize]
    [HttpGet("ben")]
    public IActionResult Ben() => Ok(new
    {
        email = User.FindFirstValue(ClaimTypes.Email),
        rol = User.FindFirstValue(ClaimTypes.Role)
    });
}