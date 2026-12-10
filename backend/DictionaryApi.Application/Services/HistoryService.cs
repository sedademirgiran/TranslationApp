using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Domain;

namespace DictionaryApi.Application.Services;

public interface IHistoryService
{
    Task<List<HistoryItemDto>> GetAllAsync(CancellationToken ct = default);
    Task<ServiceResult> DeleteWordAsync(string word, string from, CancellationToken ct = default);
    Task ClearAsync(CancellationToken ct = default);
}

/// <summary>Defterim → Geçmiş: bakılan kelimeler.</summary>
public sealed class HistoryService(
    ISearchHistoryRepository history,
    IWordCacheRepository cache,
    INotebookRepository notebook) : IHistoryService
{
    public const int MaxItems = 100;

    public async Task<List<HistoryItemDto>> GetAllAsync(CancellationToken ct = default)
    {
        var items = await history.GetRecentAsync(MaxItems, ct);
        if (items.Count == 0) return [];

        var words = items.Select(i => i.Word).Distinct().ToList();
        var cached = await cache.FindManyAsync(words, ct);
        var saved = await notebook.FindManyAsync(words, ct);

        return items.Select(i => new HistoryItemDto
        {
            Word = i.Word,
            FromLang = i.FromLang,
            ToLang = i.ToLang,
            LastSearchedAt = i.LastSearchedAt,
            // Geçmiş kaydındaki karşılık; eski kayıtlarda yoksa önbellekteki ilk çeviri.
            Translation = i.Translation ?? cached
                .Where(c => c.Word == i.Word && c.FromLang == i.FromLang && c.ToLang == i.ToLang)
                .Select(c => WordDetailSerializer.Deserialize(c.ResponseJson).Translations.FirstOrDefault())
                .FirstOrDefault(),
            SavedEntryId = saved.FirstOrDefault(s => s.Word == i.Word && s.Language == i.FromLang)?.Id,
        }).ToList();
    }

    public async Task<ServiceResult> DeleteWordAsync(string word, string from, CancellationToken ct = default)
    {
        if (!Languages.IsSupported(from) || !WordText.IsValid(word))
            return ServiceResult.Fail(ResultStatus.Invalid, "Geçersiz istek");

        var deleted = await history.DeleteWordAsync(WordText.Normalize(word, from), from, ct);
        return deleted > 0 ? ServiceResult.Success() : ServiceResult.Fail(ResultStatus.NotFound, "Kelime geçmişte yok");
    }

    public Task ClearAsync(CancellationToken ct = default) => history.ClearAsync(ct);
}
