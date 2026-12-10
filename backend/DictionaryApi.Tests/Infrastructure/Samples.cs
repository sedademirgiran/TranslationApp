namespace DictionaryApi.Tests.Infrastructure;

/// <summary>Samples/ altındaki gerçek API yanıtları (test çıktısına kopyalanır).</summary>
internal static class Samples
{
    public static string Read(string name) => File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "Samples", name));
}
