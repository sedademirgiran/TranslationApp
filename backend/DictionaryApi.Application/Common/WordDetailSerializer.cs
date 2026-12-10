using System.Text.Json;
using DictionaryApi.Application.Dtos;

namespace DictionaryApi.Application.Common;

/// <summary>Önbellekte saklanan JSON ile <see cref="WordDetailDto"/> arasında dönüşüm.</summary>
public static class WordDetailSerializer
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public static string Serialize(WordDetailDto detail) => JsonSerializer.Serialize(detail, Json);

    public static WordDetailDto Deserialize(string json) =>
        JsonSerializer.Deserialize<WordDetailDto>(json, Json)
        ?? throw new InvalidOperationException("Önbellek kaydı okunamadı.");
}
