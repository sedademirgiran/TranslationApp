using DictionaryApi.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;

namespace DictionaryApi.Infrastructure.Persistence;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<WordCacheEntry> WordCache => Set<WordCacheEntry>();
    public DbSet<NotebookEntry> NotebookEntries => Set<NotebookEntry>();
    public DbSet<SearchHistoryEntry> SearchHistory => Set<SearchHistoryEntry>();
    public DbSet<DailyWord> DailyWords => Set<DailyWord>();

    /// <summary>Tüm tarihler UTC saklanır; okunurken de UTC olarak işaretlenir (JSON'da "Z" ekiyle döner).</summary>
    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder) =>
        configurationBuilder.Properties<DateTime>().HaveConversion<UtcDateTimeConverter>();

    private sealed class UtcDateTimeConverter() : ValueConverter<DateTime, DateTime>(
        v => v.ToUniversalTime(),
        v => DateTime.SpecifyKind(v, DateTimeKind.Utc));

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<WordCacheEntry>(e =>
        {
            e.ToTable("WordCache");
            e.Property(x => x.Word).HasMaxLength(100);
            e.Property(x => x.FromLang).HasMaxLength(2).IsFixedLength();
            e.Property(x => x.ToLang).HasMaxLength(2).IsFixedLength();
            // Arama her zaman bu üçlüyle tam eşleşmedir; benzersiz index sayesinde hızlıdır.
            e.HasIndex(x => new { x.Word, x.FromLang, x.ToLang }).IsUnique();
        });

        b.Entity<NotebookEntry>(e =>
        {
            e.ToTable("NotebookEntries");
            e.Property(x => x.Word).HasMaxLength(100);
            e.Property(x => x.Language).HasMaxLength(2).IsFixedLength();
            e.Property(x => x.Translation).HasMaxLength(200);
            e.HasIndex(x => new { x.Word, x.Language }).IsUnique();
        });

        b.Entity<SearchHistoryEntry>(e =>
        {
            e.ToTable("SearchHistory");
            e.Property(x => x.Query).HasMaxLength(100);
            e.Property(x => x.FromLang).HasMaxLength(2).IsFixedLength();
            e.Property(x => x.ToLang).HasMaxLength(2).IsFixedLength();
            e.Property(x => x.Translation).HasMaxLength(200);
            e.HasIndex(x => x.SearchedAt);
        });

        b.Entity<DailyWord>(e =>
        {
            e.ToTable("DailyWords");
            e.Property(x => x.Word).HasMaxLength(100);
            e.HasIndex(x => x.OrderNo).IsUnique();
            e.HasData(DailyWordSeed.Words.Select((w, i) => new DailyWord { Id = i + 1, Word = w, OrderNo = i }));
        });
    }
}
