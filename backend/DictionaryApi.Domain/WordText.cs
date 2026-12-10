using System.Globalization;
using System.Text.RegularExpressions;

namespace DictionaryApi.Domain;

/// <summary>
/// Arama metni kuralları. Önbellek, geçmiş ve defter aynı kelimeyi aynı biçimde saklar.
/// Türkçe I/ı tuzağına dikkat: Türkçe kültürde "IRON".ToLower() → "ıron" olur;
/// bu yüzden İngilizce metin kültürden bağımsız, Türkçe metin tr-TR kurallarıyla küçültülür.
/// </summary>
public static partial class WordText
{
    public const int MaxLength = 50;

    private static readonly CultureInfo TurkishCulture = CultureInfo.GetCultureInfo("tr-TR");

    public static bool IsValid(string? text) =>
        !string.IsNullOrWhiteSpace(text) && text.Trim().Length <= MaxLength;

    /// <summary>Baştaki/sondaki boşlukları atar, iç boşlukları teke indirir, dile uygun küçük harfe çevirir.</summary>
    public static string Normalize(string text, string lang) =>
        ToLower(MultipleSpaces().Replace(text.Trim(), " "), lang);

    public static string ToLower(string text, string lang) =>
        lang == Languages.Turkish ? text.ToLower(TurkishCulture) : text.ToLowerInvariant();

    [GeneratedRegex(@"\s+")]
    private static partial Regex MultipleSpaces();
}
