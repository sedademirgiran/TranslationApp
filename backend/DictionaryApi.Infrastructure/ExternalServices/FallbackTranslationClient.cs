using DictionaryApi.Application.Abstractions;
using Microsoft.Extensions.Logging;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// İki çeviri kaynağını birlikte kullanır; ikisine de aynı anda sorulur.
/// <list type="bullet">
/// <item>Birincil (Wiktionary) karşılık verirse liste ondan gelir. Yedeğin (MyMemory) önerdiği
/// karşılıklardan biri bu listede de varsa, iki kaynağın uzlaştığı o karşılık başa alınır.
/// Wiktionary anlamları tarih sırasıyla verdiğinden "fast" → "berk, hızlı" gelir; uzlaşma ile "hızlı" öne çıkar.
/// Karşılaştırmada şapka yok sayılır: "âdil" ile "adil" aynı karşılıktır (güncel yazım kullanılır).
/// MyMemory'nin yanlışları ("book" → "rezervasyon") Wiktionary listesinde olmadığı için etkisizdir.</item>
/// <item>Wiktionary'de kelimenin ana anlamının Türkçesi girilmemişse (ör. "assist" → yalnızca spordaki "asist")
/// yedeğin ilk önerisi ("yardımcı olmak") başa alınır.</item>
/// <item>Birincil karşılık vermezse ya da servise ulaşılamazsa yedeğin sonucu kullanılır.</item>
/// </list>
/// Uygulama katmanı bu düzeni bilmez, yalnızca <see cref="ITranslationClient"/> görür.
/// </summary>
public sealed class FallbackTranslationClient(
    ITranslationClient primary,
    ITranslationClient fallback,
    ILogger<FallbackTranslationClient> logger) : ITranslationClient
{
    public const int MaxTranslations = 5;

    public async Task<IReadOnlyList<string>> TranslateAsync(string text, string from, string to, CancellationToken ct = default)
    {
        // async yardımcılar: hemen fırlatılan hatalar da göreve (Task) taşınır, aşağıda yakalanır.
        async Task<SenseTranslations> AskPrimary() => primary is ISenseAwareTranslationClient senseAware
            ? await senseAware.TranslateWithSenseAsync(text, from, to, ct)
            : new SenseTranslations(await primary.TranslateAsync(text, from, to, ct), true);
        async Task<IReadOnlyList<string>> AskFallback() => await fallback.TranslateAsync(text, from, to, ct);
        var primaryTask = AskPrimary();
        var fallbackTask = AskFallback();

        var main = new SenseTranslations([], true);
        try
        {
            main = await primaryTask;
        }
        catch (ExternalServiceException ex)
        {
            logger.LogWarning(ex, "Birincil çeviri kaynağı kullanılamadı, yedeğe geçiliyor: {Text}", text);
        }

        // Birincil boşsa yedeğin sonucu (ya da hatası) doğrudan döner.
        if (main.Items.Count == 0) return await fallbackTask;

        IReadOnlyList<string> check;
        try
        {
            check = await fallbackTask;
        }
        catch (ExternalServiceException)
        {
            return main.Items;   // çapraz kontrol yapılamadı; birincil liste yeterli
        }

        return Combine(main.Items, check, main.MainSenseCovered);
    }

    /// <summary>
    /// Ana anlam kapsanıyorsa yedeğin sırasıyla birincil listede de bulunan ilk karşılığı başa taşır;
    /// kapsanmıyorsa yedeğin ilk önerisini başa ekler.
    /// </summary>
    public static IReadOnlyList<string> Combine(IReadOnlyList<string> main, IReadOnlyList<string> check, bool mainSenseCovered = true)
    {
        var lead = mainSenseCovered
            ? check.FirstOrDefault(c => main.Any(m => SameWord(m, c)))
            : check.FirstOrDefault();
        if (lead is null) return main;

        var rest = main.Where(m => !SameWord(m, lead));
        return [lead, .. rest.Take(MaxTranslations - 1)];
    }

    /// <summary>Şapkalı harfler (â, î, û) yok sayılarak karşılaştırır.</summary>
    public static bool SameWord(string a, string b) =>
        string.Equals(Unhat(a), Unhat(b), StringComparison.OrdinalIgnoreCase);

    private static string Unhat(string s) =>
        s.Replace('â', 'a').Replace('î', 'i').Replace('û', 'u').Replace('Â', 'A').Replace('Î', 'İ').Replace('Û', 'U');
}
