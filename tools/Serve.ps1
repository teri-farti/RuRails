param([Parameter(Mandatory)][ValidateSet('Lobby', 'Game')][string]$Place)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$rojo = Join-Path $repo '.local/rojo.exe'
if (!(Test-Path -LiteralPath $rojo)) { $rojo = (Get-Command rojo -ErrorAction Stop).Source }
& "$PSScriptRoot/Sync-Embedded.ps1" -Place $Place
if ($LASTEXITCODE) { throw 'Embedded source update failed' }
New-Item -ItemType Directory -Force "$repo/.local" | Out-Null
$port = if ($Place -eq 'Lobby') { 34875 } else { 34874 }
$listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $port)
try { $listener.Start() } finally { $listener.Stop() }
$server = Start-Process -FilePath $rojo -ArgumentList @('serve', "$Place/default.project.json", '--address', '127.0.0.1') -WorkingDirectory $repo -WindowStyle Hidden -PassThru -RedirectStandardOutput "$repo/.local/$Place-rojo.log" -RedirectStandardError "$repo/.local/$Place-rojo-error.log"
Write-Host "RuRails $Place Rojo: localhost:$port. Press Ctrl+C to stop."
$previous = ''
try {
    while (!$server.HasExited) {
        $signature = (Get-ChildItem "$repo/$Place/embedded" -Filter *.luau -File | Sort-Object Name | ForEach-Object { "$($_.Name):$($_.LastWriteTimeUtc.Ticks):$($_.Length)" }) -join '|'
        if ($signature -ne $previous) {
            & "$PSScriptRoot/Sync-Embedded.ps1" -Place $Place
            $previous = $signature
        }
        Start-Sleep -Milliseconds 500
        $server.Refresh()
    }
    if ($server.ExitCode -ne 0) { Get-Content "$repo/.local/$Place-rojo-error.log"; throw "Rojo exited: $($server.ExitCode)" }
} finally {
    if (!$server.HasExited) { $server.Kill() }
    $server.Dispose()
}
