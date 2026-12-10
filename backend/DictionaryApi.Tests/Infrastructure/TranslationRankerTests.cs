using DictionaryApi.Infrastructure.ExternalServices;

namespace DictionaryApi.Tests.Infrastructure;

public class TranslationRankerTests
{
    [Fact]
    public void Bank_PrefersCommonMeaningOverPrimaryTranslation()
    {
        // MyMemory'nin ana çevirisi "Sedde", ama "banka" iki kaynakta geçiyor.
        var response = MyMemoryResponse.Parse(Samples.Read("mymemory-bank-en-tr.json"));

        var result = TranslationRanker.Rank("bank", "tr", response);

        Assert.Equal("banka", result[0]);
        Assert.Contains("sedde", result);
    }

    [Fact]
    public void Kitap_RemovesUntranslatedSourceWord()
    {
        var response = MyMemoryResponse.Parse(Samples.Read("mymemory-kitap-tr-en.json"));

        var result = TranslationRanker.Rank("kitap", "en", response);

        Assert.Equal(["books", "book"], result);
    }

    [Fact]
    public void Isik_MergesCaseVariants()
    {
        var response = MyMemoryResponse.Parse(Samples.Read("mymemory-isik-tr-en.json"));

        var result = TranslationRanker.Rank("ışık", "en", response);

        Assert.Equal("light", result[0]);
        Assert.Single(result, r => r == "light");
    }

    [Fact]
    public void SourceWordStays_WhenItIsTheOnlyCandidate()
    {
        var response = new MyMemoryResponse("Internet", [new("internet", 1)], false);

        Assert.Equal(["internet"], TranslationRanker.Rank("internet", "tr", response));
    }

    [Fact]
    public void ReturnsAtMostFive()
    {
        var matches = Enumerable.Range(1, 10).Select(i => new MyMemoryMatch($"word{(char)('a' + i)}", 1)).ToList();

        Assert.Equal(TranslationRanker.MaxTranslations, TranslationRanker.Rank("x", "tr", new(null, matches, false)).Count);
    }

    [Theory]
    [InlineData("It&#39;s", "it's")]
    [InlineData("Banka.", "banka")]
    [InlineData("   ", null)]
    public void Clean_NormalizesCandidates(string input, string? expected) =>
        Assert.Equal(expected, TranslationRanker.Clean(input, "en"));

    [Fact]
    public void DropsSentenceFragments()
    {
        var response = new MyMemoryResponse("sayısız", [new("sayısız", 1), new("isyanlar sayılamıyordu bile", 1), new("çok sayıda", 0.9)], false);

        Assert.Equal(["sayısız", "çok sayıda"], TranslationRanker.Rank("numerous", "tr", response));
    }

    [Fact]
    public void MultiWordSource_AllowsOneExtraWord()
    {
        var response = new MyMemoryResponse("havalanmak", [new("yerden havalanmak", 1), new("uçağın yerden havalanması işlemi", 1)], false);

        Assert.Equal(["yerden havalanmak", "havalanmak"], TranslationRanker.Rank("take off", "tr", response));
    }

    [Fact]
    public void DropsBrokenMemoryEntries()
    {
        // Gerçek MyMemory yanıtlarındaki bozuk kayıtlar: rakamlı, simgeli, olumsuzlaştırılmış.
        var response = new MyMemoryResponse("büyük", [new("büyük", 1), new("büyük değil.", 0.99), new("VAST 12", 0.9), new("++", 0.9), new("iri", 0.99)], false);

        Assert.Equal(["büyük", "iri"], TranslationRanker.Rank("big", "tr", response));
    }

    [Theory]
    [InlineData("dağ kırlangıcı", "swift", "tr", true)]
    [InlineData("rock'n'roll", "rock", "en", true)]
    [InlineData("vast 12", "vast", "tr", false)]
    [InlineData("büyük değil", "big", "tr", false)]
    [InlineData("hiç değil", "not at all", "tr", true)]
    [InlineData("na", "ability", "tr", false)]
    [InlineData("sonsuzundefined trust", "ultimate", "tr", false)]
    public void IsPlausible(string candidate, string source, string lang, bool expected) =>
        Assert.Equal(expected, TranslationRanker.IsPlausible(candidate, source, lang));

    [Fact]
    public void InflectedFormsFallBehindDictionaryForms()
    {
        // Gerçek MyMemory yanıtı (affect): en yüksek puanlı kayıt cümleden kopmuş "hayatlarını".
        var response = new MyMemoryResponse("hayatlarını", [new("hayatlarını", 1), new("hayatlarını", 1), new("etkilemek", 1)], false);

        Assert.Equal("etkilemek", TranslationRanker.Rank("affect", "tr", response)[0]);
    }

    [Theory]
    [InlineData("vardır", true)]
    [InlineData("sürdüler", true)]
    [InlineData("kaçamazlar", true)]
    [InlineData("hayatlarını", true)]
    [InlineData("hedeflerinize", true)]
    [InlineData("müdür", false)]
    [InlineData("kadir", false)]
    [InlineData("etkilemek", false)]
    [InlineData("çok önemli", false)]
    public void Weight_InflectedTurkish(string candidate, bool inflected) =>
        Assert.Equal(inflected ? TranslationRanker.InflectedWeight : 1, TranslationRanker.Weight(candidate, "tr"));

    [Fact]
    public void Parse_ReadsQuotaFlag() =>
        Assert.True(MyMemoryResponse.Parse("""{"quotaFinished":true,"matches":[]}""").QuotaFinished);
}
