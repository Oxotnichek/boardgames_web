# Каталог настольных игр (Практика 2)

Тема: **настольные игры + издательства**.  
Списки с поиском, фильтрами, сортировкой, пагинацией и параметрами в URL. Данные в памяти.

## Запуск

```bash
flutter pub get
flutter run -d chrome
```

## Маршруты

- `/` — главная
- `/games?search=...&genreId=1&publisherId=4&yearFrom=2010&yearTo=2020&sort=year,desc&page=2&size=10`
- `/games/:id` — карточка игры
- `/publishers?...` — список издательств
- `/publishers/:id` — карточка издательства

## Слои

`models` → `repositories` → `state` → `screens` / `widgets`

Виджеты не обращаются к репозиторию напрямую (кроме справочника издательств в фильтре списка игр). Состояние списков — через `provider`.

## Ошибка в deleteMany (на оценку «4»)

В учебном примере было:

```dart
final i = _books.indexWhere((b) => b.id == id && !b[i].isDeleted);
```

`b` — элемент списка, у него нет оператора `[]`. Нужно проверять сам элемент:

```dart
final i = _games.indexWhere((g) => g.id == id && !g.isDeleted);
```
