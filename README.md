# Каталог настольных игр (Практика 2–3)

Flutter Web: списки, поиск, фильтры, пагинация, формы, валидация и связи сущностей.  
Данные в `SharedPreferences` (localStorage), ключи `*_v1`.

## Сущности и связи

| Сущность | Связи |
|----------|--------|
| **BoardGame** | M:1 Publisher, M:N Genre, M:N Designer |
| **Designer** | M:N BoardGame |
| **Genre** | M:N BoardGame |
| **Publisher** | 1:N BoardGame |
| **ClubMember** | 1:1 MembershipCard |

## Запуск

```bash
flutter pub get
flutter run -d chrome
```

## Маршруты

- `/games`, `/games/new`, `/games/:id`, `/games/:id/edit`
- `/designers`, `/genres`, `/publishers`, `/members` — аналогично

## ПР3: что реализовано

- CRUD + списки с поиском/фильтрами/пагинацией/soft-hard delete для всех пяти сущностей
- `toJson` / `fromJson`, persistent-репозитории
- Валидаторы в `lib/validation/validators.dart`
- Связи в форме игры: dropdown издательства, chips жанров и дизайнеров
- Каскад: при выборе издательства сужается список дизайнеров
- Уникальность SKU и e-mail
- Запрет удаления издательства со связанными играми
- `PopScope` — предупреждение о несохранённых изменениях
- Форма участника с вложенным билетом

Репозиторий: https://github.com/Oxotnichek/boardgames_web
