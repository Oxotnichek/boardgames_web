$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path (Join-Path $PSScriptRoot '01_games_list.png'))) {
  $root = 'C:\Users\Nikita\Desktop\Учебка Серяк\Pract 2'
}
$screens = Join-Path $root 'report_screens_pr4'
$outDoc = Join-Path $root 'Практическая №4.docx'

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
  $selection.ParagraphFormat.FirstLineIndent = 0
  $selection.Font.Name = 'Times New Roman'
  $selection.Font.Size = $size
  $selection.Font.Bold = $bold
  $selection.TypeText($text)
  $selection.TypeParagraph()
}

function Add-PictureCaption([string]$path, [string]$caption) {
  if (Test-Path -LiteralPath $path) {
    $selection.ParagraphFormat.Alignment = 1
    $null = $selection.InlineShapes.AddPicture($path, $false, $true)
    $selection.TypeParagraph()
  }
  Add-Centered $caption 12 $false
  $selection.TypeParagraph()
}

# Title page
Add-Centered 'МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ' 12
Add-Centered 'федеральное государственное бюджетное образовательное учреждение высшего образования «Российский экономический университет имени Г.В. Плеханова»' 12
Add-Centered 'Московский приборостроительный техникум' 12
$selection.TypeParagraph()
$selection.TypeParagraph()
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
Add-Body '«__» ______ 2026 года' 14
$selection.InsertBreak(7) # wdPageBreak

# Body
Add-Body 'Практическая работа 4.' 16 $true
Add-Body 'Подключение REST API' 16 $true
$selection.TypeParagraph()
Add-Body 'Цель работы: заменить локальное хранилище на работу с REST-сервером через Dio, корректно обрабатывать состояния сетевого слоя (загрузка / данные / пусто / ошибка) и серверные коды 422/409, а также освоить диагностику CORS.' 14
$selection.TypeParagraph()
Add-Body 'Репозиторий: https://github.com/Oxotnichek/boardgames_web' 14
$selection.TypeParagraph()

Add-Body '1. Архитектура и замена хранилища' 14 $true
Add-Body 'Экраны и формы не переписывались под сеть: интерфейсы репозиториев сохранены, в main.dart вместо Persistent* подключены Api*Repository через Provider<Dio> и ProxyProvider. Адрес сервера задаётся параметром сборки --dart-define=API_BASE_URL (lib/core/config.dart), по умолчанию http://localhost:8080/api.' 14
Add-Body 'Клиент: flutter run -d chrome --web-port=5555 --dart-define=API_BASE_URL=http://localhost:8080/api' 14
Add-Body 'Сервер: node server/mock-server.js --port 8080 --origin http://localhost:5555' 14
$selection.TypeParagraph()

Add-Body '2. Используемые эндпоинты' 14 $true
Add-Body 'Системные: GET /api/__health; отладка ?__delay=мс и ?__fail=500|422.' 14
Add-Body 'Коллекции games, publishers, genres, designers, members:' 14
Add-Body '• GET /api/{col} — поиск, фильтры, sort, page, size, includeDeleted → {items,page,size,total};' 14
Add-Body '• GET /api/{col}/:id; POST /api/{col}; PUT /api/{col}/:id;' 14
Add-Body '• DELETE /api/{col}/:id (soft) и ?hard=true; POST /api/{col}/:id/restore; POST /api/{col}/bulk-delete;' 14
Add-Body 'Специальные: GET /api/games/sku-exists; GET /api/designers|members/email-exists; GET /api/publishers/:id/games-count; POST /api/games/:id/checkout (409 при stockAvailable=0); DELETE издательства с играми → 409.' 14
$selection.TypeParagraph()

Add-Body '3. Преобразование сетевых ошибок' 14 $true
Add-Body 'DioException не выходит за границы репозитория: guard() + mapDioError(). Иерархия ApiException: NetworkException, CancelledException, UnauthorizedException (401), ForbiddenException (403), NotFoundException (404), ConflictException (409), ValidationException (422 + errors по полям), ServerException (5xx). Интерсептор логирует метод, URL и код ответа в debug. Для GET — withRetry (до 3 попыток, только Network/Server). CancelToken отменяет устаревший find при новом запросе. Справочники publishers/genres/designers кэшируются в CatalogCache.' 14
$selection.TypeParagraph()

Add-Body '4. CORS' 14 $true
Add-Body 'Симптом: при запущенном сервере в приложении NetworkException / DioExceptionType.connectionError, в консоли браузера — сообщение CORS. Причина: origin клиента не совпал с Access-Control-Allow-Origin (клиент нужно фиксировать --web-port=5555). Устранение: запуск mock-server с --origin http://localhost:5555 и обработка OPTIONS (preflight) на сервере. После совпадения origin запросы GET/POST проходят, в Network видны XHR на /api/*.' 14
$selection.TypeParagraph()

Add-Body '5. Снимки экранов' 14 $true
Add-PictureCaption (Join-Path $screens '01_games_list.png') 'Рисунок 1. Список игр, загруженный с REST API (серверная пагинация).'
Add-PictureCaption (Join-Path $screens '02_loading.png') 'Рисунок 2. Состояние загрузки (индикатор при ожидании ответа сервера / retry).'
Add-PictureCaption (Join-Path $screens '03_error.png') 'Рисунок 3. Ошибка при остановленном сервере: понятный текст и кнопка «Повторить».'
Add-PictureCaption (Join-Path $screens '04_empty.png') 'Рисунок 4. Пустой результат поиска.'
Add-PictureCaption (Join-Path $screens '05b_form_real.png') 'Рисунок 5. Форма создания игры (данные уходят POST /api/games).'
Add-PictureCaption (Join-Path $screens '05_422.png') 'Рисунок 6. Ошибка валидации 422: поле SKU с сообщением «SKU уже занят» (ValidationException.errors).'
Add-PictureCaption (Join-Path $screens '06_409.png') 'Рисунок 7. Конфликт 409: удаление издательства со связанными играми (ConflictException).'
Add-PictureCaption (Join-Path $screens '07_network.png') 'Рисунок 8. Вкладка Network: GET /api/games с параметрами page/size/sort; при смене страницы уходит новый запрос.'

Add-Body '6. Тесты' 14 $true
Add-Body 'Модульные тесты test/api_board_game_repository_test.dart (http_mock_adapter): разбор страницы, Mapping 422→ValidationException, connectionError→NetworkException, 409→ConflictException, softDelete DELETE.' 14
$selection.TypeParagraph()

Add-Body 'Вывод: приложение ПР3 переведено на REST API через Dio без смены контрактов экранов; реализованы четыре состояния списка, обработка 422/409, интерсептор, CancelToken, retry чтения, кэш справочников и модульные тесты репозитория. Mock API и клиент согласованы по CORS и контракту коллекций.' 14

$doc.SaveAs([string]$outDoc)
$doc.Close()
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($selection) | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($doc) | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
Write-Output "Wrote $outDoc"
