using DictionaryApi.Application.Abstractions;
using DictionaryApi.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace DictionaryApi.Infrastructure.Persistence.Repositories;

public sealed class WordCacheRepository(AppDbContext db, ILogger<WordCacheRepository> logger) : IWordCacheRepository
{
    public Task<WordCacheEntry?> FindAsync(string word, string from, string to, CancellationToken ct = default) =>
        db.WordCache.AsNoTracking().SingleOrDefaultAsync(c => c.Word == word && c.FromLang == from && c.ToLang == to, ct);

    public Task<List<WordCacheEntry>> FindManyAsync(IReadOnlyCollection<string> words, CancellationToken ct = default) =>
        db.WordCache.AsNoTracking().Where(c => words.Contains(c.Word)).ToListAsync(ct);

    public async Task UpsertAsync(string word, string from, string to, string responseJson, DateTime cachedAt, CancellationToken ct = default)
    {
        var existing = await db.WordCache.SingleOrDefaultAsync(c => c.Word == word && c.FromLang == from && c.ToLang == to, ct);
        if (existing is null)
        {
            db.WordCache.Add(new WordCacheEntry { Word = word, FromLang = from, ToLang = to, ResponseJson = responseJson, CachedAt = cachedAt });
        }
        else
        {
            existing.ResponseJson = responseJson;
            existing.CachedAt = cachedAt;
        }

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException ex)
        {
            // Aynı kelime aynı anda iki kez arandıysa benzersiz index ikinci kaydı reddeder; sonuç zaten önbellekte.
            logger.LogDebug(ex, "Önbellek kaydı atlandı: {Word}", word);
            db.ChangeTracker.Clear();
        }
    }

    public Task ClearAsync(CancellationToken ct = default) => db.WordCache.ExecuteDeleteAsync(ct);
}
