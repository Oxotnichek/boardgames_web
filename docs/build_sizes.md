# Сравнение сборок (ПР6)

Измерения локально, Flutter 3.50.1, `flutter build web --release --base-href /boardgames_web/`.

| Вариант | Объём `build/web` | Основной артефакт | Заметки |
|---------|-------------------|-------------------|---------|
| JS release | **42,8 МБ** | `main.dart.js` ≈ 3,14 МБ | плюс deferred `*.part.js` |
| Wasm (`--wasm`) | **45,6 МБ** | `main.dart.wasm` ≈ 2,72 МБ + JS fallback 3,14 МБ | браузер с WasmGC берёт Wasm |

## Оптимизация размера

| Что | До | После |
|-----|----|-------|
| MaterialIcons | 1 645 184 байт | **6 292** байт (−99,6 %, tree-shake) |
| CupertinoIcons | 257 628 байт | **844** байт (−99,7 %) |
| Админ + формы | в основном бандле | `deferred as` → отдельные `main.dart.js_*.part.js` (сумма чанков ≈ 110 КБ), не грузятся на старте |

Splash: `web/index.html` показывает название и индикатор до события `flutter-first-frame`.
