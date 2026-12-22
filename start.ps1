param(
    [string]$HostAddr = "127.0.0.1",
    [int]$Port = 8765,
    [string]$CdpUrl = "http://127.0.0.1:9222",
    [string]$ApiKey = "",
    [switch]$ReuseSingleGame,
    [switch]$DisableGameFraming
)

$env:HOST = $HostAddr
$env:PORT = "$Port"
$env:CDP_URL = $CdpUrl
if ($ApiKey) { $env:API_KEY = $ApiKey }
if ($ReuseSingleGame) { $env:REUSE_SINGLE_GAME_ID = "1" }
if ($DisableGameFraming) { $env:AUTO_GAME_FRAMING = "0" } else { $env:AUTO_GAME_FRAMING = "1" }

Write-Host "Starting playground2api at http://$($HostAddr):$($Port) -> CDP $CdpUrl (AUTO_GAME_FRAMING=$env:AUTO_GAME_FRAMING)"
python "$PSScriptRoot\server.py"
