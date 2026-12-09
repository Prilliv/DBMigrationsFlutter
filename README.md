# Практична робота 10: Міграції SQLite (Flutter)

Реалізація на **Dart + Flutter** з пакетом `sqflite`.

## Що реалізовано

### 1. Система міграцій
- Версії бази 1–4
- `onCreate` створює повну схему
- `onUpgrade` виконує покрокову міграцію з будь-якої версії
- Логування процесу

### 2. Backwards compatibility
- Збереження даних (`ALTER TABLE`, `CREATE IF NOT EXISTS`)
- Перевірка цілісності після міграції
- Транзакції (автоматичний rollback при помилці)
- Базові тести

### 3. UI тестування
- Відображення поточної версії бази
- Кнопки: міграція, вставка даних, перевірка даних
- Логи процесу в реальному часі

## Як зібрати APK

### Вимоги
- Flutter SDK (3.16+)
- Android SDK

### Команди

```bash
cd DBMigrationsFlutter
flutter pub get
flutter build apk --release
```

APK буде тут:
```
build/app/outputs/flutter-apk/app-release.apk
```

Debug-версія:
```bash
flutter build apk --debug
```

Запуск на пристрої/емуляторі:
```bash
flutter run
```

## Структура схеми

- **v1**: таблиця `users` (id, name, email)
- **v2**: додано поле `phone`
- **v3**: таблиця `preferences`
- **v4**: індекс `idx_users_email`

## Тестування міграцій

Щоб перевірити міграцію зі старої версії — тимчасово зменшіть `_databaseVersion` у `database_helper.dart`, запустіть додаток, потім поверніть версію 4 і перезапустіть.
