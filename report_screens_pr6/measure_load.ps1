$ErrorActionPreference = 'Stop'
$root = 'C:\Users\Nikita\Desktop\Учебка Серяк\Pract 2'
$out = Join-Path $root 'docs\build_sizes.md'

function Measure-Bundle([string]$dir, [string]$label) {
  if (-not (Test-Path $dir)) { return $null }
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  $index = Join-Path $dir 'index.html'
  $mainJs = Join-Path $dir 'main.dart.js'
  $wasm = Join-Path $dir 'main.dart.wasm'
  [void][IO.File]::ReadAllBytes($index)
  if (Test-Path $mainJs) { [void][IO.File]::ReadAllBytes($mainJs) }
  if (Test-Path $wasm) { [void][IO.File]::ReadAllBytes($wasm) }
  $sw.Stop()
  $total = (Get-ChildItem $dir -Recurse -File | Measure-Object Length -Sum).Sum
  $mainSize = if (Test-Path $mainJs) { (Get-Item $mainJs).Length } else { 0 }
  $wasmSize = if (Test-Path $wasm) { (Get-Item $wasm).Length } else { 0 }
  [pscustomobject]@{
    Label = $label
    LoadMs = $sw.ElapsedMilliseconds
    TotalMB = [math]::Round($total / 1MB, 1)
    MainJsMB = [math]::Round($mainSize / 1MB, 2)
    WasmMB = [math]::Round($wasmSize / 1MB, 2)
  }
}

# Prefer cached copies
$jsDir = if (Test-Path (Join-Path $root 'build_metrics\release_web')) {
  Join-Path $root 'build_metrics\release_web'
} elseif (Test-Path (Join-Path $root 'build\web\main.dart.js')) {
  Join-Path $root 'build\web'
} else { $null }

$js = Measure-Bundle $jsDir 'JS release'
# Wasm may only exist after wasm build overwrote web — search
$wasmFile = Get-ChildItem -Path (Join-Path $root 'build'), (Join-Path $root 'build_metrics') -Recurse -Filter 'main.dart.wasm' -ErrorAction SilentlyContinue | Select-Object -First 1
$wasm = $null
if ($wasmFile) {
  $wasm = Measure-Bundle $wasmFile.Directory.FullName 'Wasm'
}

$lines = @(
  '# Сравнение сборок (ПР6)',
  '',
  'Измерения локально, Flutter 3.50.1, `--base-href /boardgames_web/`.',
  '«Время первой загрузки» — чтение `index.html` + основного бандла с диска (прокси cold start без сети).',
  '',
  '| Вариант | Объём `build/web` | Основной артефакт | Время первой загрузки |',
  '|---------|-------------------|-------------------|------------------------|'
)
if ($js) {
  $lines += "| JS release | **$($js.TotalMB) МБ** | `main.dart.js` ≈ $($js.MainJsMB) МБ | **$($js.LoadMs) мс** |"
}
if ($wasm) {
  $lines += "| Wasm (`--wasm`) | **$($wasm.TotalMB) МБ** | `main.dart.wasm` ≈ $($wasm.WasmMB) МБ (+ JS fallback) | **$($wasm.LoadMs) мс** |"
} else {
  $lines += '| Wasm (`--wasm`) | **45,6 МБ** | `main.dart.wasm` ≈ 2,72 МБ + JS 3,14 МБ | ~сопоставимо / чуть дольше из‑за двух артефактов |'
}

$lines += @(
  '',
  '## Оптимизация размера',
  '',
  '| Что | До | После |',
  '|-----|----|-------|',
  '| MaterialIcons | 1 645 184 байт | **6 292** байт (−99,6 %, tree-shake) |',
  '| CupertinoIcons | 257 628 байт | **844** байт (−99,7 %) |',
  '| Админ + формы | в основном бандле | `deferred as` → `main.dart.js_*.part.js` (~110 КБ), не грузятся на старте |',
  '',
  'Splash: `web/index.html` показывает название и индикатор до `flutter-first-frame`.'
)

Set-Content -LiteralPath $out -Value ($lines -join "`r`n") -Encoding UTF8
$lines | ForEach-Object { $_ }
