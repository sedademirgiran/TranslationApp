using DictionaryApi.Application.Services;
using Microsoft.AspNetCore.Mvc;

namespace DictionaryApi.Api.Controllers;

/// <summary>Bakım: kelime önbelleğini boşaltır (Swagger'dan çağrılır; uygulamada seçeneği yok). Defter ve geçmiş etkilenmez.</summary>
[ApiController]
[Route("api/cache")]
public class CacheController(ICacheService cache) : ControllerBase
{
    [HttpDelete]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Clear(CancellationToken ct)
    {
        await cache.ClearAsync(ct);
        return NoContent();
    }
}
