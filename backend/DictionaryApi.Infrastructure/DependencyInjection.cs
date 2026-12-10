using DictionaryApi.Application.Abstractions;
using DictionaryApi.Infrastructure.ExternalServices;
using DictionaryApi.Infrastructure.Persistence;
using DictionaryApi.Infrastructure.Persistence.Repositories;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DictionaryApi.Infrastructure;

public static class DependencyInjection
{
    // Wikimedia, istemcinin kendini tanıtan bir User-Agent göndermesini ister.
    private const string UserAgent = "EnTrSozluk/1.0 (ders projesi; ASP.NET Core)";

    /// <summary>Veritabanı, repository'ler ve harici API istemcilerini kaydeder.</summary>
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        // LocalDB boşta kalınca kapanır ve yeniden açılması birkaç saniye sürer; geçici hatalarda sorgu tekrar denenir.
        services.AddDbContext<AppDbContext>(o => o.UseSqlServer(
            configuration.GetConnectionString("Default"),
            sql => sql.EnableRetryOnFailure(maxRetryCount: 3)));

        services.AddScoped<IWordCacheRepository, WordCacheRepository>();
        services.AddScoped<INotebookRepository, NotebookRepository>();
        services.AddScoped<ISearchHistoryRepository, SearchHistoryRepository>();
        services.AddScoped<IDailyWordRepository, DailyWordRepository>();

        services.Configure<ExternalApiOptions>(configuration.GetSection(ExternalApiOptions.SectionName));

        services.AddHttpClient<IDictionaryClient, FreeDictionaryClient>((sp, http) =>
            Configure(http, sp.GetRequiredService<IOptions<ExternalApiOptions>>().Value.FreeDictionaryBaseUrl, sp));

        // Telaffuz kaydı: Wiktionary sayfasındaki ses dosyası, Wikimedia Commons'tan MP3.
        services.AddHttpClient<IPronunciationAudioClient, WikimediaAudioClient>((sp, http) =>
            Configure(http, sp.GetRequiredService<IOptions<ExternalApiOptions>>().Value.WiktionaryBaseUrl, sp));

        // Çeviri: önce Wiktionary (anlama göre ayrılmış, editörlerin girdiği karşılıklar),
        // karşılık yoksa MyMemory. Kaynak değiştirilmek istenirse yalnızca bu kayıtlar değişir.
        services.AddHttpClient<WiktionaryClient>((sp, http) =>
            Configure(http, sp.GetRequiredService<IOptions<ExternalApiOptions>>().Value.WiktionaryBaseUrl, sp));
        services.AddHttpClient<MyMemoryClient>((sp, http) =>
            Configure(http, sp.GetRequiredService<IOptions<ExternalApiOptions>>().Value.MyMemoryBaseUrl, sp));
        services.AddTransient<ITranslationClient>(sp => new FallbackTranslationClient(
            sp.GetRequiredService<WiktionaryClient>(),
            sp.GetRequiredService<MyMemoryClient>(),
            sp.GetRequiredService<ILogger<FallbackTranslationClient>>()));

        return services;
    }

    /// <summary>Veritabanı yoksa oluşturur, bekleyen migration'ları uygular.</summary>
    public static async Task MigrateDatabaseAsync(this IServiceProvider services)
    {
        await using var scope = services.CreateAsyncScope();
        await scope.ServiceProvider.GetRequiredService<AppDbContext>().Database.MigrateAsync();
    }

    private static void Configure(HttpClient http, string baseUrl, IServiceProvider sp)
    {
        http.BaseAddress = new Uri(baseUrl);
        http.Timeout = TimeSpan.FromSeconds(sp.GetRequiredService<IOptions<ExternalApiOptions>>().Value.TimeoutSeconds);
        http.DefaultRequestHeaders.UserAgent.ParseAdd(UserAgent);
    }
}
