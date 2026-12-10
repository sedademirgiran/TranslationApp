using System.Text.RegularExpressions;
using DictionaryApi.Domain;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// Wiktionary sayfa metninden (wikitext) çeviri çıkarır.
/// EN → TR: İngilizce maddedeki anlam başına çeviri tablolarının "Turkish" satırları.
/// TR → EN: Türkçe maddedeki tanım satırlarında bağlantı verilen İngilizce kelimeler.
/// Her iki yönde de her anlamın ilk karşılığı öne alınır; böylece ana anlam başta olur
/// ve farklı anlamlar (ör. book → kitap, yer ayırma) listede temsil edilir.
/// </summary>
public static partial class WiktionaryParser
{
    public const int MaxTranslations = 5;
    private const int MaxWordsPerTranslation = 3;

    private static readonly HashSet<string> PartsOfSpeech = new(StringComparer.OrdinalIgnoreCase)
    {
        "Noun", "Verb", "Adjective", "Adverb", "Pronoun", "Preposition", "Conjunction", "Interjection",
        "Numeral", "Determiner", "Particle", "Phrase", "Proper noun", "Postposition", "Suffix", "Prefix",
    };

    // ---------------- EN → TR ----------------

    /// <param name="page">İngilizce kelimenin sayfası.</param>
    /// <param name="translationsSubpage">Büyük maddelerde çevirilerin tutulduğu "kelime/translations" sayfası (varsa).</param>
    public static List<string> EnglishToTurkish(string page, string? translationsSubpage = null) =>
        EnglishToTurkishWithSense(page, translationsSubpage).Items.ToList();

    /// <summary>
    /// Çevirilerle birlikte, kelimenin ilk (ana) anlamının Türkçe karşılığının girilip girilmediğini de verir.
    /// Ör. "assist" maddesinde "to help" tablosunda Türkçe yoktur; listede yalnızca spor anlamı (asist) kalır.
    /// </summary>
    public static SenseTranslations EnglishToTurkishWithSense(string page, string? translationsSubpage = null)
    {
        var tables = new List<Table>();
        CollectTables(Section(page, "English"), translationsSubpage, tables);
        var mainSenseCovered = tables.Count == 0 || tables[0].Items.Count > 0;
        return new SenseTranslations(PickFromTables(tables), mainSenseCovered);
    }

    private sealed record Table(string PartOfSpeech, List<string> Items);

    private static void CollectTables(string text, string? subpage, List<Table> tables, string pos = "")
    {
        Table? current = null;
        foreach (var raw in Lines(text))
        {
            var line = raw.Trim();
            var heading = HeadingRegex().Match(line);
            if (heading.Success)
            {
                var name = heading.Groups[2].Value.Trim();
                if (PartsOfSpeech.Contains(name)) pos = name;
                continue;
            }

            if (line.StartsWith("{{see translation subpage", StringComparison.OrdinalIgnoreCase))
            {
                // {{see translation subpage|Noun}} → alt sayfadaki aynı başlıklı bölüm, bu noktaya eklenir (anlam sırası korunur).
                if (subpage is null) continue;
                var target = SubpageTarget(line) ?? pos;
                CollectTables(SubSection(Section(subpage, "English"), target), null, tables, target);
                continue;
            }

            if (line.StartsWith("{{trans-top", StringComparison.OrdinalIgnoreCase))
            {
                current = new Table(pos, []);
                tables.Add(current);
            }
            else if (line.StartsWith("{{trans-bottom", StringComparison.OrdinalIgnoreCase))
            {
                current = null;
            }
            else if (current is not null && line.StartsWith("* Turkish:", StringComparison.Ordinal))
            {
                foreach (Match m in TurkishTranslationRegex().Matches(line))
                {
                    var item = CleanItem(m.Groups[1].Value, Languages.Turkish);
                    if (item is not null) current.Items.Add(item);
                }
            }
        }
    }

    /// <summary>Önce her kelime türünün 1. anlamı, sonra 2. anlamı…; her tablodan önce ilk karşılık alınır.</summary>
    private static List<string> PickFromTables(List<Table> tables)
    {
        var withItems = tables.Where(t => t.Items.Count > 0).ToList();
        var byPos = withItems.GroupBy(t => t.PartOfSpeech).Select(g => g.ToList()).ToList();
        var ordered = new List<Table>();
        for (var rank = 0; byPos.Any(g => rank < g.Count); rank++)
            ordered.AddRange(byPos.Where(g => rank < g.Count).Select(g => g[rank]));

        var result = new List<string>();
        for (var i = 0; result.Count < MaxTranslations && ordered.Any(t => i < t.Items.Count); i++)
            foreach (var t in ordered.Where(t => i < t.Items.Count))
            {
                AddDistinct(result, t.Items[i]);
                if (result.Count == MaxTranslations) break;
            }
        return result;
    }

    private static string? SubpageTarget(string line)
    {
        var m = Regex.Match(line, @"\{\{see translation subpage\|([^|}]+)", RegexOptions.IgnoreCase);
        return m.Success ? m.Groups[1].Value.Trim() : null;
    }

    // ---------------- TR → EN ----------------

    /// <summary>İlk tanımdan en çok 3, sonraki her tanımdan 1 karşılık alınır.</summary>
    public static List<string> TurkishToEnglish(string page)
    {
        var result = new List<string>();
        var first = true;
        foreach (var raw in Lines(Section(page, "Turkish")))
        {
            if (!raw.StartsWith("# ", StringComparison.Ordinal)) continue;   // "#:" örnek, "#*" alıntı satırıdır
            if (InflectionRegex().IsMatch(raw)) continue;                   // "… of|tr|…" çekim/biçim satırları

            var links = LinksOf(raw);
            var added = 0;
            foreach (var link in links)
            {
                var item = CleanItem(link, Languages.English);
                if (item is null || result.Contains(item)) continue;
                result.Add(item);
                if (++added == (first ? 3 : 1) || result.Count == MaxTranslations) break;
            }
            if (links.Count > 0) first = false;
            if (result.Count == MaxTranslations) break;
        }
        return result;
    }

    private static List<string> LinksOf(string line)
    {
        // {{l|en|book}} → [[book]]; geri kalan şablonlar ({{lb|tr|anatomy}} gibi etiketler) atılır.
        var text = LinkTemplateRegex().Replace(line, "[[$1]]");
        string previous;
        do { previous = text; text = TemplateRegex().Replace(text, ""); } while (text != previous);

        // "Between [[hot]] and [[cold]]; [[warm]], [[tepid]]": açıklama cümlesindeki bağlantılar karşılık değildir.
        // Yalnızca bağlantılardan oluşan bölümler (warm, tepid) öne alınır, açıklamadakiler sona kalır.
        var segments = text.TrimStart('#', ' ').Split(';');
        var ordered = segments.Where(IsLinkList).Concat(segments.Where(s => !IsLinkList(s)));

        var links = new List<string>();
        foreach (var segment in ordered)
            foreach (Match m in WikiLinkRegex().Matches(segment))
            {
                var target = m.Groups[1].Value;
                if (target.Contains(':')) continue;                          // w:, Category: vb.
                links.Add(m.Groups[2].Success ? m.Groups[2].Value : target.Split('#')[0]);
            }
        return links;
    }

    /// <summary>Bağlantılar çıkarılınca geriye yalnızca noktalama kalan bölüm: "[[warm]], [[tepid]]".</summary>
    private static bool IsLinkList(string segment) =>
        WikiLinkRegex().IsMatch(segment) &&
        WikiLinkRegex().Replace(segment, "").All(c => char.IsWhiteSpace(c) || char.IsPunctuation(c));

    // ---------------- ortak ----------------

    private static string? CleanItem(string raw, string lang)
    {
        var text = raw.Replace("[[", "").Replace("]]", "").Trim();
        if (text.Length is 0 or > 40) return null;
        if (text.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length > MaxWordsPerTranslation) return null;
        return WordText.ToLower(text, lang);
    }

    private static void AddDistinct(List<string> list, string item)
    {
        if (!list.Contains(item)) list.Add(item);
    }

    /// <summary>"==Dil==" ile başlayan bölüm (bir sonraki dil başlığına kadar).</summary>
    internal static string Section(string page, string language)
    {
        var lines = Lines(page);
        var start = Array.FindIndex(lines, l => l.Trim() == $"=={language}==");
        if (start < 0) return "";
        var end = Array.FindIndex(lines, start + 1, l => LanguageHeadingRegex().IsMatch(l.Trim()));
        return string.Join('\n', lines[(start + 1)..(end < 0 ? lines.Length : end)]);
    }

    /// <summary>Verilen başlığın altı (aynı ya da daha üst düzey bir başlığa kadar).</summary>
    private static string SubSection(string text, string heading)
    {
        var lines = Lines(text);
        for (var i = 0; i < lines.Length; i++)
        {
            var m = HeadingRegex().Match(lines[i].Trim());
            if (!m.Success || !m.Groups[2].Value.Trim().Equals(heading, StringComparison.OrdinalIgnoreCase)) continue;
            var level = m.Groups[1].Value.Length;
            var end = Array.FindIndex(lines, i + 1, l =>
            {
                var h = HeadingRegex().Match(l.Trim());
                return h.Success && h.Groups[1].Value.Length <= level;
            });
            return string.Join('\n', lines[(i + 1)..(end < 0 ? lines.Length : end)]);
        }
        return "";
    }

    private static string[] Lines(string text) => text.Replace("\r", "").Split('\n');

    [GeneratedRegex(@"^(=+)\s*([^=]+?)\s*=+$")]
    private static partial Regex HeadingRegex();

    [GeneratedRegex(@"^==[^=].*==$")]
    private static partial Regex LanguageHeadingRegex();

    /// <summary>{{t|tr|…}}, {{t+|tr|…}}, {{tt|tr|…}}, {{tt+|tr|…}}, {{t-check|tr|…}} …; Osmanlıca (ota) dahil edilmez.</summary>
    [GeneratedRegex(@"\{\{tt?(?:\+|-)?(?:check)?\|tr\|([^|}]+)")]
    private static partial Regex TurkishTranslationRegex();

    [GeneratedRegex(@"\{\{l\|en\|([^|}]+)[^}]*\}\}")]
    private static partial Regex LinkTemplateRegex();

    [GeneratedRegex(@"\{\{[^{}]*\}\}")]
    private static partial Regex TemplateRegex();

    [GeneratedRegex(@"\[\[([^\]|]+)(?:\|([^\]]+))?\]\]")]
    private static partial Regex WikiLinkRegex();

    [GeneratedRegex(@"\{\{[^}|]*of\|tr\|")]
    private static partial Regex InflectionRegex();
}
