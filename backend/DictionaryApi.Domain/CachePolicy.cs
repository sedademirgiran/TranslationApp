namespace DictionaryApi.Domain;

/// <summary>
/// Önbellek kuralı: kayıt 30 gün tazedir. Eskiyen kayıt yenilenir;
/// harici servise ulaşılamazsa eski kayıt yine de gösterilir.
/// </summary>
public static class CachePolicy
{
    public static readonly TimeSpan Lifetime = TimeSpan.FromDays(30);

    public static bool IsFresh(DateTime cachedAtUtc, DateTime nowUtc) => nowUtc - cachedAtUtc < Lifetime;
}
