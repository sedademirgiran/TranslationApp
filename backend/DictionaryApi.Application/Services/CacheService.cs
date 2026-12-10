using DictionaryApi.Application.Abstractions;

namespace DictionaryApi.Application.Services;

public interface ICacheService
{
    /// <summary>Kelime önbelleğini temizler. Defter ve geçmiş etkilenmez.</summary>
    Task ClearAsync(CancellationToken ct = default);
}

public sealed class CacheService(IWordCacheRepository cache) : ICacheService
{
    public Task ClearAsync(CancellationToken ct = default) => cache.ClearAsync(ct);
}
