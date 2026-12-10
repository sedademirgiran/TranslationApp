using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Domain;
using DictionaryApi.Domain.Entities;

namespace DictionaryApi.Application.Services;

public interface INotebookService
{
    Task<List<NotebookEntryDto>> GetAllAsync(CancellationToken ct = default);
    Task<ServiceResult<NotebookEntryDto>> AddAsync(SaveNotebookRequest request, CancellationToken ct = default);
    Task<ServiceResult> DeleteAsync(int id, CancellationToken ct = default);
}

/// <summary>Defterim → Kaydedilenler.</summary>
public sealed class NotebookService(INotebookRepository notebook, TimeProvider clock) : INotebookService
{
    private const int MaxTranslationLength = 200;

    public async Task<List<NotebookEntryDto>> GetAllAsync(CancellationToken ct = default) =>
        (await notebook.GetAllAsync(ct)).Select(ToDto).ToList();

    public async Task<ServiceResult<NotebookEntryDto>> AddAsync(SaveNotebookRequest request, CancellationToken ct = default)
    {
        var translation = string.IsNullOrWhiteSpace(request.Translation) ? null : request.Translation.Trim();
        if (!WordText.IsValid(request.Word) || !Languages.IsSupported(request.Language) ||
            translation?.Length > MaxTranslationLength)
            return ServiceResult<NotebookEntryDto>.Fail(ResultStatus.Invalid, "Geçersiz kayıt",
                $"Kelime en çok {WordText.MaxLength} karakter, dil en veya tr olmalıdır.");

        var word = WordText.Normalize(request.Word, request.Language);
        if (await notebook.FindIdAsync(word, request.Language, ct) is not null)
            return ServiceResult<NotebookEntryDto>.Fail(ResultStatus.Conflict, "Kelime zaten defterde");

        var entry = new NotebookEntry
        {
            Word = word,
            Language = request.Language,
            Translation = translation,
            CreatedAt = clock.GetUtcNow().UtcDateTime,
        };
        await notebook.AddAsync(entry, ct);
        return ServiceResult<NotebookEntryDto>.Success(ToDto(entry));
    }

    public async Task<ServiceResult> DeleteAsync(int id, CancellationToken ct = default) =>
        await notebook.DeleteAsync(id, ct)
            ? ServiceResult.Success()
            : ServiceResult.Fail(ResultStatus.NotFound, "Kayıt bulunamadı");

    private static NotebookEntryDto ToDto(NotebookEntry n) => new()
    {
        Id = n.Id, Word = n.Word, Language = n.Language, Translation = n.Translation, CreatedAt = n.CreatedAt,
    };
}
