$ErrorActionPreference = 'Stop'
$root = 'C:\Users\Nikita\Desktop\Учебка Серяк\Pract 2'
$screens = Join-Path $root 'report_screens_pr5'
$outDoc = Join-Path $root 'Практическая №5.docx'

Get-Process WINWORD -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500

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
$selection.InsertBreak(7)

Add-Body 'Практическая работа 5.' 16 $true
Add-Body 'Аутентификация, роли и защита маршрутов' 16 $true
$selection.TypeParagraph()
Add-Body 'Цель работы: реализовать вход и регистрацию, разграничение прав по ролям и защиту маршрутов на клиенте; показать, что клиентская проверка — удобство интерфейса, а настоящая защита выполняется на сервере.' 14
Add-Body 'Репозиторий: https://github.com/Oxotnichek/boardgames_web' 14
Add-Body 'Тема: каталог настольных игр (роли member / staff / admin).' 14
$selection.TypeParagraph()

Add-Body '1. Учётные записи' 14 $true
Add-Body 'admin / Admin123! — Администратор; staff / Staff123! — Кладовщик; member / Member123! — Участник.' 14
$selection.TypeParagraph()

Add-Body '2. Таблица прав по ролям' 14 $true
Add-Body 'Операция | Участник | Кладовщик | Админ' 14
Add-Body 'Просмотр каталога | да | да | да' 14
Add-Body 'CRUD игр и справочников | нет | да | да' 14
Add-Body 'Раздел участников клуба | нет | да | да' 14
Add-Body 'Soft delete | нет | да | да' 14
Add-Body 'Hard delete / restore | нет | нет | да' 14
Add-Body 'Пользователи и статистика | нет | нет | да' 14
Add-Body 'Экран /my | да | да | да' 14
$selection.TypeParagraph()

Add-Body '3. Жизненный цикл токена' 14 $true
Add-Body 'После входа access-токен (TTL, по умолчанию 15 мин) и refresh-токен (7 суток) сохраняются в SharedPreferences (localStorage). Запросы к API уходят с заголовком Authorization: Bearer. При ответе 401 (кроме путей /auth/) клиент один раз обновляет токен через /auth/refresh и повторяет запрос; при неудаче выполняется logout без цикла (флаг _authRetried). При старте приложения restore() восстанавливает сессию. Выход удаляет токены. Неактивность 3 минуты (предупреждение за 30 с); максимальная длительность сессии — 8 часов от момента входа.' 14
$selection.TypeParagraph()

Add-Body '4. Почему клиентская проверка не является защитой (пункт 17)' 14 $true
Add-Body 'Роль в интерфейсе берётся из объекта пользователя (в том числе из ключа flutter.auth_user_json в localStorage). Её можно подменить в DevTools: поставить role=admin и нажать «Применить пользователя из localStorage» на экране «Мой билет». Кнопки администратора появляются, но access-токен остаётся токеном участника. Любая привилегированная операция (например hard delete) на сервере отклоняется с кодом 403 и сообщением «Недостаточно прав». Вывод: UI можно обмануть, сервер — нельзя.' 14
$selection.TypeParagraph()

Add-Body '5. Снимки экранов' 14 $true
Add-PictureCaption (Join-Path $screens '01_login.png') 'Рисунок 1. Форма входа.'
Add-PictureCaption (Join-Path $screens '02_register.png') 'Рисунок 2. Регистрация: live-проверка пароля (длина, цифра, спецсимвол).'
Add-PictureCaption (Join-Path $screens '03_member.png') 'Рисунок 3. Роль «Участник»: только просмотр, без FAB и опасных действий.'
Add-PictureCaption (Join-Path $screens '04_staff.png') 'Рисунок 4. Роль «Кладовщик»: CRUD и soft delete, есть «Добавить».'
Add-PictureCaption (Join-Path $screens '05_admin.png') 'Рисунок 5. Роль «Администратор»: hard delete и доступ к /admin.'
Add-PictureCaption (Join-Path $screens '06_forbidden.png') 'Рисунок 6. Экран отказа при открытии чужого маршрута (/admin/users).'
Add-PictureCaption (Join-Path $screens '07_inactivity.png') 'Рисунок 7. Предупреждение о завершении сессии по неактивности.'
Add-PictureCaption (Join-Path $screens '08_point17.png') 'Рисунок 8. Пункт 17: подмена роли в localStorage, кнопки admin в UI, ответ сервера 403.'

Add-Body '6. Реализация на оценку «5»' 14 $true
Add-Body 'Автообновление access-токена при 401; выход по неактивности (3 мин + предупреждение за 30 с); ограничение длительности сессии; корректный logout без зацикливания refresh; демонстрация пункта 17; модульные тесты матрицы прав (test/auth_roles_test.dart).' 14
$selection.TypeParagraph()

Add-Body 'Вывод: реализованы аутентификация, три роли с различающимся функционалом, защита маршрутов и серверная авторизация; показано отличие «спрятано в UI» от «запрещено на сервере».' 14

$doc.SaveAs([string]$outDoc)
$doc.Close()
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($selection) | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($doc) | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
Write-Output "Wrote $outDoc"
Get-Item $outDoc | Format-List Name, Length, LastWriteTime
