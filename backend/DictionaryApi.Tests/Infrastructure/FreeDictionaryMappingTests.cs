using System.Text.Json;
using DictionaryApi.Infrastructure.ExternalServices;

namespace DictionaryApi.Tests.Infrastructure;

public class FreeDictionaryMappingTests
{
    private static List<FreeDictionaryClient.FdEntry> Load(string name) =>
        JsonSerializer.Deserialize<List<FreeDictionaryClient.FdEntry>>(Samples.Read(name), JsonSerializerOptions.Web)!;

    [Fact]
    public void Bank_MergesEntriesByPartOfSpeech()
    {
        var result = FreeDictionaryClient.Map(Load("freedictionary-bank.json"), "bank")!;

        Assert.Equal("bank", result.Word);
        Assert.Equal("/bæŋk/", result.Phonetic);
        Assert.EndsWith("-us.mp3", result.AudioUrl);
        Assert.Equal(["noun", "verb"], result.Meanings.Select(m => m.PartOfSpeech).Order());
    }

    [Fact]
    public void LimitsDefinitions_KeepsSourceOrder()
    {
        var result = FreeDictionaryClient.Map(Load("freedictionary-book.json"), "book")!;

        var noun = result.Meanings.First(m => m.PartOfSpeech == "noun");
        Assert.Equal(5, noun.Definitions.Count);
        Assert.StartsWith("A collection of sheets of paper", noun.Definitions[0].Definition);   // ana anlam başta
    }

    [Fact]
    public void Book_SynonymsComeFromShownDefinitions()
    {
        var result = FreeDictionaryClient.Map(Load("freedictionary-book.json"), "book")!;

        var verb = result.Meanings.First(m => m.PartOfSpeech == "verb");
        Assert.Equal("reserve", verb.Synonyms[0]);
        // "to travel very fast" anlamının eş anlamlıları gösterilmez.
        Assert.DoesNotContain("bomb", verb.Synonyms);
        Assert.DoesNotContain("hurtle", verb.Synonyms);
        Assert.Contains("tome", result.Meanings.First(m => m.PartOfSpeech == "noun").Synonyms);
    }

    [Fact]
    public void Fast_MixedSenseListIsNotUsed()
    {
        var result = FreeDictionaryClient.Map(Load("freedictionary-fast.json"), "fast")!;

        var adjective = result.Meanings.First(m => m.PartOfSpeech == "adjective");
        Assert.DoesNotContain("slutty", adjective.Synonyms);
        Assert.Equal("firm", adjective.Synonyms[0]);                    // Wiktionary'deki ilk anlam: sıkıca sabit
        Assert.InRange(adjective.Synonyms.Count, 1, 6);
    }

    [Fact]
    public void Beautiful_LongGeneralListIsDropped_ShortOneKept()
    {
        var beautiful = FreeDictionaryClient.Map(Load("freedictionary-beautiful.json"), "beautiful")!;
        Assert.DoesNotContain("bloody", beautiful.Meanings.SelectMany(m => m.Synonyms));

        // resilient: tanımlarda eş anlamlı yok, genel liste kısa ve tek anlamlı → kullanılır.
        var resilient = FreeDictionaryClient.Map(Load("freedictionary-resilient.json"), "resilient")!;
        Assert.Equal(["bendable", "flexible", "strong"], resilient.Meanings[0].Synonyms);
    }

    [Fact]
    public void Related_SkipsAnnotatedEntries() =>
        Assert.Equal(["spark"], FreeDictionaryClient.Related([["spunk (obsolete)", "spark"]], []));

    [Fact]
    public void EmptyResponse_IsNotFound() => Assert.Null(FreeDictionaryClient.Map([], "xyz"));
}
