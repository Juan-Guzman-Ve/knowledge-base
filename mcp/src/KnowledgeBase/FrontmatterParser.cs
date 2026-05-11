using System.Text.RegularExpressions;

namespace Lore.KnowledgeBase;

public static class FrontmatterParser
{
    private static readonly Regex FieldPattern =
        new(@"^([\w][\w-]*)\s*:\s*(.+)$", RegexOptions.Compiled);

    public static Dictionary<string, string> Parse(string markdownContent)
    {
        var result = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

        if (!markdownContent.StartsWith("---"))
            return result;

        var closingIndex = markdownContent.IndexOf("\n---", 3);
        if (closingIndex < 0)
            return result;

        var frontmatterBlock = markdownContent.Substring(3, closingIndex - 3);

        foreach (var line in frontmatterBlock.Split('\n'))
        {
            var match = FieldPattern.Match(line.Trim());
            if (!match.Success)
                continue;

            var key = match.Groups[1].Value;
            var rawValue = match.Groups[2].Value.Trim();

            result[key] = key.Equals("tags", StringComparison.OrdinalIgnoreCase)
                ? NormalizeTagsValue(rawValue)
                : StripQuotes(rawValue);
        }

        return result;
    }

    public static string ExtractBody(string markdownContent)
    {
        if (!markdownContent.StartsWith("---"))
            return markdownContent;

        var closingIndex = markdownContent.IndexOf("\n---", 3);
        if (closingIndex < 0)
            return markdownContent;

        // Skip past the closing --- line
        var bodyStart = closingIndex + 4;
        return bodyStart < markdownContent.Length
            ? markdownContent.Substring(bodyStart).TrimStart()
            : string.Empty;
    }

    public static string[] ExtractTags(string tagsValue)
    {
        var normalized = NormalizeTagsValue(tagsValue);
        return normalized
            .Split(',', StringSplitOptions.RemoveEmptyEntries)
            .Select(t => t.Trim())
            .Where(t => t.Length > 0)
            .ToArray();
    }

    private static string NormalizeTagsValue(string raw) =>
        raw.Trim('[', ']');

    private static string StripQuotes(string value)
    {
        if (value.StartsWith('\'') && value.EndsWith('\'') && value.Length >= 2)
            return value.Substring(1, value.Length - 2);
        return value;
    }
}
