using System.Text.RegularExpressions;

namespace Lore.KnowledgeBase;

public sealed class KnowledgeRegistry
{
    private static readonly Regex BrokenPipeWikilinkPattern =
        new(@"\[\[\s*([^\|\]]+?)\s*\|\s*([^\]]+?)\]\]", RegexOptions.Compiled);

    private static readonly string[] KnownSuffixes =
        [".md", ".skill.md", ".prompt.md", ".agent.md"];

    private static readonly string[] KnownSubfolders =
        ["instructions", "agents", "prompts", "skills"];

    private readonly List<KnowledgeItem> _items = [];
    private readonly string _knowledgeBasePath;

    public KnowledgeRegistry(string knowledgeBasePath)
    {
        _knowledgeBasePath = knowledgeBasePath;
    }

    public async Task LoadAsync(CancellationToken cancellationToken = default)
    {
        var rootIndexPath = Path.Combine(_knowledgeBasePath, "index.md");
        if (!File.Exists(rootIndexPath))
            throw new InvalidOperationException(
                $"Knowledge base root index not found: {rootIndexPath}");

        var rootContent = await File.ReadAllTextAsync(rootIndexPath, cancellationToken);
        var (rootItems, subIndexPaths) = ParseIndexTables(rootContent, _knowledgeBasePath);
        _items.AddRange(rootItems);

        foreach (var subIndexRelativePath in subIndexPaths)
        {
            var subIndexFullPath = Path.Combine(_knowledgeBasePath, subIndexRelativePath);
            if (!File.Exists(subIndexFullPath))
                continue;

            var subContent = await File.ReadAllTextAsync(subIndexFullPath, cancellationToken);
            var (subItems, _) = ParseIndexTables(subContent, _knowledgeBasePath);

            foreach (var subItem in subItems)
            {
                var existing = _items.FirstOrDefault(x => x.FilePath == subItem.FilePath);
                if (existing is not null)
                {
                    if (existing.Description.Length < subItem.Description.Length)
                        _items[_items.IndexOf(existing)] = existing with { Description = subItem.Description };
                }
                else
                {
                    _items.Add(subItem);
                }
            }
        }
    }

    public KnowledgeItem? GetById(string id) =>
        _items.FirstOrDefault(x => x.Id.Equals(id, StringComparison.OrdinalIgnoreCase));

    public IReadOnlyList<KnowledgeItem> Search(string query, int topN = 3)
    {
        if (string.IsNullOrWhiteSpace(query) || query.Trim().Length <= 1)
            return [];

        var queryTerms = query.ToLowerInvariant().Split(' ', StringSplitOptions.RemoveEmptyEntries);

        return _items
            .Select(item => (item, score: ScoreItem(item, queryTerms)))
            .Where(x => x.score > 0)
            .OrderByDescending(x => x.score)
            .Take(topN)
            .Select(x => x.item)
            .ToList();
    }

    public IReadOnlyList<KnowledgeItem> List(string? category = null) =>
        _items
            .Where(x => category is null ||
                        x.Category.Equals(category, StringComparison.OrdinalIgnoreCase))
            .ToList();

    private static int ScoreItem(KnowledgeItem item, string[] queryTerms)
    {
        var score = 0;
        var tagsText = string.Join(" ", item.Tags).ToLowerInvariant();
        var idText = item.Id.ToLowerInvariant();
        var labelText = item.Label.ToLowerInvariant();
        var descriptionText = item.Description.ToLowerInvariant();
        var categoryText = item.Category.ToLowerInvariant();

        foreach (var term in queryTerms)
        {
            if (tagsText.Contains(term)) score += 3;
            if (idText.Contains(term)) score += 2;
            if (labelText.Contains(term)) score += 2;
            if (descriptionText.Contains(term)) score += 1;
            if (categoryText.Contains(term)) score += 1;
        }

        return score;
    }

    private (List<KnowledgeItem> items, List<string> subIndexPaths) ParseIndexTables(
        string content, string basePath)
    {
        var items = new List<KnowledgeItem>();
        var subIndexPaths = new List<string>();
        var currentCategory = string.Empty;

        foreach (var line in content.Split('\n'))
        {
            var trimmed = line.Trim();

            if (trimmed.StartsWith("## "))
            {
                currentCategory = trimmed.Substring(3).Trim();
                continue;
            }

            // Arrow sub-index references: → [[folder/index|Label]]
            if (trimmed.StartsWith("→"))
            {
                var subMatch = BrokenPipeWikilinkPattern.Match(trimmed);
                if (subMatch.Success)
                    subIndexPaths.Add(subMatch.Groups[1].Value.Trim() + ".md");
                continue;
            }

            if (!trimmed.StartsWith("|"))
                continue;

            var wikilinkMatch = BrokenPipeWikilinkPattern.Match(trimmed);
            if (!wikilinkMatch.Success)
                continue;

            var linkTarget = wikilinkMatch.Groups[1].Value.Trim();
            var label = wikilinkMatch.Groups[2].Value.Trim();

            // Description is the next pipe-separated cell after the wikilink match
            var afterLink = trimmed.Substring(wikilinkMatch.Index + wikilinkMatch.Length);
            var description = ExtractNextTableCell(afterLink);

            var resolvedPath = ResolveFilePath(basePath, linkTarget);
            if (resolvedPath is null)
                continue;

            var frontmatter = File.Exists(resolvedPath)
                ? FrontmatterParser.Parse(File.ReadAllText(resolvedPath))
                : [];

            var id = frontmatter.TryGetValue("id", out var fmId) && !string.IsNullOrEmpty(fmId)
                ? fmId
                : DeriveIdFromPath(resolvedPath);

            var documentType = frontmatter.TryGetValue("documentType", out var dt) ? dt : string.Empty;

            var tags = frontmatter.TryGetValue("tags", out var rawTags)
                ? FrontmatterParser.ExtractTags(rawTags)
                : [];

            items.Add(new KnowledgeItem(
                Id: id,
                Label: label,
                Description: description,
                Category: currentCategory,
                DocumentType: documentType,
                Tags: tags,
                FilePath: resolvedPath
            ));
        }

        return (items, subIndexPaths);
    }

    private static string ExtractNextTableCell(string afterLink)
    {
        var parts = afterLink.Split('|');
        foreach (var part in parts)
        {
            var trimmed = part.Trim();
            if (trimmed.Length > 0)
                return trimmed;
        }
        return string.Empty;
    }

    private static string? ResolveFilePath(string basePath, string linkTarget)
    {
        // Normalize separators
        linkTarget = linkTarget.Replace("/", Path.DirectorySeparatorChar.ToString());

        // Direct attempts with known suffixes
        foreach (var suffix in KnownSuffixes)
        {
            var candidate = Path.Combine(basePath, linkTarget + suffix);
            if (File.Exists(candidate)) return candidate;
        }

        // Already has an extension (e.g. skills/get-azure-work-item.skill)
        var withMd = Path.Combine(basePath, linkTarget + ".md");
        if (File.Exists(withMd)) return withMd;

        // Try known subfolders
        foreach (var folder in KnownSubfolders)
        {
            foreach (var suffix in KnownSuffixes)
            {
                var candidate = Path.Combine(basePath, folder, linkTarget + suffix);
                if (File.Exists(candidate)) return candidate;
            }
        }

        return null;
    }

    private static string DeriveIdFromPath(string filePath)
    {
        var stem = Path.GetFileNameWithoutExtension(filePath);
        stem = stem.Replace(".skill", "").Replace(".prompt", "").Replace(".agent", "");
        return stem;
    }
}
