using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Application.Services;
using DictionaryApi.Domain.Entities;
using Microsoft.Extensions.Logging.Abstractions;

namespace DictionaryApi.Tests.Application;

public class WordLookupServiceTests
{
    private static readonly DateTime Now = new(2026, 6, 1, 12, 0, 0, DateTimeKind.Utc);

    private readonly FakeCache _cache = new();
    private readonly FakeNotebook _notebook = new();
    private readonly FakeHistory _history = new();
    private readonly FakeDictionary _dictionary = new() { Result = TestData.Bank() };
    private readonly FakeTranslator _translator = new() { Translations = ["banka", "sedde"] };
    private readonly FakeAudio _audio = new();

    private WordLookupService CreateService() => new(_cache, _notebook, _history, _dictionary, _translator, _audio,
        new FixedClock(Now), NullLogger<WordLookupService>.Instance);

    [Fact]
    public async Task Audio_ComesFromCommons_NotFromFreeDictionary()
    {
        var detail = (await CreateService().LookupAsync("bank", "en", "tr", recordHistory: false)).Value!;

        Assert.Equal(_audio.Url, detail.AudioUrl);
        Assert.Equal(1, _audio.Calls);
    }

    [Fact]
    public async Task Audio_NoRecording_NullSoAppUsesTextToSpeech()
    {
        _audio.Url = null;

        var detail = (await CreateService().LookupAsync("bank", "en", "tr", recordHistory: false)).Value!;

        Assert.Null(detail.AudioUrl);
    }

    [Fact]
    public async Task FreshCacheWithRetiredFreeDictionaryAudio_IsRefetched()
    {
        _cache.Entries.Add(new WordCacheEntry
        {
            Word = "bank", FromLang = "en", ToLang = "tr", CachedAt = Now.AddHours(-1),
            ResponseJson = WordDetailSerializer.Serialize(new WordDetailDto
            {
                Word = "bank", FromLang = "en", ToLang = "tr", Translations = ["banka"],
                AudioUrl = "https://api.dictionaryapi.dev/media/pronunciations/en/bank-us.mp3",
            }),
        });

        var detail = (await CreateService().LookupAsync("bank", "en", "tr", recordHistory: false)).Value!;

        Assert.False(detail.FromCache);
        Assert.Equal(_audio.Url, detail.AudioUrl);
    }

    [Fact]
    public async Task TurkishSearch_DoesNotLookUpAudio()
    {
        _translator.Translations = ["book"];

        await CreateService().LookupAsync("kitap", "tr", "en", recordHistory: false);

        Assert.Equal(0, _audio.Calls);
    }

    private void SeedCache(DateTime cachedAt, string translation = "eski") => _cache.Entries.Add(new WordCacheEntry
    {
        Word = "bank", FromLang = "en", ToLang = "tr", CachedAt = cachedAt,
        ResponseJson = WordDetailSerializer.Serialize(new WordDetailDto
        {
            Word = "bank", FromLang = "en", ToLang = "tr", Translations = [translation],
        }),
    });

    [Fact]
    public async Task NewWord_FetchesMergesAndCaches()
    {
        var result = await CreateService().LookupAsync("  Bank ", "en", "tr", recordHistory: true);

        Assert.True(result.IsSuccess);
        var detail = result.Value!;
        Assert.Equal("bank", detail.Word);
        Assert.Equal("/bæŋk/", detail.Phonetic);
        Assert.Equal(["banka", "sedde"], detail.Translations);
        Assert.Single(detail.Meanings);
        Assert.False(detail.FromCache);
        Assert.Single(_cache.Entries);
        Assert.Equal(Now, _cache.Entries[0].CachedAt);
        Assert.Equal("banka", Assert.Single(_history.Entries).Translation);
    }

    [Fact]
    public async Task FreshCache_DoesNotCallExternalServices()
    {
        SeedCache(Now.AddDays(-1), "banka");

        var result = await CreateService().LookupAsync("bank", "en", "tr", recordHistory: true);

        Assert.True(result.Value!.FromCache);
        Assert.Equal("banka", result.Value.Translations[0]);
        Assert.Equal(0, _dictionary.Calls);
        Assert.Equal(0, _translator.Calls);
    }

    [Fact]
    public async Task StaleCache_IsRefreshed()
    {
        SeedCache(Now.AddDays(-40));

        var result = await CreateService().LookupAsync("bank", "en", "tr", recordHistory: false);

        Assert.False(result.Value!.FromCache);
        Assert.Equal("banka", result.Value.Translations[0]);
        Assert.Equal(Now, _cache.Entries.Single().CachedAt);
    }

    [Fact]
    public async Task ServiceDown_WithStaleCache_ReturnsStaleData()
    {
        SeedCache(Now.AddDays(-40));
        _translator.Fail = true;

        var result = await CreateService().LookupAsync("bank", "en", "tr", recordHistory: false);

        Assert.True(result.IsSuccess);
        Assert.True(result.Value!.IsStale);
        Assert.Equal("eski", result.Value.Translations[0]);
    }

    [Fact]
    public async Task ServiceDown_WithoutCache_IsUnavailable()
    {
        _dictionary.Fail = true;

        var result = await CreateService().LookupAsync("bank", "en", "tr", recordHistory: true);

        Assert.Equal(ResultStatus.Unavailable, result.Status);
        Assert.Empty(_history.Entries);
    }

    [Fact]
    public async Task NoOwnTranslation_TranslatesSynonymFromShortDefinition()
    {
        _dictionary.Result = new DictionaryResult("glum", null, null,
        [
            new MeaningDto { PartOfSpeech = "adjective", Definitions = [new DefinitionDto { Definition = "Despondent; moody; sullen" }] },
        ]);
        _translator.Translations = [];
        _translator.ByWord["despondent"] = ["umutsuz", "karamsar", "bezgin", "mahzun"];

        var result = await CreateService().LookupAsync("glum", "en", "tr", recordHistory: false);

        Assert.Equal(["umutsuz", "karamsar", "bezgin"], result.Value!.Translations);
    }

    [Fact]
    public void SynonymCandidates_PreferListedSynonyms_SkipPhrases()
    {
        var meanings = new List<MeaningDto>
        {
            new()
            {
                PartOfSpeech = "adjective",
                Synonyms = ["gloomy", "down in the dumps"],
                Definitions = [new DefinitionDto { Definition = "Despondent; moody." }, new DefinitionDto { Definition = "Sad in a quiet way." }],
            },
        };

        Assert.Equal(["gloomy", "despondent", "moody"], WordLookupService.SynonymCandidates(meanings));
    }

    [Fact]
    public async Task ServiceBusy_WithoutCache_SaysBusy()
    {
        _dictionary.Busy = true;

        var result = await CreateService().LookupAsync("bank", "en", "tr", recordHistory: true);

        Assert.Equal(ResultStatus.Unavailable, result.Status);
        Assert.Equal("Servis şu an yoğun", result.Title);
    }

    [Fact]
    public async Task UnknownWord_IsNotFound()
    {
        _dictionary.Result = null;
        _translator.Translations = ["qwzx"];

        var result = await CreateService().LookupAsync("qwzx", "en", "tr", recordHistory: true);

        Assert.Equal(ResultStatus.NotFound, result.Status);
        Assert.Empty(_cache.Entries);
    }

    [Fact]
    public async Task TurkishWord_UsesOnlyTranslation()
    {
        _translator.Translations = ["book"];

        var result = await CreateService().LookupAsync("KİTAP", "tr", "en", recordHistory: true);

        Assert.Equal("kitap", result.Value!.Word);
        Assert.Empty(result.Value.Meanings);
        Assert.Equal(0, _dictionary.Calls);
    }

    [Theory]
    [InlineData(true, 1)]
    [InlineData(false, 0)]
    public async Task History_IsRecordedOnlyWhenRequested(bool record, int expected)
    {
        await CreateService().LookupAsync("bank", "en", "tr", record);

        Assert.Equal(expected, _history.Entries.Count);
    }

    [Fact]
    public async Task SavedWord_ReturnsNotebookId()
    {
        _notebook.Entries.Add(new NotebookEntry { Id = 7, Word = "bank", Language = "en", CreatedAt = Now });

        var result = await CreateService().LookupAsync("bank", "en", "tr", recordHistory: false);

        Assert.Equal(7, result.Value!.SavedEntryId);
    }

    [Theory]
    [InlineData("", "en", "tr")]
    [InlineData("bank", "en", "en")]
    [InlineData("bank", "en", "de")]
    public async Task InvalidInput_IsRejected(string text, string from, string to)
    {
        var result = await CreateService().LookupAsync(text, from, to, recordHistory: true);

        Assert.Equal(ResultStatus.Invalid, result.Status);
        Assert.Equal(0, _translator.Calls);
    }
}
