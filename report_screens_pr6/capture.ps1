$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$html = Join-Path $root 'adaptive.html'
$chrome = @(
  "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $chrome) { throw 'Chrome not found' }

$widths = @(360, 768, 1280, 1920)
$port = 8765
$job = Start-Job -ScriptBlock {
  param($dir, $port)
  Set-Location $dir
  python -m http.server $port
} -ArgumentList $root, $port

Start-Sleep -Seconds 1

foreach ($w in $widths) {
  $out = Join-Path $root ("w{0}_games.png" -f $w)
  $url = "http://127.0.0.1:$port/adaptive.html"
  $h = [math]::Max(720, [int]($w * 0.7))
  & $chrome --headless=new --disable-gpu --hide-scrollbars `
    --window-size=$w,$h `
    --screenshot=$out `
    $url | Out-Null
  Write-Output "captured $out"
}

Stop-Job $job -Force -ErrorAction SilentlyContinue
Remove-Job $job -Force -ErrorAction SilentlyContinue
Get-Process python -ErrorAction SilentlyContinue | Where-Object {
  $_.Path -like '*python*'
} | Stop-Process -Force -ErrorAction SilentlyContinue

Write-Output 'done'
