namespace DictionaryApi.Domain.Entities;

/// <summary>Harici servislerden gelen birleşik kelime detayının önbelleği.</summary>
public class WordCacheEntry
{
    public int Id { get; set; }

    /// <summary>Normalize edilmiş kelime (küçük harf, kırpılmış).</summary>
    public required string Word { get; set; }

    public required string FromLang { get; set; }
    public required string ToLang { get; set; }

    /// <summary>JSON olarak saklanan kelime detayı.</summary>
    public required string ResponseJson { get; set; }

    public DateTime CachedAt { get; set; }
}
