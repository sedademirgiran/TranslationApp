namespace DictionaryApi.Domain.Entities;

/// <summary>Defterim → Geçmiş. Her bakılan kelime için bir kayıt.</summary>
public class SearchHistoryEntry
{
    public int Id { get; set; }
    public required string Query { get; set; }
    public required string FromLang { get; set; }
    public required string ToLang { get; set; }
    public DateTime SearchedAt { get; set; }

    /// <summary>Bakıldığı andaki ana karşılık. Önbellek temizlense de geçmişte görünmeye devam eder.</summary>
    public string? Translation { get; set; }
}
