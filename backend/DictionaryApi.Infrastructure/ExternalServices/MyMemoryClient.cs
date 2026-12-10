using System.Net;
using System.Text.Json;
using DictionaryApi.Application.Abstractions;
using DictionaryApi.Domain;
using Microsoft.Extensions.Options;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>https://mymemory.translated.net istemcisi. Sonuçların sıralanması <see cref="TranslationRanker"/>'dadır.</summary>
public sealed class MyMemoryClient(HttpClient http, IOptions<ExternalApiOptions> options) : ITranslationClient
{
    private const string ServiceName = "MyMemory";

    public async Task<IReadOnlyList<string>> TranslateAsync(string text, string from, string to, CancellationToken ct = default)
    {
        var url = $"get?q={Uri.EscapeDataString(text)}&langpair={from}|{to}";
        var email = options.Value.MyMemoryEmail;
        if (!string.IsNullOrWhiteSpace(email)) url += $"&de={Uri.EscapeDataString(email)}";

        MyMemoryResponse response;
        try
        {
            using var httpResponse = await http.GetAsync(url, ct);
            if (httpResponse.StatusCode == HttpStatusCode.TooManyRequests)
                throw new ExternalServiceException(ServiceName, "istek sınırı doldu", isBusy: true);
            if (!httpResponse.IsSuccessStatusCode)
                throw new ExternalServiceException(ServiceName, $"HTTP {(int)httpResponse.StatusCode}");
            response = MyMemoryResponse.Parse(await httpResponse.Content.ReadAsStringAsync(ct));
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or JsonException
                                   && !ct.IsCancellationRequested)
        {
            throw new ExternalServiceException(ServiceName, "servise ulaşılamadı", ex);
        }

        if (response.QuotaFinished)
            throw new ExternalServiceException(ServiceName, "günlük kullanım limiti doldu", isBusy: true);

        return TranslationRanker.Rank(WordText.Normalize(text, from), to, response);
    }
}
