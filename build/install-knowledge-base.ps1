param(
    [string]$Destination = (Join-Path $HOME ".lore"),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

function Copy-DirectoryContent {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$Dest
    )

    if (!(Test-Path $Source)) {
        throw "Source path not found: $Source"
    }

    New-Item -ItemType Directory -Path $Dest -Force | Out-Null
    Copy-Item -Path (Join-Path $Source '*') -Destination $Dest -Recurse -Force
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot  = Resolve-Path (Join-Path $scriptDir '..')
$kbRoot    = Join-Path $repoRoot 'kb'

if ((Test-Path $Destination) -and -not $Force) {
    throw "Target already exists: $Destination. Use -Force to overwrite."
}

if (Test-Path $Destination) {
    Remove-Item -Path $Destination -Recurse -Force
}

New-Item -ItemType Directory -Path $Destination -Force | Out-Null

# ── KB files ────────────────────────────────────────────────────────────────
foreach ($folder in @('agents', 'docs', 'instructions', 'prompts', 'skills', 'tools')) {
    $src = Join-Path $kbRoot $folder
    if (Test-Path $src) {
        Copy-DirectoryContent -Source $src -Dest (Join-Path $Destination $folder)
    }
}

foreach ($file in @('index.md', 'routing.md')) {
    Copy-Item -Path (Join-Path $kbRoot $file) -Destination (Join-Path $Destination $file) -Force
}

Write-Host "Knowledge base installed to: $Destination" -ForegroundColor Green

# ── MCP binary ───────────────────────────────────────────────────────────────
$mcpSourceDir = Join-Path $repoRoot 'mcp\output\Release'
$mcpBinDir    = Join-Path $Destination 'bin'

if (Test-Path (Join-Path $mcpSourceDir 'lore.exe')) {
    New-Item -ItemType Directory -Path $mcpBinDir -Force | Out-Null
    Copy-Item -Path (Join-Path $mcpSourceDir '*') -Destination $mcpBinDir -Recurse -Force
    Write-Host "MCP server installed to: $mcpBinDir" -ForegroundColor Green
} else {
    Write-Host "MCP binary not found — build first: dotnet build -c Release mcp/src" -ForegroundColor Yellow
}

# ── Rewrite tool path references in installed markdown files ─────────────────
# Skills reference the tools folder using repo-relative paths that must be
# rewritten to the installed location so agents can invoke them from any repo.
$homeNorm    = $HOME.Replace('\', '/')
$destNorm    = $Destination.Replace('\', '/')
$kbPath      = if ($destNorm.StartsWith($homeNorm)) { '~' + $destNorm.Substring($homeNorm.Length) } else { $destNorm }
$newToolPath = "$kbPath/tools/"

Get-ChildItem -Path $Destination -Recurse -Filter '*.md' | ForEach-Object {
    $content = Get-Content -Path $_.FullName -Raw
    $updated = $content.Replace('./knowledge-base/tools/', $newToolPath).Replace('./kb/tools/', $newToolPath)
    if ($updated -ne $content) {
        [System.IO.File]::WriteAllText($_.FullName, $updated, [System.Text.Encoding]::UTF8)
    }
}
Write-Host "Tool path references updated in installed markdown files." -ForegroundColor Cyan

# ── VS Code user settings ────────────────────────────────────────────────────
$settingsPath = Join-Path $env:APPDATA 'Code\User\settings.json'
if (Test-Path $settingsPath) {
    $settings = Get-Content $settingsPath -Raw | ConvertFrom-Json -AsHashtable

    # Copilot markdown integration
    $settings['chat.agentFilesLocations']        = @{ "$kbPath/agents"       = $true }
    $settings['chat.instructionsFilesLocations'] = @{ "$kbPath/instructions" = $true }
    $settings['chat.promptFilesLocations']       = @{ "$kbPath/prompts"      = $true }

    # Grant Copilot read access to every installed file without per-file prompts
    $additionalPaths = [System.Collections.Generic.List[string]]::new()
    if ($settings.ContainsKey('github.copilot.chat.additionalReadAccessPaths')) {
        foreach ($p in $settings['github.copilot.chat.additionalReadAccessPaths']) {
            if ($p -notlike "$kbPath/*") { $additionalPaths.Add($p) }
        }
    }
    foreach ($folder in @('agents', 'instructions', 'prompts', 'skills', 'tools')) {
        $folderPath = Join-Path $Destination $folder
        if (Test-Path $folderPath) {
            Get-ChildItem -Path $folderPath -Recurse -File | ForEach-Object {
                $fp = $_.FullName.Replace('\', '/')
                if ($fp.StartsWith($homeNorm)) { $fp = '~' + $fp.Substring($homeNorm.Length) }
                if (-not $additionalPaths.Contains($fp)) { $additionalPaths.Add($fp) }
            }
        }
    }
    $settings['github.copilot.chat.additionalReadAccessPaths'] = $additionalPaths.ToArray()

    # MCP server for Copilot Agent mode
    $mcpBinaryInstalled = Join-Path $mcpBinDir 'lore.exe'
    if (Test-Path $mcpBinaryInstalled) {
        if (-not $settings.ContainsKey('mcp')) {
            $settings['mcp'] = @{ servers = @{} }
        } elseif (-not $settings['mcp'].ContainsKey('servers')) {
            $settings['mcp']['servers'] = @{}
        }
        $settings['mcp']['servers']['lore'] = @{
            type    = 'stdio'
            command = $mcpBinaryInstalled.Replace('\', '/')
            env     = @{ LORE__KnowledgeBasePath = $Destination }
        }
        Write-Host "MCP server registered in VS Code user settings." -ForegroundColor Cyan
    }

    $settings | ConvertTo-Json -Depth 10 | Set-Content $settingsPath -Encoding UTF8
    Write-Host "VS Code settings updated: $settingsPath" -ForegroundColor Cyan
} else {
    Write-Host "VS Code settings.json not found at $settingsPath — add paths manually." -ForegroundColor Yellow
}

# ── Claude Desktop MCP server ────────────────────────────────────────────────
$claudeConfigPath   = Join-Path $env:APPDATA 'Claude\claude_desktop_config.json'
$mcpBinaryInstalled = Join-Path $mcpBinDir 'lore.exe'

if ((Test-Path $mcpBinaryInstalled) -and (Test-Path $claudeConfigPath)) {
    $claudeConfig = Get-Content $claudeConfigPath -Raw | ConvertFrom-Json -AsHashtable
    if (-not $claudeConfig.ContainsKey('mcpServers')) { $claudeConfig['mcpServers'] = @{} }
    $claudeConfig['mcpServers']['lore'] = @{
        command = $mcpBinaryInstalled.Replace('\', '/')
        env     = @{ LORE__KnowledgeBasePath = $Destination }
    }
    $claudeConfig | ConvertTo-Json -Depth 10 | Set-Content $claudeConfigPath -Encoding UTF8
    Write-Host "Claude Desktop MCP server registered." -ForegroundColor Cyan
}
