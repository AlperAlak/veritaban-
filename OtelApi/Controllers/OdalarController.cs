using Microsoft.AspNetCore.Mvc;
using OtelApi.Services;

namespace OtelApi.Controllers;

[ApiController]
[Route("api/odalar")]
public class OdalarController(OdaService servis) : ControllerBase
{
    [HttpGet("bos")]
    public async Task<IActionResult> BosOdalar(DateTime giris, DateTime cikis, int? odaTipiId)
    {
        try
        {
            return Ok(await servis.BosOdalariGetir(giris, cikis, odaTipiId));
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
    }
}