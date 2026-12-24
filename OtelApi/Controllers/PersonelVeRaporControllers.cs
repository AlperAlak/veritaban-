using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OtelApi.Dtos;
using OtelApi.Services;

namespace OtelApi.Controllers;

public class PersonellerController(CrudService<PersonelDto> servis) : CrudController<PersonelDto>(servis);

[ApiController]
[Route("api/yonetim/rapor")]
[Authorize(Roles = "Yonetici")]
public class RaporController(RaporService servis) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Aylik(int yil, int ay)
    {
        try
        {
            return Ok(await servis.Aylik(yil, ay));
        }
        catch (ArgumentException hata)
        {
            return BadRequest(new { mesaj = hata.Message });
        }
    }
}