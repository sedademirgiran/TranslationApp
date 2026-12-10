using System.Text.Json;

namespace DictionaryApi.Infrastructure.ExternalServices;

public sealed record MyMemoryMatch(string? Translation, double Score);

/// <summary>MyMemory yanıtının kullanılan kısmı: ana çeviri, alternatifler ve kota durumu.</summary>
public sealed record MyMemoryResponse(string? Primary, IReadOnlyList<MyMemoryMatch> Matches, bool QuotaFinished)
{
    /// <summary>Eşleşme puanı sayı değilse kullanılan varsayılan puan.</summary>
    private const double DefaultScore = 0.5;

    /// <summary>Alanlar zaman zaman farklı türde gelebildiği için JSON elle okunur.</summary>
    public static MyMemoryResponse Parse(string json)
    {
        using var doc = JsonDocument.Parse(json);
        var root = doc.RootElement;

        var quota = root.TryGetProperty("quotaFinished", out var q) && q.ValueKind == JsonValueKind.True;

        string? primary = null;
        if (root.TryGetProperty("responseData", out var data) && data.ValueKind == JsonValueKind.Object &&
            data.TryGetProperty("translatedText", out var t) && t.ValueKind == JsonValueKind.String)
            primary = t.GetString();

        var matches = new List<MyMemoryMatch>();
        if (root.TryGetProperty("matches", out var m) && m.ValueKind == JsonValueKind.Array)
        {
            foreach (var item in m.EnumerateArray())
            {
                var translation = item.TryGetProperty("translation", out var tr) && tr.ValueKind == JsonValueKind.String
                    ? tr.GetString() : null;
                var score = item.TryGetProperty("match", out var s) && s.ValueKind == JsonValueKind.Number
                    ? s.GetDouble() : DefaultScore;
                matches.Add(new MyMemoryMatch(translation, score));
            }
        }

        return new MyMemoryResponse(primary, matches, quota);
    }
}
