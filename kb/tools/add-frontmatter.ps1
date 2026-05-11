param(
    [string]$Root = (Join-Path $PSScriptRoot '..')
)

$files = Get-ChildItem -Path $Root -Recurse -File -Filter "*.md"

function Get-DocType([string]$relativePath) {
    if ($relativePath -match "^instructions/") { return "instruction" }
    if ($relativePath -match "^agents/") { return "agent" }
    if ($relativePath -match "^prompts/") { return "prompt" }
    if ($relativePath -match "^skills/") { return "skill" }
    if ($relativePath -match "^docs/") { return "guide" }
    if ($relativePath -match "^applications/") { return "application" }
    return "note"
}

function Get-DocumentId([string]$relativePath, [string]$fileName) {
    $stem = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
    $stem = $stem -replace '\.skill$', ''
    $stem = $stem -replace '\.prompt$', ''
    $stem = $stem -replace '\.agent$', ''
    if ($stem -eq 'index') {
        $folder = Split-Path (Split-Path $relativePath -Parent) -Leaf
        if ([string]::IsNullOrEmpty($folder) -or $folder -eq '.') { $folder = 'knowledge-base' }
        $stem = "$folder-index"
    }
    return $stem
}

$rootPath = (Resolve-Path $Root).Path

foreach ($file in $files) {
    $full = $file.FullName
    $relative = $full.Substring($rootPath.Length + 1).Replace("\", "/")
    $docType = Get-DocType $relative
    $canonical = "true"
    $id = Get-DocumentId -relativePath $relative -fileName $file.Name

    $meta = [ordered]@{
        documentType = $docType
        id           = $id
        owner        = "knowledge-base"
        phase        = "n/a"
        appliesTo    = "all"
        canonical    = $canonical
        version      = "1.0"
        supersedes   = "none"
    }

    $raw = Get-Content -Path $full -Raw
    $newRaw = $raw

    if ($raw -match "^(?s)---`r?`n(.*?)`r?`n---`r?`n") {
        $front = $Matches[1]
        $frontLines = $front -split "`r?`n"
        $existingFields = @{}
        foreach ($line in $frontLines) {
            if ($line -match "^([A-Za-z0-9_\-]+):") {
                $existingFields[$Matches[1]] = $true
            }
        }

        $missingFields = @()
        foreach ($k in $meta.Keys) {
            if (-not $existingFields.ContainsKey($k)) {
                $missingFields += "${k}: '$($meta[$k])'"
            }
        }

        if ($missingFields.Count -gt 0) {
            $replacement = "---`n$front`n" + ($missingFields -join "`n") + "`n---`n"
            $newRaw = [regex]::Replace(
                $raw,
                "^(?s)---`r?`n(.*?)`r?`n---`r?`n",
                [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $replacement },
                1
            )
        }
    }
    else {
        $frontmatter = @(
            "---",
            "documentType: '$docType'",
            "id: '$id'",
            "owner: 'knowledge-base'",
            "phase: 'n/a'",
            "appliesTo: 'all'",
            "canonical: '$canonical'",
            "version: '1.0'",
            "supersedes: 'none'",
            "tags: []",
            "---",
            ""
        ) -join "`n"

        $newRaw = $frontmatter + $raw
    }

    if ($newRaw -ne $raw) {
        Set-Content -Path $full -Value $newRaw -NoNewline
    }
}

Write-Host "Frontmatter normalization complete for $($files.Count) files."
