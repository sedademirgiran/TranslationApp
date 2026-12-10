using DictionaryApi.Application.Abstractions;
using DictionaryApi.Application.Common;
using DictionaryApi.Application.Dtos;
using DictionaryApi.Domain;
using DictionaryApi.Domain.Entities;
using Microsoft.Extensions.Logging;

namespace DictionaryApi.Application.Services;

public interface IWordLookupService
{
    /// <param name="recordHistory">Kullanıcı kelimeye baktıysa true; günün kelimesi kartı gibi arka plan yüklemelerinde false.</param>
    Task<ServiceResult<WordDetailDto>> LookupAsync(string? text, string from, string to, bool recordHistory, CancellationToken ct = default);
}

/// <summary>
/// Kelime arama akışı:
/// doğrula → normalize et → önbelleğe bak → (yoksa/eskiyse) harici servisleri paralel çağır →
/// birleştir → önbelleğe yaz → geçmişe ekle.
/// </summary>
public sealed class WordLookupService(
    IWordCacheRepository cache,
    INotebookRepository notebook,
    ISearchHistoryRepository history,
    IDictionaryClient dictionary,
    ITranslationClient translator,
    IPronunciationAudioClient audio,
    TimeProvider clock,
    ILogger<WordLookupService> logger) : IWordLookupService
{
    public async Task<ServiceResult<WordDetailDto>> LookupAsync(
        string? text, string from, string to, bool recordHistory, CancellationToken ct = default)
    {
        if (!WordText.IsValid(text))
            return ServiceResult<WordDetailDto>.Fail(ResultStatus.Invalid, "Geçersiz arama",
                $"Arama metni boş olamaz ve en çok {WordText.MaxLength} karakter olabilir.");

        if (!Languages.IsValidPair(from, to))
            return ServiceResult<WordDetailDto>.Fail(ResultStatus.Invalid, "Geçersiz dil",
                "Dil yönü en→tr veya tr→en olmalıdır.");

        var word = WordText.Normalize(text!, from);
        var now = clock.GetUtcNow().UtcDateTime;
        var cached = await cache.FindAsync(word, from, to, ct);

        WordDetailDto detail;
        var fromCache = false;
        var isStale = false;
        var cachedDetail = cached is null ? null : WordDetailSerializer.Deserialize(cached.ResponseJson);

        if (cachedDetail is not null && CachePolicy.IsFresh(cached!.CachedAt, now) && !HasRetiredAudio(cachedDetail))
        {
            detail = cachedDetail;
            fromCache = true;
        }
        else
        {
            try
            {
                var fetched = await FetchAsync(word, from, to, ct);
                if (fetched is null)
                    return ServiceResult<WordDetailDto>.Fail(ResultStatus.NotFound, "Kelime bulunamadı");

                detail = fetched;
                await cache.UpsertAsync(word, from, to, WordDetailSerializer.Serialize(detail), now, ct);
            }
            catch (ExternalServiceException ex)
            {
                logger.LogWarning(ex, "Harici servis hatası: {Word}", word);

                // Servise ulaşılamazsa eski önbellek kaydı varsa onu göster.
                if (cached is null)
                    return ex.IsBusy
                        ? ServiceResult<WordDetailDto>.Fail(ResultStatus.Unavailable, "Servis şu an yoğun",
                            "Sözlük servisi kısa sürede çok fazla istek aldı. Biraz bekleyip tekrar deneyin.")
                        : ServiceResult<WordDetailDto>.Fail(ResultStatus.Unavailable, "Servise ulaşılamadı",
                            "Sözlük veya çeviri servisine şu an ulaşılamıyor. İnternet bağlantısını kontrol edip tekrar deneyin.");

                detail = cachedDetail!;
                if (HasRetiredAudio(detail)) detail.AudioUrl = null;
                fromCache = true;
                isStale = true;
            }
        }

        detail.FromCache = fromCache;
        detail.IsStale = isStale;
        detail.SavedEntryId = await notebook.FindIdAsync(word, from, ct);

        if (recordHistory)
            await history.AddAsync(new SearchHistoryEntry
            {
                Query = word,
                FromLang = from,
                ToLang = to,
                SearchedAt = now,
                Translation = detail.Translations.FirstOrDefault(),
            }, ct);

        return ServiceResult<WordDetailDto>.Success(detail);
    }

    /// <summary>
    /// Free Dictionary'nin ses adresleri (api.dictionaryapi.dev/media) artık 403/404 döndürüyor; bu adresi taşıyan
    /// eski önbellek kayıtları yenilenir ve telaffuz Wikimedia Commons kaydına geçer.
    /// </summary>
    public static bool HasRetiredAudio(WordDetailDto detail) =>
        detail.AudioUrl?.Contains("dictionaryapi.dev/media", StringComparison.OrdinalIgnoreCase) == true;

    /// <summary>İngilizce kelimede sözlük, çeviri ve telaffuz kaydı paralel çağrılır; Türkçede yalnızca çeviri.</summary>
    private async Task<WordDetailDto?> FetchAsync(string word, string from, string to, CancellationToken ct)
    {
        var translationTask = translator.TranslateAsync(word, from, to, ct);
        var dictionaryTask = from == Languages.English
            ? dictionary.GetEntryAsync(word, ct)
            : Task.FromResult<DictionaryResult?>(null);
        var audioTask = from == Languages.English
            ? audio.GetAudioUrlAsync(word, ct)
            : Task.FromResult<string?>(null);
        await Task.WhenAll(translationTask, dictionaryTask, audioTask);

        IReadOnlyList<string> translations = translationTask.Result;
        var entry = dictionaryTask.Result;

        // Kelimenin kendi karşılığı yoksa (ya da yalnızca çevrilmemiş hali geldiyse: alter → "alter")
        // eş anlamlılarından biri çevrilir (glum → despondent → umutsuz).
        if (entry is not null && translations.All(t => t == word))
        {
            var viaSynonym = await TranslateViaSynonymsAsync(entry.Meanings, from, to, ct);
            if (viaSynonym.Count > 0) translations = viaSynonym;
        }

        // Sözlükte yok ve tek "karşılık" kelimenin kendisiyse kelime bulunamadı sayılır.
        if (entry is null && !translations.Any(t => t != word)) return null;

        return new WordDetailDto
        {
            Word = entry is null ? word : WordText.ToLower(entry.Word, from),
            FromLang = from,
            ToLang = to,
            Phonetic = entry?.Phonetic,
            // Kayıt yoksa uygulama cihazın metin okuma motorunu kullanır.
            AudioUrl = entry is null ? null : audioTask.Result,
            Translations = [.. translations],
            Meanings = entry?.Meanings ?? [],
        };
    }

    public const int MaxSynonymAttempts = 2;
    public const int MaxSynonymTranslations = 3;

    private async Task<IReadOnlyList<string>> TranslateViaSynonymsAsync(
        List<MeaningDto> meanings, string from, string to, CancellationToken ct)
    {
        foreach (var synonym in SynonymCandidates(meanings).Take(MaxSynonymAttempts))
        {
            try
            {
                var result = await translator.TranslateAsync(synonym, from, to, ct);
                if (result.Count > 0) return result.Take(MaxSynonymTranslations).ToList();
            }
            catch (ExternalServiceException ex)
            {
                logger.LogWarning(ex, "Eş anlamlı üzerinden çeviri yapılamadı: {Synonym}", synonym);
                break;
            }
        }
        return [];
    }

    /// <summary>
    /// Tek kelimelik eş anlamlılar; yoksa "Despondent; moody; sullen" gibi yalnızca kelimelerden oluşan kısa tanımlar.
    /// </summary>
    public static IEnumerable<string> SynonymCandidates(IEnumerable<MeaningDto> meanings)
    {
        var list = meanings.ToList();
        var fromSynonyms = list.SelectMany(m => m.Synonyms);
        var fromDefinitions = list.SelectMany(m => m.Definitions)
            .Select(d => d.Definition.TrimEnd('.').Split(';', StringSplitOptions.TrimEntries))
            .Where(parts => parts.Length > 1)
            .SelectMany(parts => parts);

        return fromSynonyms.Concat(fromDefinitions)
            .Select(w => w.Trim().ToLowerInvariant())
            .Where(w => w.Length > 1 && w.All(char.IsLetter))
            .Distinct();
    }
}
