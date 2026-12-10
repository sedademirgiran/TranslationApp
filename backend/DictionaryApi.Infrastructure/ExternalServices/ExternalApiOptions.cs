namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>appsettings.json → "ExternalApis" bölümü.</summary>
public class ExternalApiOptions
{
    public const string SectionName = "ExternalApis";

    public string FreeDictionaryBaseUrl { get; set; } = "https://api.dictionaryapi.dev/api/v2/entries/en/";
    public string MyMemoryBaseUrl { get; set; } = "https://api.mymemory.translated.net/";
    public string WiktionaryBaseUrl { get; set; } = "https://en.wiktionary.org/";

    /// <summary>İsteğe bağlı: MyMemory'nin daha yüksek günlük limiti için e-posta. Depoya yazılmaz, User Secrets ile verilir.</summary>
    public string? MyMemoryEmail { get; set; }

    public int TimeoutSeconds { get; set; } = 10;
}
