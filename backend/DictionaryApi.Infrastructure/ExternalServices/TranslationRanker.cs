using System.Net;
using System.Text.RegularExpressions;
using DictionaryApi.Domain;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// MyMemory'nin ana çevirisi tek kelimede her zaman en iyisi değildir (ör. "bank" → "Sedde").
/// Bu yüzden ana çeviri ve alternatifler puanlanır: birden çok kaynakta geçen karşılık öne çıkar,
/// kelimenin kendisi ve cümle parçası gibi uzun sonuçlar elenir.
/// </summary>
public static partial class TranslationRanker
{
    public const int MaxTranslations = 5;
    public const double PrimaryBonus = 0.5;
    private const int MaxCandidateLength = 60;

    /// <param name="source">Normalize edilmiş aranan kelime.</param>
    /// <param name="targetLang">Karşılıkların dili.</param>
    public static List<string> Rank(string source, string targetLang, MyMemoryResponse response)
    {
        // Karşılık, aranandan en çok bir kelime uzun olabilir: "numerous" → "sayısız" kalır, cümle parçaları elenir.
        var maxWords = WordCount(source) + 1;
        var scores = new Dictionary<string, double>();
        var order = new List<string>();

        void Add(string? candidate, double score)
        {
            var clean = Clean(candidate, targetLang);
            if (clean is null || WordCount(clean) > maxWords || !IsPlausible(clean, source, targetLang)) return;
            // Çevrilmemiş kelime Türkçe kurallarla küçültülünce bozulur ("Internet" → "ınternet"); kaynak biçimi kullanılır.
            if (clean != source && Clean(candidate, Languages.English) == source) clean = source;
            if (scores.TryAdd(clean, 0)) order.Add(clean);
            scores[clean] += score * Weight(clean, targetLang);
        }

        Add(response.Primary, PrimaryBonus);
        foreach (var match in response.Matches) Add(match.Translation, match.Score);

        // Eşit puanda ilk görülen önde kalır (OrderBy kararlıdır).
        var ranked = order.OrderByDescending(c => scores[c]).ToList();

        // Kelimenin kendisi (çevrilmemiş hali) yalnızca başka karşılık yoksa kalır (ör. "internet").
        if (ranked.Count > 1) ranked.RemoveAll(c => c == source);

        return ranked.Take(MaxTranslations).ToList();
    }

    /// <summary>HTML kodlarını çözer, sondaki noktalama işaretlerini atar, küçük harfe çevirir.</summary>
    public static string? Clean(string? candidate, string lang)
    {
        if (string.IsNullOrWhiteSpace(candidate)) return null;
        var c = WebUtility.HtmlDecode(candidate).Trim().TrimEnd('.', '!', '?', ',', ';', ':').Trim();
        if (c.Length == 0 || c.Length > MaxCandidateLength) return null;
        return WordText.ToLower(c, lang);
    }

    /// <summary>
    /// Çeviri belleğindeki bozuk kayıtları eler: rakam/simge içerenler ("vast 12", "++"),
    /// kaynakta olmayan bir olumsuzluk ekleyenler ("big" → "büyük değil"), "na" ve "undefined" gibi boş kayıtlar.
    /// </summary>
    public static bool IsPlausible(string candidate, string source, string targetLang)
    {
        if (!candidate.All(c => char.IsLetter(c) || c is ' ' or '-' or '\'')) return false;
        // Çeviri belleğinde "yok" anlamında kalmış kayıtlar ve yazılım hataları
        if (candidate.Length < 2 || candidate is "na" or "n a" || candidate.Contains("undefined")) return false;
        if (targetLang == Languages.Turkish && candidate.Split(' ').Contains("değil") && !source.Split(' ').Contains("not"))
            return false;
        return true;
    }

    public const double InflectedWeight = 0.3;

    /// <summary>
    /// Sözlük biçiminde olmayan, cümleden kopmuş çekimli Türkçe biçimler geri plana itilir:
    /// "vardır", "sürdüler", "kaçamazlar", "hayatlarını", "hedeflerinize". Elenmezler; tek seçenekse yine gösterilir.
    /// </summary>
    public static double Weight(string candidate, string targetLang) =>
        targetLang == Languages.Turkish && InflectedRegex().IsMatch(candidate.Split(' ')[^1]) ? InflectedWeight : 1;

    // -dır/-tır (bildirme), -lar/-ler (çoğul ya da 3. çoğul kişi), -larını (iyelik + belirtme), -ınız (2. çoğul iyelik)
    [GeneratedRegex("^(?:.{3,}[dt][ıiuü]r|.{2,}(?:lar|ler)|.*(?:lar|ler)[ıi]n?[ıi]|.*[ıiuü]n[ıiuü]z[ae]?)$")]
    private static partial Regex InflectedRegex();

    private static int WordCount(string text) => text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length;
}
