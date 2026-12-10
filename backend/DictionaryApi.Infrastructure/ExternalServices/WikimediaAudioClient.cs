using System.Net;
using DictionaryApi.Application.Abstractions;
using Microsoft.Extensions.Logging;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// Kelimenin telaffuz kaydı: Wiktionary sayfasındaki <c>{{audio|en|…}}</c> dosyası, Wikimedia Commons'tan MP3 olarak.
/// Free Dictionary'nin kendi ses adresleri (api.dictionaryapi.dev/media) erişime kapandığı için kullanılır.
/// Kayıtlar açık lisanslıdır (çoğu CC BY-SA). Telaffuz isteğe bağlı olduğundan hata aramayı bozmaz; null döner.
/// </summary>
public sealed class WikimediaAudioClient(HttpClient http, ILogger<WikimediaAudioClient> logger) : IPronunciationAudioClient
{
    public async Task<string?> GetAudioUrlAsync(string word, CancellationToken ct = default)
    {
        try
        {
            using var response = await http.GetAsync($"w/index.php?action=raw&title={Uri.EscapeDataString(word)}", ct);
            if (response.StatusCode == HttpStatusCode.NotFound || !response.IsSuccessStatusCode) return null;
            var file = WikimediaAudio.FindEnglishAudio(await response.Content.ReadAsStringAsync(ct));
            return file is null ? null : WikimediaAudio.Mp3Url(file);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            logger.LogInformation(ex, "Telaffuz kaydı alınamadı: {Word}", word);
            return null;
        }
    }
}
