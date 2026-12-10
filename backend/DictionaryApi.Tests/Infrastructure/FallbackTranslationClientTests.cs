using DictionaryApi.Application.Abstractions;
using DictionaryApi.Infrastructure.ExternalServices;
using DictionaryApi.Tests.Application;
using Microsoft.Extensions.Logging.Abstractions;

namespace DictionaryApi.Tests.Infrastructure;

public class FallbackTranslationClientTests
{
    private static (FallbackTranslationClient Client, FakeTranslator Primary, FakeTranslator Fallback) Create()
    {
        var primary = new FakeTranslator();
        var fallback = new FakeTranslator { Translations = ["yedek"] };
        return (new FallbackTranslationClient(primary, fallback, NullLogger<FallbackTranslationClient>.Instance), primary, fallback);
    }

    [Fact]
    public async Task PrimaryHasResult_PrimaryListIsKept()
    {
        var (client, primary, fallback) = Create();
        primary.Translations = ["kitap", "yer ayırma"];
        fallback.Translations = ["rezervasyon", "rezervasyon yapın", "kitap"];

        // MyMemory'nin yanlış ilk önerisi listede olmadığı için sıra değişmez.
        Assert.Equal(["kitap", "yer ayırma"], await client.TranslateAsync("book", "en", "tr"));
    }

    [Fact]
    public async Task AgreedTranslationMovesToFront()
    {
        var (client, primary, fallback) = Create();
        primary.Translations = ["berk", "hızlı", "oruç tutmak"];
        fallback.Translations = ["hızlı", "oruç tutmak"];

        Assert.Equal(["hızlı", "berk", "oruç tutmak"], await client.TranslateAsync("fast", "en", "tr"));
    }

    [Fact]
    public async Task PrimaryEmpty_UsesFallback()
    {
        var (client, _, _) = Create();

        Assert.Equal(["yedek"], await client.TranslateAsync("glum", "en", "tr"));
    }

    [Fact]
    public async Task PrimaryUnavailable_UsesFallback()
    {
        var (client, primary, _) = Create();
        primary.Fail = true;

        Assert.Equal(["yedek"], await client.TranslateAsync("book", "en", "tr"));
    }

    [Fact]
    public async Task FallbackUnavailable_PrimaryStillReturned()
    {
        var (client, primary, fallback) = Create();
        primary.Translations = ["kitap"];
        fallback.Fail = true;

        Assert.Equal(["kitap"], await client.TranslateAsync("book", "en", "tr"));
    }

    [Fact]
    public async Task BothUnavailable_Throws()
    {
        var (client, primary, fallback) = Create();
        primary.Fail = true;
        fallback.Fail = true;

        await Assert.ThrowsAsync<ExternalServiceException>(() => client.TranslateAsync("book", "en", "tr"));
    }
    [Fact]
    public async Task AgreementIgnoresCircumflex_ModernSpellingWins()
    {
        var (client, primary, fallback) = Create();
        primary.Translations = ["güzel", "masum", "açık", "âdil", "kayda değer"];
        fallback.Translations = ["adil", "orta"];

        Assert.Equal(["adil", "güzel", "masum", "açık", "kayda değer"], await client.TranslateAsync("fair", "en", "tr"));
    }

    [Fact]
    public async Task MainSenseMissingInWiktionary_FallbackSuggestionLeads()
    {
        var primary = new SenseAwareFake(["asist"], mainSenseCovered: false);
        var fallback = new FakeTranslator { Translations = ["yardımcı olmak", "yardım"] };
        var client = new FallbackTranslationClient(primary, fallback, NullLogger<FallbackTranslationClient>.Instance);

        Assert.Equal(["yardımcı olmak", "asist"], await client.TranslateAsync("assist", "en", "tr"));
    }

    [Fact]
    public async Task MainSenseCovered_FallbackDisagreement_Ignored()
    {
        var primary = new SenseAwareFake(["kitap", "yer ayırma"], mainSenseCovered: true);
        var fallback = new FakeTranslator { Translations = ["rezervasyon"] };
        var client = new FallbackTranslationClient(primary, fallback, NullLogger<FallbackTranslationClient>.Instance);

        Assert.Equal(["kitap", "yer ayırma"], await client.TranslateAsync("book", "en", "tr"));
    }

    private sealed class SenseAwareFake(IReadOnlyList<string> items, bool mainSenseCovered) : ISenseAwareTranslationClient
    {
        public Task<SenseTranslations> TranslateWithSenseAsync(string text, string from, string to, CancellationToken ct = default) =>
            Task.FromResult(new SenseTranslations(items, mainSenseCovered));

        public Task<IReadOnlyList<string>> TranslateAsync(string text, string from, string to, CancellationToken ct = default) =>
            Task.FromResult(items);
    }
}
