namespace DictionaryApi.Domain.Entities;

/// <summary>Günün kelimesi listesindeki bir kelime.</summary>
public class DailyWord
{
    public int Id { get; set; }
    public required string Word { get; set; }

    /// <summary>Listedeki sıra (0'dan başlar).</summary>
    public int OrderNo { get; set; }
}
