param([Parameter(Mandatory)][ValidateSet('Lobby', 'Game')][string]$Place)
$ErrorActionPreference = 'Stop'
if (-not ('EmbeddedSources' -as [type])) { Add-Type -Path "$PSScriptRoot/EmbeddedSources.cs" }
$placePath = Join-Path (Split-Path $PSScriptRoot -Parent) $Place
$manifest = Get-Content -LiteralPath "$placePath/embedded/manifest.json" -Raw | ConvertFrom-Json
foreach ($entry in $manifest.models) {
    $sources = @($entry.sources | ForEach-Object {
        $source = [EmbeddedSources+Source]::new()
        $source.ClassId = $_.ClassId; $source.Index = $_.Index; $source.File = $_.File
        $source
    })
    if ([EmbeddedSources]::Update((Join-Path $placePath $entry.model), $sources, "$placePath/embedded")) {
        Write-Host "Updated $Place/$($entry.model)"
    }
}
