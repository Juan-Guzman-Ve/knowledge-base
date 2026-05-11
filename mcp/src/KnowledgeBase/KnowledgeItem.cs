namespace Lore.KnowledgeBase;

public sealed record KnowledgeItem(
    string Id,
    string Label,
    string Description,
    string Category,
    string DocumentType,
    string[] Tags,
    string FilePath
)
{
    // Content is loaded on demand — not stored at startup
    public string? Content { get; init; }
}
