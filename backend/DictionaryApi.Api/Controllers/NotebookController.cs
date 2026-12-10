using DictionaryApi.Api.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Application.Services;
using Microsoft.AspNetCore.Mvc;

namespace DictionaryApi.Api.Controllers;

/// <summary>Defterim → Kaydedilenler.</summary>
[ApiController]
[Route("api/notebook")]
[Produces("application/json")]
public class NotebookController(INotebookService notebook) : ControllerBase
{
    /// <summary>Deftere kaydedilen kelimeler, en yeni üstte.</summary>
    [HttpGet]
    public Task<List<NotebookEntryDto>> GetAll(CancellationToken ct) => notebook.GetAllAsync(ct);

    /// <summary>Kelimeyi deftere kaydeder.</summary>
    [HttpPost]
    [ProducesResponseType<NotebookEntryDto>(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<NotebookEntryDto>> Add(SaveNotebookRequest request, CancellationToken ct)
    {
        var result = await notebook.AddAsync(request, ct);
        return result.IsSuccess ? Created($"/api/notebook/{result.Value!.Id}", result.Value) : this.ToProblem(result);
    }

    /// <summary>Kelimeyi defterden çıkarır.</summary>
    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await notebook.DeleteAsync(id, ct);
        return result.IsSuccess ? NoContent() : this.ToProblem(result);
    }
}
