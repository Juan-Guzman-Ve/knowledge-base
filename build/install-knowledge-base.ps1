param(
    [string]$Destination = (Join-Path $HOME ".copilot"),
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
$repoRoot = Resolve-Path (Join-Path $scriptDir '..')

if ((Test-Path $Destination) -and -not $Force) {
    throw "Target already exists: $Destination. Use -Force to overwrite."
}

if (Test-Path $Destination) {
    Remove-Item -Path $Destination -Recurse -Force
}

New-Item -ItemType Directory -Path $Destination -Force | Out-Null

$foldersToCopy = @(
    'agents',
    'applications',
    'guides',
    'instructions',
    'prompts',
    'skills',
    'tools'
)

foreach ($folder in $foldersToCopy) {
    Copy-DirectoryContent -Source (Join-Path $repoRoot $folder) -Dest (Join-Path $Destination $folder)
}

$filesToCopy = @(
    'index.md',
    'routing.md'
)

foreach ($file in $filesToCopy) {
    Copy-Item -Path (Join-Path $repoRoot $file) -Destination (Join-Path $Destination $file) -Force
}

Write-Host "Installed knowledge base to: $Destination" -ForegroundColor Green

# Rewrite ./knowledge-base/tools/ references in installed .md files to the actual installed path
$kbToolsOld = './knowledge-base/tools/'
$normalizedDest = $Destination.Replace('\', '/')
$homeNormalized = $HOME.Replace('\', '/')
if ($normalizedDest.StartsWith($homeNormalized)) {
    $normalizedDest = '~' + $normalizedDest.Substring($homeNormalized.Length)
}
$kbToolsNew = "$normalizedDest/tools/"

Get-ChildItem -Path $Destination -Recurse -Filter '*.md' | ForEach-Object {
    $content = Get-Content -Path $_.FullName -Raw
    if ($content -like "*$kbToolsOld*") {
        $updated = $content.Replace($kbToolsOld, $kbToolsNew)
        [System.IO.File]::WriteAllText($_.FullName, $updated, [System.Text.Encoding]::UTF8)
    }
}
Write-Host "Rewrote tool path references in installed markdown files." -ForegroundColor Cyan

# Register VS Code settings
$settingsPath = Join-Path $env:APPDATA 'Code\User\settings.json'
if (Test-Path $settingsPath) {
    $settings = Get-Content $settingsPath -Raw | ConvertFrom-Json -AsHashtable

    $kbPath = "~/.copilot"

    $settings['chat.agentFilesLocations']        = @{ "$kbPath/agents"        = $true }
    $settings['chat.instructionsFilesLocations'] = @{ "$kbPath/instructions"  = $true }
    $settings['chat.promptFilesLocations']       = @{ "$kbPath/prompts"       = $true }

    # Ensure agent has read access to every installed file without approval prompts
    $additionalPaths = [System.Collections.Generic.List[string]]::new()
    if ($settings.ContainsKey('github.copilot.chat.additionalReadAccessPaths')) {
        foreach ($p in $settings['github.copilot.chat.additionalReadAccessPaths']) {
            # Remove any stale wildcard entries for this kb path
            if ($p -notlike "$kbPath/*") {
                $additionalPaths.Add($p)
            }
        }
    }

    $foldersToIndex = @('agents', 'instructions', 'prompts', 'skills', 'tools')
    foreach ($folder in $foldersToIndex) {
        $folderPath = Join-Path $Destination $folder
        if (Test-Path $folderPath) {
            Get-ChildItem -Path $folderPath -Recurse -File | ForEach-Object {
                # Convert to ~/... notation
                $filePath = $_.FullName.Replace('\', '/')
                $homeNorm = $HOME.Replace('\', '/')
                if ($filePath.StartsWith($homeNorm)) {
                    $filePath = '~' + $filePath.Substring($homeNorm.Length)
                }
                if (-not $additionalPaths.Contains($filePath)) {
                    $additionalPaths.Add($filePath)
                }
            }
        }
    }
    $settings['github.copilot.chat.additionalReadAccessPaths'] = $additionalPaths.ToArray()

    $settings | ConvertTo-Json -Depth 10 | Set-Content $settingsPath -Encoding UTF8
    Write-Host "VS Code settings updated: $settingsPath" -ForegroundColor Cyan
} else {
    Write-Host "VS Code settings.json not found at $settingsPath — add paths manually." -ForegroundColor Yellow
}
