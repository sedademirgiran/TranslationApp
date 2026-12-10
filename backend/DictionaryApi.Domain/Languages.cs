namespace DictionaryApi.Domain;

/// <summary>Uygulamanın desteklediği diller.</summary>
public static class Languages
{
    public const string English = "en";
    public const string Turkish = "tr";

    public static bool IsSupported(string? lang) => lang is English or Turkish;

    /// <summary>Geçerli çeviri yönü: en→tr veya tr→en.</summary>
    public static bool IsValidPair(string? from, string? to) => IsSupported(from) && IsSupported(to) && from != to;
}
