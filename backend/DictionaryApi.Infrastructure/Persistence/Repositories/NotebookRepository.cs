using DictionaryApi.Application.Abstractions;
using DictionaryApi.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace DictionaryApi.Infrastructure.Persistence.Repositories;

public sealed class NotebookRepository(AppDbContext db) : INotebookRepository
{
    public Task<List<NotebookEntry>> GetAllAsync(CancellationToken ct = default) =>
        db.NotebookEntries.AsNoTracking().OrderByDescending(n => n.CreatedAt).ToListAsync(ct);

    public Task<int?> FindIdAsync(string word, string language, CancellationToken ct = default) =>
        db.NotebookEntries.Where(n => n.Word == word && n.Language == language).Select(n => (int?)n.Id).FirstOrDefaultAsync(ct);

    public Task<List<NotebookEntry>> FindManyAsync(IReadOnlyCollection<string> words, CancellationToken ct = default) =>
        db.NotebookEntries.AsNoTracking().Where(n => words.Contains(n.Word)).ToListAsync(ct);

    public async Task AddAsync(NotebookEntry entry, CancellationToken ct = default)
    {
        db.NotebookEntries.Add(entry);
        await db.SaveChangesAsync(ct);
    }

    public async Task<bool> DeleteAsync(int id, CancellationToken ct = default) =>
        await db.NotebookEntries.Where(n => n.Id == id).ExecuteDeleteAsync(ct) > 0;
}
