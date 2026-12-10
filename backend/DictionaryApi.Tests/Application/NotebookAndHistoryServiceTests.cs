using DictionaryApi.Application.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Application.Services;
using DictionaryApi.Domain.Entities;

namespace DictionaryApi.Tests.Application;

public class NotebookServiceTests
{
    private readonly FakeNotebook _notebook = new();
    private NotebookService CreateService() => new(_notebook, new FixedClock(new DateTime(2026, 6, 1, 0, 0, 0, DateTimeKind.Utc)));

    [Fact]
    public async Task Add_NormalizesWord()
    {
        var result = await CreateService().AddAsync(new SaveNotebookRequest { Word = " Bank ", Language = "en", Translation = "banka" });

        Assert.True(result.IsSuccess);
        Assert.Equal("bank", result.Value!.Word);
    }

    [Fact]
    public async Task Add_SameWordTwice_IsConflict()
    {
        var service = CreateService();
        await service.AddAsync(new SaveNotebookRequest { Word = "bank", Language = "en" });

        var second = await service.AddAsync(new SaveNotebookRequest { Word = "BANK", Language = "en" });

        Assert.Equal(ResultStatus.Conflict, second.Status);
    }

    [Fact]
    public async Task Add_UnsupportedLanguage_IsInvalid()
    {
        var result = await CreateService().AddAsync(new SaveNotebookRequest { Word = "Haus", Language = "de" });

        Assert.Equal(ResultStatus.Invalid, result.Status);
    }

    [Fact]
    public async Task Delete_MissingEntry_IsNotFound() =>
        Assert.Equal(ResultStatus.NotFound, (await CreateService().DeleteAsync(42)).Status);
}

public class HistoryServiceTests
{
    private readonly FakeHistory _history = new();
    private readonly FakeCache _cache = new();
    private readonly FakeNotebook _notebook = new();
    private HistoryService CreateService() => new(_history, _cache, _notebook);

    private void Search(string word, string from, string to, int day) => _history.Entries.Add(new SearchHistoryEntry
    {
        Query = word, FromLang = from, ToLang = to, SearchedAt = new DateTime(2026, 6, day, 0, 0, 0, DateTimeKind.Utc),
    });

    [Fact]
    public async Task GetAll_GroupsByWord_NewestFirst_WithTranslationAndSavedId()
    {
        Search("bank", "en", "tr", 1);
        Search("kitap", "tr", "en", 2);
        Search("bank", "en", "tr", 3);
        await _cache.UpsertAsync("bank", "en", "tr",
            WordDetailSerializer.Serialize(new WordDetailDto { Word = "bank", FromLang = "en", ToLang = "tr", Translations = ["banka"] }),
            DateTime.UtcNow);
        _notebook.Entries.Add(new NotebookEntry { Id = 5, Word = "bank", Language = "en" });

        var items = await CreateService().GetAllAsync();

        Assert.Equal(["bank", "kitap"], items.Select(i => i.Word));
        Assert.Equal("banka", items[0].Translation);
        Assert.Equal(5, items[0].SavedEntryId);
        Assert.Null(items[1].Translation);
    }

    [Fact]
    public async Task GetAll_TranslationStoredInHistory_SurvivesCacheClear()
    {
        _history.Entries.Add(new SearchHistoryEntry
        {
            Query = "flexible", FromLang = "en", ToLang = "tr", Translation = "esnek",
            SearchedAt = new DateTime(2026, 6, 1, 0, 0, 0, DateTimeKind.Utc),
        });
        await _cache.ClearAsync();

        var items = await CreateService().GetAllAsync();

        Assert.Equal("esnek", Assert.Single(items).Translation);
    }

    [Fact]
    public async Task DeleteWord_RemovesAllSearchesOfThatWord()
    {
        Search("bank", "en", "tr", 1);
        Search("bank", "en", "tr", 2);
        Search("kitap", "tr", "en", 2);

        var result = await CreateService().DeleteWordAsync("Bank", "en");

        Assert.True(result.IsSuccess);
        Assert.Single(_history.Entries);
    }

    [Fact]
    public async Task DeleteWord_NotInHistory_IsNotFound() =>
        Assert.Equal(ResultStatus.NotFound, (await CreateService().DeleteWordAsync("bank", "en")).Status);
}
