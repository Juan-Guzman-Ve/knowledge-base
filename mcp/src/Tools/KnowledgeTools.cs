using System.ComponentModel;
using System.Text;
using Lore.KnowledgeBase;
using ModelContextProtocol.Server;

namespace Lore.Tools;

[McpServerToolType]
public sealed class KnowledgeTools(KnowledgeRegistry registry)
{
    [McpServerTool(Name = "get_knowledge_item")]
    [Description("Retrieves the full content of a knowledge base item by its exact id.")]
    public async Task<string> GetKnowledgeItemAsync(
        [Description("The exact id of the item (e.g. 'coding-style', 'git-conventions').")]
        string id,
        CancellationToken cancellationToken = default)
    {
        var item = registry.GetById(id);
        if (item is null)
            return $"No item found with id '{id}'. Use list_knowledge to browse available items.";

        var fileContent = await File.ReadAllTextAsync(item.FilePath, cancellationToken);
        var body = FrontmatterParser.ExtractBody(fileContent);

        return BuildItemHeader(item) + body;
    }

    [McpServerTool(Name = "search_knowledge")]
    [Description("Searches the knowledge base using a natural language query. Returns top 3 matches.")]
    public async Task<string> SearchKnowledgeAsync(
        [Description("A natural language query describing what you are looking for.")]
        string query,
        CancellationToken cancellationToken = default)
    {
        var results = registry.Search(query, topN: 3);
        if (results.Count == 0)
            return $"No results found for '{query}'. Try list_knowledge to browse all items.";

        var sb = new StringBuilder();
        sb.AppendLine($"## Search Results for \"{query}\"");
        sb.AppendLine($"Found {results.Count} result(s).");

        for (var i = 0; i < results.Count; i++)
        {
            var item = results[i];
            sb.AppendLine();
            sb.AppendLine("---");
            sb.AppendLine();
            sb.AppendLine($"### {i + 1}. {item.Label} (`{item.Id}`)");
            sb.AppendLine($"**Category:** {item.Category} | **Tags:** {string.Join(", ", item.Tags)}");
            sb.AppendLine();

            var snippet = await LoadSnippetAsync(item.FilePath, cancellationToken);
            sb.AppendLine(snippet.Length > 0 ? snippet : item.Description);
        }

        return sb.ToString();
    }

    [McpServerTool(Name = "list_knowledge")]
    [Description("Lists all available items in the knowledge base, optionally filtered by category.")]
    public Task<string> ListKnowledgeAsync(
        [Description("Optional category filter: 'instructions', 'agents', 'skills', 'prompts'. Omit for all.")]
        string? category = null,
        CancellationToken cancellationToken = default)
    {
        var items = registry.List(category);

        if (items.Count == 0 && category is not null)
            return Task.FromResult($"No items found in category '{category}'.");

        var sb = new StringBuilder();
        sb.AppendLine($"## Knowledge Base — {category ?? "All Items"} ({items.Count} items)");

        foreach (var group in items.GroupBy(x => x.Category))
        {
            sb.AppendLine();
            sb.AppendLine($"### {group.Key}");
            sb.AppendLine("| Id | Label | Description |");
            sb.AppendLine("|---|---|---|");

            foreach (var item in group)
                sb.AppendLine($"| `{item.Id}` | {item.Label} | {item.Description} |");
        }

        return Task.FromResult(sb.ToString());
    }

    private static string BuildItemHeader(KnowledgeItem item)
    {
        var sb = new StringBuilder();
        sb.AppendLine($"## {item.Label}");
        sb.AppendLine($"**Category:** {item.Category} | **Type:** {item.DocumentType}");
        sb.AppendLine($"**Tags:** {string.Join(", ", item.Tags)}");
        sb.AppendLine();
        sb.AppendLine("---");
        sb.AppendLine();
        return sb.ToString();
    }

    private static async Task<string> LoadSnippetAsync(string filePath, CancellationToken cancellationToken)
    {
        try
        {
            var content = await File.ReadAllTextAsync(filePath, cancellationToken);
            var body = FrontmatterParser.ExtractBody(content);
            return body.Length > 500 ? body.Substring(0, 500) + "…" : body;
        }
        catch (IOException)
        {
            return string.Empty;
        }
    }
}
