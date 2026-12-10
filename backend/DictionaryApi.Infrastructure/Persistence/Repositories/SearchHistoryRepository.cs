using DictionaryApi.Application.Abstractions;
using DictionaryApi.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace DictionaryApi.Infrastructure.Persistence.Repositories;

public sealed class SearchHistoryRepository(AppDbContext db) : ISearchHistoryRepository
{
    public async Task AddAsync(SearchHistoryEntry entry, CancellationToken ct = default)
    {
        db.SearchHistory.Add(entry);
        await db.SaveChangesAsync(ct);
    }

    public async Task<List<HistorySummary>> GetRecentAsync(int max, CancellationToken ct = default)
    {
        // Gruplama, sıralama ve sınırlama SQL'de yapılır; sonuç sonra modele çevrilir.
        var rows = await db.SearchHistory
            .GroupBy(h => new { h.Query, h.FromLang, h.ToLang })
            .Select(g => new
            {
                g.Key.Query,
                g.Key.FromLang,
                g.Key.ToLang,
                Last = g.Max(h => h.SearchedAt),
                // En son bakılmadaki karşılık
                Translation = g.OrderByDescending(h => h.SearchedAt).Select(h => h.Translation).FirstOrDefault(),
            })
            .OrderByDescending(x => x.Last)
            .Take(max)
            .ToListAsync(ct);

        return rows.Select(r => new HistorySummary(r.Query, r.FromLang, r.ToLang, r.Last, r.Translation)).ToList();
    }

    public Task<int> DeleteWordAsync(string word, string from, CancellationToken ct = default) =>
        db.SearchHistory.Where(h => h.Query == word && h.FromLang == from).ExecuteDeleteAsync(ct);

    public Task ClearAsync(CancellationToken ct = default) => db.SearchHistory.ExecuteDeleteAsync(ct);
}
