namespace DictionaryApi.Application.Dtos;

/// <summary>Geçmişte bir kelime: her kelime bir kez, en son bakılma tarihiyle.</summary>
public class HistoryItemDto
{
    public required string Word { get; set; }
    public required string FromLang { get; set; }
    public required string ToLang { get; set; }
    public string? Translation { get; set; }
    public DateTime LastSearchedAt { get; set; }
    public int? SavedEntryId { get; set; }
}
