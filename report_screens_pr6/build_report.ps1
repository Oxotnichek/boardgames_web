$ErrorActionPreference = 'Stop'
$root = 'C:\Users\Nikita\Desktop\Учебка Серяк\Pract 2'
$screens = Join-Path $root 'report_screens_pr6'
$outDoc = Join-Path $root 'Практическая №6.docx'

Get-Process WINWORD -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 400

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$doc = $word.Documents.Add()
$selection = $word.Selection

function Add-Centered([string]$text, [int]$size = 14, [bool]$bold = $false) {
  $selection.ParagraphFormat.Alignment = 1
  $selection.Font.Name = 'Times New Roman'
  $selection.Font.Size = $size
  $selection.Font.Bold = $bold
  $selection.TypeText($text)
  $selection.TypeParagraph()
}

function Add-Body([string]$text, [int]$size = 14, [bool]$bold = $false) {
  $selection.ParagraphFormat.Alignment = 0
  $selection.Font.Name = 'Times New Roman'
  $selection.Font.Size = $size
  $selection.Font.Bold = $bold
  $selection.TypeText($text)
  $selection.TypeParagraph()
}

function Add-PictureCaption([string]$path, [string]$caption) {
  if (Test-Path -LiteralPath $path) {
    $selection.ParagraphFormat.Alignment = 1
    $shape = $selection.InlineShapes.AddPicture($path, $false, $true)
    try { $shape.Width = 420 } catch {}
    $selection.TypeParagraph()
  }
  Add-Centered $caption 12 $false
  $selection.TypeParagraph()
}

Add-Centered 'МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ' 12
Add-Centered 'федеральное государственное бюджетное образовательное учреждение высшего образования «Российский экономический университет имени Г.В. Плеханова»' 12
Add-Centered 'Московский приборостроительный техникум' 12
$selection.TypeParagraph(); $selection.TypeParagraph()
Add-Centered 'ОТЧЕТ' 16 $true
Add-Centered 'по учебной практике' 14
Add-Centered 'УП.04.01 «Внедрение и поддержка программного обеспечения».' 14
Add-Centered 'Профессионального модуля 04. Сопровождение и обслуживание программного обеспечения компьютерных систем.' 12
Add-Centered 'Специальность 09.02.07       Информационные системы и программирование.' 12
$selection.TypeParagraph()
Add-Body 'Студент         Кухельный Никита Русланович.' 14
Add-Body '(фамилия, имя, отчество)' 12
Add-Body 'Группа   П-5-23' 14
$selection.TypeParagraph()
Add-Body 'Руководитель по практической подготовке от техникума' 14
Add-Body '    Серяк Даниил Владимирович' 14
Add-Body '(фамилия, имя, отчество)' 12
$selection.TypeParagraph()
Add-Body '«10» декабря 2026 года' 14
$selection.InsertBreak(7)

Add-Body 'Практическая работа 6.' 16 $true
Add-Body 'Адаптивная вёрстка, сборка, публикация и тестирование' 16 $true
$selection.TypeParagraph()
Add-Body 'Цель: довести Flutter Web-приложение до показательного состояния — адаптив на любой ширине, релизная сборка, публикация и тесты.' 14
Add-Body 'Репозиторий: https://github.com/Oxotnichek/boardgames_web' 14
Add-Body 'Опубликовано: https://oxotnichek.github.io/boardgames_web/' 14
Add-Body 'Тема: каталог настольных игр.' 14
$selection.TypeParagraph()

Add-Body '1. Адаптивная вёрстка' 14 $true
Add-Body '360 px — одна колонка, навигация снизу, списки карточками.' 14
Add-Body '768 px — боковой NavigationRail, сетка карточек в 2 колонки.' 14
Add-Body '1280 px — таблицы вместо карточек, развёрнутый rail с подписями.' 14
Add-Body '1920 px — содержимое ограничено maxWidth 1400 px.' 14
Add-Body 'Формы: ConstrainedBox(maxWidth: 640), год — maxWidth 160. Фильтры — Wrap. Длинные названия — TextOverflow.ellipsis. Таблицы — двумерная прокрутка. Диалоги — maxWidth 480.' 14
$selection.TypeParagraph()

Add-PictureCaption (Join-Path $screens 'w360_games.png') 'Рисунок 1. Ширина 360: карточки и нижняя навигация'
Add-PictureCaption (Join-Path $screens 'w768_games.png') 'Рисунок 2. Ширина 768: rail и две колонки карточек'
Add-PictureCaption (Join-Path $screens 'w1280_games.png') 'Рисунок 3. Ширина 1280: таблица и подписи в rail'
Add-PictureCaption (Join-Path $screens 'w1920_games.png') 'Рисунок 4. Ширина 1920: ограниченная ширина контента'

Add-Body '2. Сборка и публикация' 14 $true
Add-Body 'Команды:' 14
Add-Body 'flutter build web --release --base-href /boardgames_web/ --dart-define=API_BASE_URL=http://localhost:8080/api' 12
Add-Body 'cp build/web/index.html build/web/404.html' 12
Add-Body 'flutter build web --release --wasm --base-href /boardgames_web/ --dart-define=API_BASE_URL=...' 12
Add-Body 'Адрес API задаётся только через --dart-define (lib/core/config.dart), в коде нет зашитого боевого URL.' 14
Add-Body 'Хостинг GitHub Pages: ветка gh-pages, путь /, HTTPS. Для SPA скопирован 404.html = index.html — прямые ссылки и обновление страницы открывают приложение. Mixed content: страница HTTPS не ходит к HTTP API; для демо с API — локальный клиент.' 14
$selection.TypeParagraph()

Add-Body '3. Сравнение размеров и загрузки' 14 $true
Add-Body 'Вариант | Объём | Артефакт | Первая загрузка (прокси)' 14
Add-Body 'JS release | ~42,8 МБ | main.dart.js ~3,14 МБ | см. docs/build_sizes.md' 14
Add-Body 'Wasm | ~45,6 МБ | main.dart.wasm ~2,72 МБ + JS fallback | чуть больше из‑за двух артефактов' 14
Add-Body 'Оптимизация: tree-shake иконок (MaterialIcons 1,6 МБ → 6 КБ), deferred as для админки и форм (отдельные *.part.js).' 14
$selection.TypeParagraph()

Add-Body '4. Splash и offline' 14 $true
Add-Body 'web/index.html: заглушка «Каталог настольных игр» + индикатор до события flutter-first-frame.' 14
Add-Body 'NetworkStatus + OfflineBanner: при потере связи — понятное сообщение и «Повторить»; после восстановления списки перезагружаются без перезагрузки страницы.' 14
$selection.TypeParagraph()

Add-Body '5. Доступность' 14 $true
Add-Body 'Управление с клавиатуры через стандартные Material-виджеты; у IconButton без подписей заданы tooltip (профиль, выход, CRUD-действия, пагинация, пункты NavigationBar).' 14
$selection.TypeParagraph()

Add-Body '6. Тесты (перечень)' 14 $true
Add-Body 'Модульные: validators_test (required, year, email, sku); models_parse_test (BoardGame/Genre/AppUser fromJson); auth_roles_test (уровни ролей, матрица прав, route guards); api_board_game_repository_test (парсинг, 422/409/сеть).' 14
Add-Body 'Виджеты (widget_states_test): loading-индикатор; пустой результат; ошибка с «Повторить»; валидация формы; скрытие FAB/админ-кнопок для member.' 14
Add-Body 'Дополнительно: breakpoints_test (360/768/1280), widget_test (экран входа).' 14
Add-Body 'Качество: flutter analyze — без замечаний; dart format --set-exit-if-changed lib test — без изменений.' 14
$selection.TypeParagraph()

Add-Body '7. CI / CD' 14 $true
Add-Body 'Файл .github/workflows/deploy.yml: на push в main — format, analyze, test, flutter build web --release --base-href /boardgames_web/, копия 404.html, deploy-pages. Текущая публикация также выполнена вручную в ветку gh-pages.' 14
$selection.TypeParagraph()

Add-Body '8. Выводы' 14 $true
Add-Body 'Приложение адаптивно на 360–1920, собрано в release и wasm, опубликовано на GitHub Pages с корректным base-href и SPA-fallback, покрыто модульными и виджет-тестами, уменьшен размер бандла за счёт deferred и tree-shake, есть splash и offline-восстановление.' 14

$doc.SaveAs([ref]$outDoc)
$doc.Close()
$word.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
Write-Output "Wrote $outDoc size=$((Get-Item -LiteralPath $outDoc).Length)"
