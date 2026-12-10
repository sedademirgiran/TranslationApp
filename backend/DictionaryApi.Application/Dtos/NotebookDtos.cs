namespace DictionaryApi.Application.Dtos;

public class NotebookEntryDto
{
    public int Id { get; set; }
    public required string Word { get; set; }
    public required string Language { get; set; }
    public string? Translation { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class SaveNotebookRequest
{
    public required string Word { get; set; }

    /// <summary>Kelimenin dili: en veya tr.</summary>
    public required string Language { get; set; }

    public string? Translation { get; set; }
}
