using DictionaryApi.Application.Dtos;

namespace DictionaryApi.Application.Abstractions;

/// <summary>İngilizce sözlük verisi: tanım, IPA, ses, örnek, eş/zıt anlam.</summary>
public interface IDictionaryClient
{
    /// <summary>Kelime bulunamazsa null döner. Servise ulaşılamazsa <see cref="ExternalServiceException"/> fırlatır.</summary>
    Task<DictionaryResult?> GetEntryAsync(string word, CancellationToken ct = default);
}

/// <summary>Kelime çevirisi.</summary>
public interface ITranslationClient
{
    /// <summary>Karşılıkları en olası olan başta döndürür. Servise ulaşılamazsa <see cref="ExternalServiceException"/> fırlatır.</summary>
    Task<IReadOnlyList<string>> TranslateAsync(string text, string from, string to, CancellationToken ct = default);
}

/// <summary>Kelimenin insan sesiyle kaydedilmiş telaffuzu (Wiktionary / Wikimedia Commons).</summary>
public interface IPronunciationAudioClient
{
    /// <summary>Çalınabilir MP3 adresi; kayıt yoksa ya da servise ulaşılamazsa null (telaffuz isteğe bağlıdır).</summary>
    Task<string?> GetAudioUrlAsync(string word, CancellationToken ct = default);
}

public record DictionaryResult(string Word, string? Phonetic, string? AudioUrl, List<MeaningDto> Meanings);

/// <summary>Harici servise ulaşılamadı (ağ hatası, zaman aşımı, kota doldu).</summary>
public class ExternalServiceException(string service, string message, Exception? inner = null, bool isBusy = false)
    : Exception($"{service}: {message}", inner)
{
    public string Service { get; } = service;

    /// <summary>Servis çalışıyor ama istek sınırı doldu (HTTP 429 ya da günlük limit).</summary>
    public bool IsBusy { get; } = isBusy;
}
