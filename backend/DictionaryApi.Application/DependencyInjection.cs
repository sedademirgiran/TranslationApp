using DictionaryApi.Application.Services;
using Microsoft.Extensions.DependencyInjection;

namespace DictionaryApi.Application;

public static class DependencyInjection
{
    /// <summary>Uygulama servislerini kaydeder. Altyapı (veritabanı, harici API) Infrastructure katmanından gelir.</summary>
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddSingleton(TimeProvider.System);
        services.AddScoped<IWordLookupService, WordLookupService>();
        services.AddScoped<IDailyWordService, DailyWordService>();
        services.AddScoped<INotebookService, NotebookService>();
        services.AddScoped<IHistoryService, HistoryService>();
        services.AddScoped<ICacheService, CacheService>();
        return services;
    }
}
