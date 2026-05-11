# find-feature-folder.ps1
# Locates a feature folder inside a given root by identifier (name substring or AB# code).
# Usage: pwsh "./knowledge-base/tools/find-feature-folder.ps1" -Root "path/to/features" -FeatureIdentifier "AB#1234"
#        pwsh "./knowledge-base/tools/find-feature-folder.ps1" -Root "path/to/features" -FromCurrentBranch
# Exit codes: 0 = match(es) found, 1 = no match, 2 = invalid input

param(
    [Parameter(Mandatory = $true)]
    [string]$Root,

    [Parameter(Mandatory = $true, ParameterSetName = 'ByIdentifier')]
    [string]$FeatureIdentifier,

    [Parameter(Mandatory = $true, ParameterSetName = 'FromBranch')]
    [switch]$FromCurrentBranch
)

$ErrorActionPreference = 'Stop'

if (!(Test-Path $Root)) {
    Write-Error "Feature folder root not found: $Root"
    exit 2
}

# Resolve identifier — from explicit input or from current git branch
if ($FromCurrentBranch) {
    $FeatureIdentifier = git branch --show-current 2>&1
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($FeatureIdentifier)) {
        Write-Error "Could not determine current git branch."
        exit 2
    }
    $FeatureIdentifier = $FeatureIdentifier.Trim()
}

# Feature folders are named: {slug}-AB#{number}
# Normalize identifier — strip optional AB# prefix to get the numeric code
$isCode = $FeatureIdentifier -match '^(AB#)?(\d+)$'
$code   = if ($isCode) { $Matches[2] } else { $null }

$folders = Get-ChildItem -Path $Root -Directory

$matchedFolders = if ($isCode) {
    # Match folders that end with -AB#{number}
    $folders | Where-Object { $_.Name -match "-AB#$code$" }
} else {
    # Name fragment match — still requires the folder to follow the *-AB#{number} convention
    $folders | Where-Object { $_.Name -match "^.*$FeatureIdentifier.*-AB#\d+$" }
}

$matchList = @($matchedFolders)

if ($matchList.Count -eq 0) {
    Write-Host "NO_MATCH: No feature folder found matching '$FeatureIdentifier' in '$Root'"
    exit 1
}

if ($matchList.Count -eq 1) {
    Write-Host "MATCH: $($matchList[0].FullName)"
    exit 0
}

# Multiple matches — list all so the caller can disambiguate
Write-Host "AMBIGUOUS: $($matchList.Count) folders match '$FeatureIdentifier':"
foreach ($folder in $matchList) {
    Write-Host "  - $($folder.FullName)"
}
exit 0
