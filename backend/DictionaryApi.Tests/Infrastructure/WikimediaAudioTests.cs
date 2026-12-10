using DictionaryApi.Infrastructure.ExternalServices;

namespace DictionaryApi.Tests.Infrastructure;

public class WikimediaAudioTests
{
    [Fact]
    public void Book_PrefersAmericanRecording_IgnoresOtherLanguages()
    {
        // Sayfada en-us-book.ogg, En-uk-book.ogg ve Fransızca bölümünde LL-Q150 (fra)…wav kayıtları var.
        Assert.Equal("en-us-book.ogg", WikimediaAudio.FindEnglishAudio(Samples.Read("wiktionary-book.txt")));
    }

    [Fact]
    public void Pretty_TemplateWithExtraParameters()
    {
        // {{audio|en|en-us-pretty.ogg|a=US,T-flapping|IPA=[ˈpɹɪɾ.i]}}
        Assert.Equal("en-us-pretty.ogg", WikimediaAudio.FindEnglishAudio(Samples.Read("wiktionary-pretty.txt")));
    }

    [Fact]
    public void TurkishWord_NoEnglishRecording()
    {
        // "büyük" sayfasında yalnızca Türkçe kayıtlar var.
        Assert.Null(WikimediaAudio.FindEnglishAudio(Samples.Read("wiktionary-buyuk.txt")));
    }

    [Fact]
    public void Mp3Url_UsesCommonsHashFolder_AndMp3Transcode()
    {
        // Commons'ta ilk harf büyüktür; klasör MD5("En-us-book.ogg") = 3d… (adres elle doğrulandı: HTTP 200, audio/mpeg).
        Assert.Equal(
            "https://upload.wikimedia.org/wikipedia/commons/transcoded/3/3d/En-us-book.ogg/En-us-book.ogg.mp3",
            WikimediaAudio.Mp3Url("en-us-book.ogg"));
    }

    [Fact]
    public void Mp3Url_Mp3File_UsesOriginal_SpacesBecomeUnderscores()
    {
        var url = WikimediaAudio.Mp3Url("LL-Q1860 (eng)-Test-word.mp3");
        Assert.StartsWith("https://upload.wikimedia.org/wikipedia/commons/", url);
        Assert.DoesNotContain("transcoded", url);
        Assert.EndsWith("/LL-Q1860_%28eng%29-Test-word.mp3", url);
    }
}
