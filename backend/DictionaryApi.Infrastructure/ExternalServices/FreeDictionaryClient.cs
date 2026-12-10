using System.Net;
using System.Net.Http.Json;
using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Dtos;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// https://dictionaryapi.dev istemcisi. Yanıt birden çok kayıt (entry) içerebilir;
/// anlamlar kelime türüne göre birleştirilir.
/// </summary>
public sealed class FreeDictionaryClient(HttpClient http) : IDictionaryClient
{
    private const string ServiceName = "Free Dictionary";
    private const int MaxDefinitionsPerPart = 5;
    private const int MaxRelatedWords = 6;
    private const int EnoughRelatedWords = 3;
    private const int MaxGeneralRelatedWords = 4;

    public async Task<DictionaryResult?> GetEntryAsync(string word, CancellationToken ct = default)
    {
        List<FdEntry>? entries;
        try
        {
            using var response = await http.GetAsync(Uri.EscapeDataString(word), ct);
            if (response.StatusCode == HttpStatusCode.NotFound) return null;
            if (response.StatusCode == HttpStatusCode.TooManyRequests)
                throw new ExternalServiceException(ServiceName, "istek sınırı doldu", isBusy: true);
            if (!response.IsSuccessStatusCode)
                throw new ExternalServiceException(ServiceName, $"HTTP {(int)response.StatusCode}");
            entries = await response.Content.ReadFromJsonAsync<List<FdEntry>>(ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or System.Text.Json.JsonException
                                   && !ct.IsCancellationRequested)
        {
            throw new ExternalServiceException(ServiceName, "servise ulaşılamadı", ex);
        }

        return Map(entries ?? [], word);
    }

    /// <summary>Ham yanıtı uygulamanın modeline çevirir. Testlerde örnek JSON ile doğrudan çağrılır.</summary>
    public static DictionaryResult? Map(List<FdEntry> entries, string word)
    {
        if (entries.Count == 0) return null;
        return new DictionaryResult(
            Word: entries[0].Word ?? word,
            Phonetic: PickPhonetic(entries),
            AudioUrl: PickAudio(entries),
            Meanings: MergeMeanings(entries));
    }

    private static string? PickPhonetic(List<FdEntry> entries) =>
        entries.Select(e => e.Phonetic)
            .Concat(entries.SelectMany(e => e.Phonetics ?? []).Select(p => p.Text))
            .FirstOrDefault(t => !string.IsNullOrWhiteSpace(t));

    private static string? PickAudio(List<FdEntry> entries)
    {
        var audios = entries.SelectMany(e => e.Phonetics ?? [])
            .Select(p => p.Audio)
            .Where(a => !string.IsNullOrWhiteSpace(a))
            .Select(a => a!.StartsWith("//") ? "https:" + a : a!)
            .ToList();
        // Amerikan telaffuzu varsa onu tercih et.
        return audios.FirstOrDefault(a => a.EndsWith("-us.mp3")) ?? audios.FirstOrDefault();
    }

    private static List<MeaningDto> MergeMeanings(List<FdEntry> entries)
    {
        var result = new List<MeaningDto>();
        foreach (var group in entries.SelectMany(e => e.Meanings ?? [])
                     .Where(m => !string.IsNullOrWhiteSpace(m.PartOfSpeech))
                     .GroupBy(m => m.PartOfSpeech!))
        {
            var defs = group.SelectMany(m => m.Definitions ?? [])
                .Where(d => !string.IsNullOrWhiteSpace(d.Definition))
                .ToList();

            // Kaynaktaki sıra korunur: Wiktionary ana (en yaygın) anlamı önce verir.
            var chosen = defs.Take(MaxDefinitionsPerPart).ToList();

            result.Add(new MeaningDto
            {
                PartOfSpeech = group.Key,
                Definitions = chosen
                    .Select(d => new DefinitionDto
                    {
                        Definition = d.Definition!.Trim(),
                        Example = string.IsNullOrWhiteSpace(d.Example) ? null : d.Example.Trim(),
                    })
                    .ToList(),
                Synonyms = Related(chosen.Select(d => d.Synonyms), group.SelectMany(m => m.Synonyms ?? [])),
                Antonyms = Related(chosen.Select(d => d.Antonyms), group.SelectMany(m => m.Antonyms ?? [])),
            });
        }
        return result;
    }

    /// <summary>
    /// Eş/zıt anlamlılar. Tanım düzeyindekiler anlama özgüdür; gösterilen tanımlar sırayla gezilir
    /// ve yeterince (3) kelime toplanınca durulur, böylece ana anlamlar öne çıkar ve seyrek anlamların
    /// eş anlamlıları (ör. book "to travel very fast" → "bomb, hurtle") gelmez. Kelime türü düzeyindeki
    /// liste bütün anlamların karışımıdır (ör. "fast" → "slutty", "beautiful" → "bloody");
    /// yalnızca tanımlarda hiç yoksa ve liste kısaysa (tek anlamlı kelimeler) kullanılır.
    /// </summary>
    public static List<string> Related(IEnumerable<List<string>?> perDefinition, IEnumerable<string> perPartOfSpeech)
    {
        var result = new List<string>();
        foreach (var list in perDefinition)
        {
            foreach (var word in (list ?? []).Where(IsUsable).Select(w => w.Trim()))
            {
                if (result.Count == MaxRelatedWords) break;
                if (!result.Contains(word, StringComparer.OrdinalIgnoreCase)) result.Add(word);
            }
            if (result.Count >= EnoughRelatedWords) break;
        }
        if (result.Count > 0) return result;

        var general = perPartOfSpeech.Where(IsUsable).Select(w => w.Trim())
            .Distinct(StringComparer.OrdinalIgnoreCase).ToList();
        return general.Count <= MaxGeneralRelatedWords ? general : [];
    }

    /// <summary>Boş, notlu ("spunk (obsolete)") ya da uzun kelime öbeği olan girdiler elenir.</summary>
    private static bool IsUsable(string? word) =>
        !string.IsNullOrWhiteSpace(word) && !word.Contains('(') &&
        word.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length <= 3;

    // ---- Free Dictionary JSON yapısı ----
    public sealed class FdEntry
    {
        public string? Word { get; set; }
        public string? Phonetic { get; set; }
        public List<FdPhonetic>? Phonetics { get; set; }
        public List<FdMeaning>? Meanings { get; set; }
    }

    public sealed class FdPhonetic
    {
        public string? Text { get; set; }
        public string? Audio { get; set; }
    }

    public sealed class FdMeaning
    {
        public string? PartOfSpeech { get; set; }
        public List<FdDefinition>? Definitions { get; set; }
        public List<string>? Synonyms { get; set; }
        public List<string>? Antonyms { get; set; }
    }

    public sealed class FdDefinition
    {
        public string? Definition { get; set; }
        public string? Example { get; set; }
        public List<string>? Synonyms { get; set; }
        public List<string>? Antonyms { get; set; }
    }
}
