using Lore.Configuration;
using Lore.KnowledgeBase;
using Lore.Tools;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

var builder = Host.CreateApplicationBuilder(args);

// Stdio MCP servers must not write any logs to stdout — the MCP protocol owns stdout.
// Silence all logging. Errors are reported to stderr in the startup guard blocks below.
builder.Logging.ClearProviders();

builder.Services
    .Configure<LoreOptions>(builder.Configuration.GetSection(LoreOptions.SectionName));

builder.Services.AddSingleton(sp =>
{
    var options = sp.GetRequiredService<IOptions<LoreOptions>>().Value;
    return new KnowledgeRegistry(options.KnowledgeBasePath);
});

builder.Services
    .AddMcpServer()
    .WithStdioServerTransport()
    .WithToolsFromAssembly();

var app = builder.Build();

var options = app.Services.GetRequiredService<IOptions<LoreOptions>>().Value;

if (string.IsNullOrWhiteSpace(options.KnowledgeBasePath))
{
    Console.Error.WriteLine(
        "LORE: KnowledgeBasePath is not configured. " +
        "Set the LORE__KnowledgeBasePath environment variable.");
    return 1;
}

if (!Directory.Exists(options.KnowledgeBasePath))
{
    Console.Error.WriteLine(
        $"LORE: KnowledgeBasePath does not exist: {options.KnowledgeBasePath}");
    return 1;
}

var registry = app.Services.GetRequiredService<KnowledgeRegistry>();

try
{
    await registry.LoadAsync();
}
catch (Exception ex)
{
    Console.Error.WriteLine($"LORE: Failed to load knowledge base: {ex.Message}");
    Console.Error.WriteLine(ex.StackTrace);
    return 1;
}

await app.RunAsync();
return 0;
