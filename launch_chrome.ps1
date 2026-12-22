param(
    [int]$DebugPort = 9222,
    [string]$ProfileDir = "$env:LOCALAPPDATA\Playground2ApiChrome"
)

$candidates = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LocalAppData\Google\Chrome\Application\chrome.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)

$browserExe = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browserExe) {
    Write-Error "未找到 Chrome 或 Edge，请手动安装 Chrome 后重试。"
    exit 1
}

if (-not (Test-Path $ProfileDir)) {
    New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
}

Write-Host "正在启动调试浏览器 ($browserExe) 端口=$DebugPort ..."
Write-Host "首次启动请在弹出的浏览器中登录 Google 账号并保持 Playground 页面开启。"
Start-Process -FilePath $browserExe -ArgumentList @(
    "--remote-debugging-port=$DebugPort",
    "--user-data-dir=`"$ProfileDir`"",
    "--no-first-run",
    "--no-default-browser-check",
    "https://playground.google/create?engine=playground"
)
