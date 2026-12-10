using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace DictionaryApi.Infrastructure.ExternalServices;

/// <summary>
/// Wiktionary sayfasındaki İngilizce telaffuz kaydını bulur ve Wikimedia Commons'taki MP3 adresine çevirir.
/// Sayfalarda kayıt <c>{{audio|en|en-us-book.ogg|a=US}}</c> biçiminde yazılır; dosya Commons'ta durur.
/// Commons, .ogg/.wav kayıtları tarayıcı ve telefonların çalabildiği MP3'e dönüştürüp yayınlar.
/// </summary>
public static partial class WikimediaAudio
{
    private const string CommonsUpload = "https://upload.wikimedia.org/wikipedia/commons/";

    /// <summary>İngilizce bölümdeki kayıt dosyası; Amerikan, sonra İngiliz telaffuzu tercih edilir. Yoksa null.</summary>
    public static string? FindEnglishAudio(string page)
    {
        var start = page.IndexOf("==English==", StringComparison.Ordinal);
        if (start < 0) return null;
        var rest = page[(start + "==English==".Length)..];
        var next = LanguageHeader().Match(rest);
        var english = next.Success ? rest[..next.Index] : rest;

        var files = AudioTemplate().Matches(english)
            .Select(m => m.Groups[1].Value.Trim())
            .Where(f => f.Length > 0)
            .ToList();
        return files.FirstOrDefault(f => f.StartsWith("en-us-", StringComparison.OrdinalIgnoreCase))
               ?? files.FirstOrDefault(f => f.StartsWith("en-uk-", StringComparison.OrdinalIgnoreCase))
               ?? files.FirstOrDefault();
    }

    /// <summary>
    /// Commons dosya adresi. Dosyalar adın MD5 özetinin ilk harflerine göre klasörlenir
    /// (<c>a/ab/Dosya.ogg</c>); MP3 olmayanlar için Commons'ın MP3 dönüşümü kullanılır.
    /// </summary>
    public static string Mp3Url(string fileName)
    {
        // Commons başlığı: boşluk yerine alt çizgi, ilk harf büyük.
        var name = fileName.Trim().Replace(' ', '_');
        name = char.ToUpperInvariant(name[0]) + name[1..];
        var hash = Convert.ToHexStringLower(MD5.HashData(Encoding.UTF8.GetBytes(name)));
        var dir = $"{hash[0]}/{hash[..2]}/";
        var escaped = Uri.EscapeDataString(name);
        return name.EndsWith(".mp3", StringComparison.OrdinalIgnoreCase)
            ? CommonsUpload + dir + escaped
            : CommonsUpload + "transcoded/" + dir + escaped + "/" + escaped + ".mp3";
    }

    [GeneratedRegex(@"\n==[^=]")]
    private static partial Regex LanguageHeader();

    [GeneratedRegex(@"\{\{audio\|en\|([^|}]+)")]
    private static partial Regex AudioTemplate();
}
