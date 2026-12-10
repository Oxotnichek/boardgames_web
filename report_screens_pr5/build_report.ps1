$ErrorActionPreference = 'Stop'
$root = 'C:\Users\Nikita\Desktop\Учебка Серяк\Pract 2'
$outDoc = Join-Path $root 'Практическая №5.docx'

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

Add-Centered 'МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ' 12
Add-Centered 'федеральное государственное бюджетное образовательное учреждение высшего образования «Российский экономический университет имени Г.В. Плеханова»' 12
Add-Centered 'Московский приборостроительный техникум' 12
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
Add-Body 'Цель работы: реализовать вход/регистрацию, разграничение прав по ролям и защиту маршрутов на клиенте; показать, что клиентская проверка — удобство интерфейса, а настоящая защита — на сервере.' 14
Add-Body 'Репозиторий: https://github.com/Oxotnichek/boardgames_web' 14
$selection.TypeParagraph()

Add-Body '1. Учётные записи (сид)' 14 $true
Add-Body 'admin / Admin123! — Администратор; staff / Staff123! — Кладовщик; member / Member123! — Участник.' 14
$selection.TypeParagraph()

Add-Body '2. Таблица прав по ролям' 14 $true
Add-Body 'Операция | Участник | Кладовщик | Админ' 14
Add-Body 'Просмотр каталога | да | да | да' 14
Add-Body 'CRUD игр и справочников | нет | да | да' 14
Add-Body 'Участники клуба (/members) | нет | да | да' 14
Add-Body 'Soft delete | нет | да | да' 14
Add-Body 'Hard delete / restore | нет | нет | да' 14
Add-Body 'Пользователи и статистика | нет | нет | да' 14
Add-Body 'Экран /my (свой профиль) | да | да | да' 14
$selection.TypeParagraph()

Add-Body '3. Жизненный цикл токена' 14 $true
Add-Body 'Вход → access (TTL, по умолчанию 15 мин) и refresh (7 суток) сохраняются в SharedPreferences (localStorage). Каждый запрос к API несёт Authorization: Bearer. При 401 (не /auth/*) клиент один раз вызывает /auth/refresh, повторяет запрос; при неудаче — logout без цикла (_authRetried, исключение путей /auth/). При старте restore() читает токены и /auth/me. Выход удаляет токены и пользователя. Неактивность 3 мин (предупреждение за 30 с); макс. сессия 8 ч с loginAt.' 14
$selection.TypeParagraph()

Add-Body '4. Почему клиентская проверка — не защита (пункт 17)' 14 $true
Add-Body 'Интерфейс скрывает кнопки по роли из объекта пользователя (в т.ч. кэш auth_user_json). Роль в браузере можно подменить: DevTools → Local Storage → auth_user_json → role=admin → на экране «Мой билет» нажать «Применить пользователя из localStorage». Кнопки администратора появляются, но токен остаётся участника: POST/DELETE с правами admin на сервере даёт 403 «Недостаточно прав». Вывод: UI можно обмануть, сервер — нельзя.' 14
$selection.TypeParagraph()

Add-Body '5. Что реализовано на оценку «5»' 14 $true
Add-Body '• Авто-refresh access-токена при 401 и повтор запроса; проверка --ttl 60.' 14
Add-Body '• Выход по неактивности 3 мин + предупреждение за 30 с (HardwareKeyboard + Listener translucent); lastActivity в localStorage.' 14
Add-Body '• Ограничение длительности сессии (8 ч от loginAt).' 14
Add-Body '• Корректный logout при неудачном refresh без зацикливания.' 14
Add-Body '• Демо подмены роли в UI и ответ 403 с сервера.' 14
Add-Body '• Тесты test/auth_roles_test.dart (≥5 проверок матрицы прав).' 14
$selection.TypeParagraph()

Add-Body '6. Снимки экранов (сделать при сдаче)' 14 $true
Add-Body 'Рисунок 1. Форма входа. Рисунок 2. Регистрация и live-проверка пароля. Рисунок 3–5. Главный/каталог под member, staff, admin. Рисунок 6. /forbidden. Рисунок 7. Предупреждение о неактивности. Рисунок 8–10. Пункт 17: localStorage, появившиеся кнопки, Network 403.' 14
$selection.TypeParagraph()

Add-Body 'Вывод: реализованы аутентификация, три роли с разным функционалом, защита маршрутов и серверная авторизация; продемонстрировано отличие «спрятано» от «запрещено».' 14

$doc.SaveAs([string]$outDoc)
$doc.Close()
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($selection) | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($doc) | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
Write-Output "Wrote $outDoc"
