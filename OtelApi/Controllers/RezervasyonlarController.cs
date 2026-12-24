using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using OtelApi.Dtos;
using OtelApi.Services;

namespace OtelApi.Controllers;

[ApiController]
[Route("api/rezervasyonlar")]
[Authorize(Roles = "Misafir")]
public class RezervasyonlarController(RezervasyonService servis) : ControllerBase
{
    // Kim olduğunu adresten değil token'dan öğreniyoruz
    private int KullaniciId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<IActionResult> Listele() => Ok(await servis.Listele(KullaniciId));

    [HttpPost]
    public async Task<IActionResult> Olustur(RezervasyonIstek istek)
    {
        try
        {
            var id = await servis.Olustur(KullaniciId, istek);
            return Ok(new { rezervasyonId = id, mesaj = $"Rezervasyon #{id} oluşturuldu." });
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
        catch (SqlException hata) when (hata.Errors.Cast<SqlError>().Any(e => e.Number == 50001))
        {
            // 50001: çakışma trigger'ının verdiği hata
            var mesaj = hata.Errors.Cast<SqlError>().First(e => e.Number == 50001).Message;
            return Conflict(new { mesaj });
        }
    }

    [HttpPut("{id:int}/iptal")]
    public async Task<IActionResult> IptalEt(int id)
    {
        try
        {
            await servis.IptalEt(KullaniciId, id);
            return Ok(new { mesaj = $"Rezervasyon #{id} iptal edildi." });
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
    }
}