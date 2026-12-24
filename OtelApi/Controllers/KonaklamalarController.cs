using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using OtelApi.Dtos;
using OtelApi.Services;

namespace OtelApi.Controllers;

[ApiController]
[Route("api/konaklamalar")]
[Authorize(Roles = "Resepsiyon,Yonetici")]
public class KonaklamalarController(KonaklamaService servis) : ControllerBase
{
    private int KullaniciId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<IActionResult> Aktifler() => Ok(await servis.Aktifler());

    [HttpGet("hizmetler")]
    public async Task<IActionResult> Hizmetler() => Ok(await servis.Hizmetler());

    [HttpGet("{id:int}/hesap")]
    public Task<IActionResult> Hesap(int id) => Dene(async () => await servis.Hesap(id));

    [HttpPost("{id:int}/hizmet")]
    public Task<IActionResult> HizmetEkle(int id, HizmetIstek istek) => Dene(async () =>
    {
        await servis.HizmetEkle(KullaniciId, id, istek);
        return new { mesaj = "Hizmet eklendi." };
    });

    [HttpPost("{id:int}/odeme")]
    public Task<IActionResult> OdemeAl(int id, OdemeIstek istek) => Dene(async () =>
    {
        await servis.OdemeAl(KullaniciId, id, istek);
        return new { mesaj = "Ödeme alındı." };
    });

    [HttpPost("{id:int}/checkout")]
    public Task<IActionResult> CheckOut(int id, CheckOutIstek istek) => Dene(async () =>
    {
        await servis.CheckOut(KullaniciId, id, istek.OdemeYontemi);
        return new { mesaj = "Check-out tamamlandı, oda temizliğe alındı." };
    });

    // Hataları tek yerde yakalayıp anlaşılır mesaja çevirir
    private async Task<IActionResult> Dene(Func<Task<object>> islem)
    {
        try
        {
            return Ok(await islem());
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
        catch (SqlException hata) when (hata.Number == 547)
        {
            // 547: veritabanındaki CHECK kuralına takıldı
            return BadRequest(new { mesaj = "Geçersiz bilgi, işlem geri alındı." });
        }
        catch (SqlException hata) when (hata.Number >= 50000)
        {
            // Prosedürlerin THROW ile verdiği kendi mesajlarımız
            return BadRequest(new { mesaj = hata.Message });
        }
    }
}