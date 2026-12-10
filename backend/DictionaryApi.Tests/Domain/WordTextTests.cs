using DictionaryApi.Domain;

namespace DictionaryApi.Tests.Domain;

public class WordTextTests
{
    [Theory]
    [InlineData("  Bank ", "en", "bank")]
    [InlineData("IRON", "en", "iron")]          // Türkçe kültürde "ıron" olurdu
    [InlineData("take   off", "en", "take off")]
    [InlineData("IŞIK", "tr", "ışık")]
    [InlineData("İstanbul", "tr", "istanbul")]
    [InlineData("KIRMIZI", "tr", "kırmızı")]
    public void Normalize_UsesLanguageRules(string input, string lang, string expected) =>
        Assert.Equal(expected, WordText.Normalize(input, lang));

    [Theory]
    [InlineData(null, false)]
    [InlineData("   ", false)]
    [InlineData("bank", true)]
    public void IsValid_RejectsEmpty(string? text, bool expected) => Assert.Equal(expected, WordText.IsValid(text));

    [Fact]
    public void IsValid_RejectsTooLong()
    {
        Assert.True(WordText.IsValid(new string('a', WordText.MaxLength)));
        Assert.False(WordText.IsValid(new string('a', WordText.MaxLength + 1)));
    }

    [Theory]
    [InlineData("en", "tr", true)]
    [InlineData("tr", "en", true)]
    [InlineData("en", "en", false)]
    [InlineData("en", "de", false)]
    [InlineData(null, "tr", false)]
    public void Languages_IsValidPair(string? from, string? to, bool expected) =>
        Assert.Equal(expected, Languages.IsValidPair(from, to));
}
