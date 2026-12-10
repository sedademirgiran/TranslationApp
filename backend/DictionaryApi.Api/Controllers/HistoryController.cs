using DictionaryApi.Api.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Application.Services;
using Microsoft.AspNetCore.Mvc;

namespace DictionaryApi.Api.Controllers;

/// <summary>Defterim → Geçmiş: bakılan kelimeler.</summary>
[ApiController]
[Route("api/history")]
[Produces("application/json")]
public class HistoryController(IHistoryService history) : ControllerBase
{
    /// <summary>Geçmiş: her kelime bir kez, en son bakılma tarihiyle, en yeni üstte (en çok 100).</summary>
    [HttpGet]
    public Task<List<HistoryItemDto>> GetAll(CancellationToken ct) => history.GetAllAsync(ct);

    /// <summary>Bir kelimeyi geçmişten siler (tüm bakılma kayıtlarıyla).</summary>
    /// <param name="word">Silinecek kelime.</param>
    /// <param name="from">Kelimenin dili: en veya tr.</param>
    [HttpDelete("{word}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(string word, [FromQuery] string from = "en", CancellationToken ct = default)
    {
        var result = await history.DeleteWordAsync(word, from, ct);
        return result.IsSuccess ? NoContent() : this.ToProblem(result);
    }

    /// <summary>Tüm geçmişi temizler.</summary>
    [HttpDelete]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Clear(CancellationToken ct)
    {
        await history.ClearAsync(ct);
        return NoContent();
    }
}
