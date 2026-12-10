using DictionaryApi.Infrastructure.ExternalServices;

namespace DictionaryApi.Tests.Infrastructure;

public class WiktionaryParserTests
{
    [Fact]
    public void Book_UsesTranslationSubpage_MainMeaningFirst()
    {
        var result = WiktionaryParser.EnglishToTurkish(
            Samples.Read("wiktionary-book.txt"), Samples.Read("wiktionary-book-translations.txt"));

        // MyMemory'nin ana çevirisi "rezervasyon" idi; Wiktionary'de ilk anlam "kitap".
        Assert.Equal("kitap", result[0]);
        Assert.Equal("yer ayırma", result[1]);          // fiilin ilk anlamı (to reserve) ikinci sırada
        Assert.InRange(result.Count, 2, WiktionaryParser.MaxTranslations);
    }

    [Fact]
    public void Book_MainSenseCovered()
    {
        var result = WiktionaryParser.EnglishToTurkishWithSense(
            Samples.Read("wiktionary-book.txt"), Samples.Read("wiktionary-book-translations.txt"));

        Assert.True(result.MainSenseCovered);
    }

    [Fact]
    public void Assist_MainSenseHasNoTurkish_OnlySportsSenseFound()
    {
        // "to help" tablosunda Türkçe yok; bulunan tek karşılık futboldaki "asist".
        var result = WiktionaryParser.EnglishToTurkishWithSense(Samples.Read("wiktionary-assist.txt"));

        Assert.False(result.MainSenseCovered);
        Assert.Equal(["asist"], result.Items);
    }

    [Fact]
    public void Book_WithoutSubpage_ReturnsNothing() =>
        Assert.Empty(WiktionaryParser.EnglishToTurkish(Samples.Read("wiktionary-book.txt")));

    [Fact]
    public void Pretty_TakesTurkishLinesOnly()
    {
        var result = WiktionaryParser.EnglishToTurkish(Samples.Read("wiktionary-pretty.txt"));

        Assert.Equal("güzel", result[0]);
        Assert.DoesNotContain(result, r => r.Any(c => c is >= '؀' and <= 'ۿ'));   // Osmanlıca (Arap harfli) alınmaz
    }

    [Fact]
    public void Ilik_LinksInExplanationComeAfterSynonymList()
    {
        // "# Between [[hot]] and [[cold]]; [[warm]], [[tepid]], [[mild]]."
        var result = WiktionaryParser.TurkishToEnglish(Samples.Read("wiktionary-ilik.txt"));

        Assert.Equal(["warm", "tepid", "mild"], result);
    }

    [Fact]
    public void Buyuk_FirstDefinitionGivesUpToThree()
    {
        var result = WiktionaryParser.TurkishToEnglish(Samples.Read("wiktionary-buyuk.txt"));

        Assert.Equal(["big", "grand", "large"], result.Take(3));
        Assert.Contains("old", result);
    }

    [Fact]
    public void Yuz_EachMeaningRepresented_TemplatesRemoved()
    {
        var result = WiktionaryParser.TurkishToEnglish(Samples.Read("wiktionary-yuz.txt"));

        Assert.Equal("hundred", result[0]);
        Assert.Contains("face", result);
        Assert.All(result, r => Assert.DoesNotContain("{", r));
        Assert.Equal(result.Count, result.Distinct().Count());
    }

    [Fact]
    public void MissingLanguageSection_ReturnsEmpty()
    {
        Assert.Empty(WiktionaryParser.TurkishToEnglish("==English==\n# [[test]]"));
        Assert.Empty(WiktionaryParser.EnglishToTurkish("==Turkish==\n* Turkish: {{t|tr|test}}"));
    }
}
