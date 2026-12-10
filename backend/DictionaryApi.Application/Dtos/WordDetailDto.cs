namespace DictionaryApi.Application.Dtos;

/// <summary>Kelime detayı: sözlük ve çeviri verisinin birleşimi.</summary>
public class WordDetailDto
{
    public required string Word { get; set; }
    public required string FromLang { get; set; }
    public required string ToLang { get; set; }

    /// <summary>IPA okunuşu, ör. "/bæŋk/". Bazı kelimelerde yoktur.</summary>
    public string? Phonetic { get; set; }

    /// <summary>Telaffuz ses dosyasının adresi (mp3). Bazı kelimelerde yoktur.</summary>
    public string? AudioUrl { get; set; }

    /// <summary>Hedef dildeki karşılıklar, en olası olan başta (en çok 5).</summary>
    public List<string> Translations { get; set; } = [];

    /// <summary>İngilizce anlamlar, kelime türüne göre gruplu. Türkçe aramalarda boştur.</summary>
    public List<MeaningDto> Meanings { get; set; } = [];

    // ---- İsteğe özgü alanlar (önbelleğe yazılmaz) ----

    /// <summary>Yanıt önbellekten mi geldi?</summary>
    public bool FromCache { get; set; }

    /// <summary>Önbellek kaydı 30 günden eski ve servise ulaşılamadığı için eski veri mi gösteriliyor?</summary>
    public bool IsStale { get; set; }

    /// <summary>Kelime deftere kayıtlıysa kaydın Id'si; değilse null.</summary>
    public int? SavedEntryId { get; set; }
}

public class MeaningDto
{
    public required string PartOfSpeech { get; set; }
    public List<DefinitionDto> Definitions { get; set; } = [];
    public List<string> Synonyms { get; set; } = [];
    public List<string> Antonyms { get; set; } = [];
}

public class DefinitionDto
{
    public required string Definition { get; set; }
    public string? Example { get; set; }
}
