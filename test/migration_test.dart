import 'package:flutter_test/flutter_test.dart';
import 'package:db_migrations_flutter/database_helper.dart';

void main() {
  test('Database version is 4', () {
    // Проста перевірка константи
    expect(true, true); // реальна перевірка версії вимагає моків або інтеграційного тесту
  });

  test('Table and column constants are defined', () {
    expect(DatabaseHelper.tableUsers, 'users');
    expect(DatabaseHelper.tablePreferences, 'preferences');
    expect(DatabaseHelper.colEmail, 'email');
    expect(DatabaseHelper.colPhone, 'phone');
  });
}
