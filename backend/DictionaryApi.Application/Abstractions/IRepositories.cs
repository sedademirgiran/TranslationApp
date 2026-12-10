using DictionaryApi.Domain.Entities;

namespace DictionaryApi.Application.Abstractions;

public interface IWordCacheRepository
{
    Task<WordCacheEntry?> FindAsync(string word, string from, string to, CancellationToken ct = default);

    Task<List<WordCacheEntry>> FindManyAsync(IReadOnlyCollection<string> words, CancellationToken ct = default);

    /// <summary>Kaydı ekler ya da (kelime, dil yönü) zaten varsa günceller.</summary>
    Task UpsertAsync(string word, string from, string to, string responseJson, DateTime cachedAt, CancellationToken ct = default);

    Task ClearAsync(CancellationToken ct = default);
}

public interface INotebookRepository
{
    /// <summary>En yeni üstte.</summary>
    Task<List<NotebookEntry>> GetAllAsync(CancellationToken ct = default);

    Task<int?> FindIdAsync(string word, string language, CancellationToken ct = default);

    Task<List<NotebookEntry>> FindManyAsync(IReadOnlyCollection<string> words, CancellationToken ct = default);

    Task AddAsync(NotebookEntry entry, CancellationToken ct = default);

    /// <summary>Kayıt silindiyse true.</summary>
    Task<bool> DeleteAsync(int id, CancellationToken ct = default);
}

public interface ISearchHistoryRepository
{
    Task AddAsync(SearchHistoryEntry entry, CancellationToken ct = default);

    /// <summary>Her kelime bir kez, en son bakılma tarihine göre en yeni üstte.</summary>
    Task<List<HistorySummary>> GetRecentAsync(int max, CancellationToken ct = default);

    /// <summary>Kelimenin tüm bakılma kayıtlarını siler; silinen kayıt sayısını döndürür.</summary>
    Task<int> DeleteWordAsync(string word, string from, CancellationToken ct = default);

    Task ClearAsync(CancellationToken ct = default);
}

public record HistorySummary(string Word, string FromLang, string ToLang, DateTime LastSearchedAt, string? Translation = null);

public interface IDailyWordRepository
{
    Task<int> CountAsync(CancellationToken ct = default);

    Task<string?> GetWordAsync(int orderNo, CancellationToken ct = default);
}
