using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using OtelApi.Entities;
using OtelApi.Services;

namespace OtelApi.Controllers;

[ApiController]
[Route("api/yonetim/[controller]")]
[Authorize(Roles = "Yonetici")]
public abstract class CrudController<T>(CrudService<T> servis) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Listele() => Ok(await servis.Listele());

    [HttpPost]
    public Task<IActionResult> Ekle(T kayit) => Dene(() => servis.Ekle(kayit), "Kayıt eklendi.");

    [HttpPut("{id:int}")]
    public Task<IActionResult> Guncelle(int id, T kayit) => Dene(() => servis.Guncelle(id, kayit), "Kayıt güncellendi.");

    [HttpDelete("{id:int}")]
    public Task<IActionResult> Sil(int id) => Dene(() => servis.Sil(id), "Kayıt silindi.");

    private async Task<IActionResult> Dene(Func<Task> islem, string basarili)
    {
        try
        {
            await islem();
            return Ok(new { mesaj = basarili });
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
        catch (SqlException hata) when (hata.Number is 547 or 2601 or 2627 or 2628)
        {
            var mesaj = hata.Number switch
            {
                547 => "Kayıt başka yerde kullanılıyor veya değer kurallara uymuyor.",
                2628 => "Yazılan metin çok uzun.",
                _ => "Aynı kayıt zaten var."
            };
            return Conflict(new { mesaj });
        }
    }
}

public class OdaTipleriController(CrudService<OdaTipi> servis) : CrudController<OdaTipi>(servis);
public class OdaKayitlariController(CrudService<Oda> servis) : CrudController<Oda>(servis);
public class SezonFiyatlariController(CrudService<SezonFiyati> servis) : CrudController<SezonFiyati>(servis);
public class EkHizmetlerController(CrudService<EkHizmet> servis) : CrudController<EkHizmet>(servis);