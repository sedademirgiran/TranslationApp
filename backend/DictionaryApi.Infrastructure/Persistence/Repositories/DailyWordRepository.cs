using DictionaryApi.Application.Abstractions;
using Microsoft.EntityFrameworkCore;

namespace DictionaryApi.Infrastructure.Persistence.Repositories;

public sealed class DailyWordRepository(AppDbContext db) : IDailyWordRepository
{
    public Task<int> CountAsync(CancellationToken ct = default) => db.DailyWords.CountAsync(ct);

    public Task<string?> GetWordAsync(int orderNo, CancellationToken ct = default) =>
        db.DailyWords.Where(d => d.OrderNo == orderNo).Select(d => d.Word).SingleOrDefaultAsync(ct);
}
