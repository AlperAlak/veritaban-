using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OtelApi.Services;

namespace OtelApi.Controllers;

[ApiController]
[Route("api/resepsiyon")]
[Authorize(Roles = "Resepsiyon,Yonetici")]
public class ResepsiyonController(ResepsiyonService servis) : ControllerBase
{
    private int KullaniciId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet("bugun")]
    public async Task<IActionResult> Bugun() => Ok(await servis.GunlukListe());

    [HttpGet("odalar")]
    public async Task<IActionResult> Odalar() => Ok(await servis.OdaDurumlari());

    [HttpPost("checkin/{rezervasyonId:int}")]
    public async Task<IActionResult> CheckIn(int rezervasyonId)
    {
        try
        {
            var id = await servis.CheckIn(KullaniciId, rezervasyonId);
            return Ok(new { mesaj = $"Check-in yapıldı, konaklama #{id}." });
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
    }

    [HttpPost("odalar/{odaId:int}/temizlik")]
    public async Task<IActionResult> Temizlik(int odaId)
    {
        try
        {
            await servis.TemizlikKaydet(KullaniciId, odaId);
            return Ok(new { mesaj = "Temizlik kaydedildi, oda artık boş." });
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
    }
}