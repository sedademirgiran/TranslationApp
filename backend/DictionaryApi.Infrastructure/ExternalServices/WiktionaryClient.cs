using System.Net;
using DictionaryApi.Application.Abstractions;
using DictionaryApi.Domain;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// https://en.wiktionary.org istemcisi. Sayfanın ham metni (wikitext) alınır, çeviriler
/// <see cref="WiktionaryParser"/> ile çıkarılır. Anahtar gerektirmez; içerik CC BY-SA lisanslıdır.
/// </summary>
public sealed class WiktionaryClient(HttpClient http) : ISenseAwareTranslationClient
{
    private const string ServiceName = "Wiktionary";

    public async Task<IReadOnlyList<string>> TranslateAsync(string text, string from, string to, CancellationToken ct = default) =>
        (await TranslateWithSenseAsync(text, from, to, ct)).Items;

    public async Task<SenseTranslations> TranslateWithSenseAsync(string text, string from, string to, CancellationToken ct = default)
    {
        var word = WordText.Normalize(text, from);

        if (from == Languages.English && to == Languages.Turkish)
        {
            var page = await GetPageAsync(word, ct);
            if (page is null) return new([], true);
            // Çok anlamlı maddelerde çeviriler ayrı bir alt sayfadadır.
            var subpage = page.Contains("{{see translation subpage", StringComparison.OrdinalIgnoreCase)
                ? await GetPageAsync($"{word}/translations", ct)
                : null;
            return WiktionaryParser.EnglishToTurkishWithSense(page, subpage);
        }

        if (from == Languages.Turkish && to == Languages.English)
        {
            var page = await GetPageAsync(word, ct);
            return new(page is null ? [] : WiktionaryParser.TurkishToEnglish(page), true);
        }

        return new([], true);
    }

    /// <summary>Sayfa yoksa null döner.</summary>
    private async Task<string?> GetPageAsync(string title, CancellationToken ct)
    {
        try
        {
            using var response = await http.GetAsync($"w/index.php?action=raw&title={Uri.EscapeDataString(title)}", ct);
            if (response.StatusCode == HttpStatusCode.NotFound) return null;
            if (response.StatusCode == HttpStatusCode.TooManyRequests)
                throw new ExternalServiceException(ServiceName, "istek sınırı doldu", isBusy: true);
            if (!response.IsSuccessStatusCode)
                throw new ExternalServiceException(ServiceName, $"HTTP {(int)response.StatusCode}");
            return await response.Content.ReadAsStringAsync(ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            throw new ExternalServiceException(ServiceName, "servise ulaşılamadı", ex);
        }
    }
}
