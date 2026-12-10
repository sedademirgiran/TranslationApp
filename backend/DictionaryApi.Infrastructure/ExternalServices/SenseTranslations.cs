using DictionaryApi.Application.Abstractions;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <param name="Items">Karşılıklar, önerilen sırayla.</param>
/// <param name="MainSenseCovered">Kelimenin ilk (ana) anlamının karşılığı listede var mı.</param>
public sealed record SenseTranslations(IReadOnlyList<string> Items, bool MainSenseCovered);

/// <summary>Karşılıkların yanında ana anlamın kapsanıp kapsanmadığını da bildiren çeviri kaynağı (Wiktionary).</summary>
public interface ISenseAwareTranslationClient : ITranslationClient
{
    Task<SenseTranslations> TranslateWithSenseAsync(string text, string from, string to, CancellationToken ct = default);
}
