namespace DictionaryApi.Domain.Entities;

/// <summary>Defterim → Kaydedilenler.</summary>
public class NotebookEntry
{
    public int Id { get; set; }
    public required string Word { get; set; }
    public required string Language { get; set; }
    public string? Translation { get; set; }
    public DateTime CreatedAt { get; set; }
}
