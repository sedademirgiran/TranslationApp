using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Domain.Entities;

namespace DictionaryApi.Tests.Application;

internal sealed class FixedClock(DateTime utcNow) : TimeProvider
{
    public override DateTimeOffset GetUtcNow() => new(utcNow, TimeSpan.Zero);
}

internal sealed class FakeCache : IWordCacheRepository
{
    public List<WordCacheEntry> Entries { get; } = [];

    public Task<WordCacheEntry?> FindAsync(string word, string from, string to, CancellationToken ct = default) =>
        Task.FromResult(Entries.SingleOrDefault(e => e.Word == word && e.FromLang == from && e.ToLang == to));

    public Task<List<WordCacheEntry>> FindManyAsync(IReadOnlyCollection<string> words, CancellationToken ct = default) =>
        Task.FromResult(Entries.Where(e => words.Contains(e.Word)).ToList());

    public Task UpsertAsync(string word, string from, string to, string json, DateTime cachedAt, CancellationToken ct = default)
    {
        Entries.RemoveAll(e => e.Word == word && e.FromLang == from && e.ToLang == to);
        Entries.Add(new WordCacheEntry { Word = word, FromLang = from, ToLang = to, ResponseJson = json, CachedAt = cachedAt });
        return Task.CompletedTask;
    }

    public Task ClearAsync(CancellationToken ct = default) { Entries.Clear(); return Task.CompletedTask; }
}

internal sealed class FakeNotebook : INotebookRepository
{
    public List<NotebookEntry> Entries { get; } = [];

    public Task<List<NotebookEntry>> GetAllAsync(CancellationToken ct = default) =>
        Task.FromResult(Entries.OrderByDescending(e => e.CreatedAt).ToList());

    public Task<int?> FindIdAsync(string word, string language, CancellationToken ct = default) =>
        Task.FromResult(Entries.FirstOrDefault(e => e.Word == word && e.Language == language)?.Id);

    public Task<List<NotebookEntry>> FindManyAsync(IReadOnlyCollection<string> words, CancellationToken ct = default) =>
        Task.FromResult(Entries.Where(e => words.Contains(e.Word)).ToList());

    public Task AddAsync(NotebookEntry entry, CancellationToken ct = default)
    {
        entry.Id = Entries.Count + 1;
        Entries.Add(entry);
        return Task.CompletedTask;
    }

    public Task<bool> DeleteAsync(int id, CancellationToken ct = default) => Task.FromResult(Entries.RemoveAll(e => e.Id == id) > 0);
}

internal sealed class FakeHistory : ISearchHistoryRepository
{
    public List<SearchHistoryEntry> Entries { get; } = [];

    public Task AddAsync(SearchHistoryEntry entry, CancellationToken ct = default) { Entries.Add(entry); return Task.CompletedTask; }

    public Task<List<HistorySummary>> GetRecentAsync(int max, CancellationToken ct = default) =>
        Task.FromResult(Entries
            .GroupBy(h => (h.Query, h.FromLang, h.ToLang))
            .Select(g => new HistorySummary(g.Key.Query, g.Key.FromLang, g.Key.ToLang, g.Max(h => h.SearchedAt),
                g.OrderByDescending(h => h.SearchedAt).First().Translation))
            .OrderByDescending(s => s.LastSearchedAt).Take(max).ToList());

    public Task<int> DeleteWordAsync(string word, string from, CancellationToken ct = default) =>
        Task.FromResult(Entries.RemoveAll(e => e.Query == word && e.FromLang == from));

    public Task ClearAsync(CancellationToken ct = default) { Entries.Clear(); return Task.CompletedTask; }
}

internal sealed class FakeDictionary : IDictionaryClient
{
    public DictionaryResult? Result { get; set; }
    public bool Fail { get; set; }
    public bool Busy { get; set; }
    public int Calls { get; private set; }

    public Task<DictionaryResult?> GetEntryAsync(string word, CancellationToken ct = default)
    {
        Calls++;
        if (Fail || Busy) throw new ExternalServiceException("Free Dictionary", "test", isBusy: Busy);
        return Task.FromResult(Result);
    }
}

internal sealed class FakeTranslator : ITranslationClient
{
    public List<string> Translations { get; set; } = [];
    public bool Fail { get; set; }
    public int Calls { get; private set; }

    /// <summary>Kelimeye özel karşılıklar; listede olmayan kelimeler için <see cref="Translations"/> döner.</summary>
    public Dictionary<string, List<string>> ByWord { get; } = [];

    public Task<IReadOnlyList<string>> TranslateAsync(string text, string from, string to, CancellationToken ct = default)
    {
        Calls++;
        if (Fail) throw new ExternalServiceException("MyMemory", "test");
        return Task.FromResult<IReadOnlyList<string>>(ByWord.TryGetValue(text, out var own) ? own : Translations);
    }
}

internal static class TestData
{
    public static DictionaryResult Bank() => new("bank", "/bæŋk/", "https://example.com/bank-us.mp3",
    [
        new MeaningDto { PartOfSpeech = "noun", Definitions = [new DefinitionDto { Definition = "A financial institution." }] },
    ]);
}

internal sealed class FakeAudio : IPronunciationAudioClient
{
    public string? Url { get; set; } = "https://upload.wikimedia.org/wikipedia/commons/transcoded/0/0a/En-us-bank.ogg/En-us-bank.ogg.mp3";
    public int Calls { get; private set; }

    public Task<string?> GetAudioUrlAsync(string word, CancellationToken ct = default)
    {
        Calls++;
        return Task.FromResult(Url);
    }
}
