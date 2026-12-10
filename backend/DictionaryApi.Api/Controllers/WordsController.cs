using DictionaryApi.Api.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Application.Services;
using Microsoft.AspNetCore.Mvc;

namespace DictionaryApi.Api.Controllers;

[ApiController]
[Route("api/words")]
[Produces("application/json")]
public class WordsController(IWordLookupService lookup, IDailyWordService daily) : ControllerBase
{
    /// <summary>Kelime detayı / çeviri. Arama geçmişe eklenir.</summary>
    /// <param name="text">Aranan kelime (en çok 50 karakter).</param>
    /// <param name="from">Kaynak dil: en veya tr.</param>
    /// <param name="to">Hedef dil: en veya tr.</param>
    [HttpGet("lookup")]
    [ProducesResponseType<WordDetailDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<WordDetailDto>> Lookup(
        [FromQuery] string? text, [FromQuery] string from = "en", [FromQuery] string to = "tr", CancellationToken ct = default)
    {
        var result = await lookup.LookupAsync(text, from, to, recordHistory: true, ct);
        return result.IsSuccess ? Ok(result.Value) : this.ToProblem(result);
    }

    /// <summary>Günün kelimesi. Geçmişe eklenmez.</summary>
    [HttpGet("daily")]
    [ProducesResponseType<WordDetailDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status503ServiceUnavailable)]
    public async Task<ActionResult<WordDetailDto>> Daily(CancellationToken ct)
    {
        var result = await daily.GetTodayAsync(ct);
        return result.IsSuccess ? Ok(result.Value) : this.ToProblem(result);
    }
}
