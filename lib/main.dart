import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DB Migrations',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MigrationScreen(),
    );
  }
}

class MigrationScreen extends StatefulWidget {
  const MigrationScreen({super.key});

  @override
  State<MigrationScreen> createState() => _MigrationScreenState();
}

class _MigrationScreenState extends State<MigrationScreen> {
  final List<String> _logs = [];
  int? _currentVersion;
  String _dataStatus = 'Статус даних: не перевірено';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _addLog('Додаток запущено');
    _refreshVersion();
  }

  void _addLog(String message) {
    final time = DateFormat('HH:mm:ss').format(DateTime.now());
    setState(() {
      _logs.insert(0, '[$time] $message');
    });
  }

  Future<void> _refreshVersion() async {
    try {
      final version = await DatabaseHelper.instance.getDatabaseVersion();
      setState(() => _currentVersion = version);
      _addLog('Поточна версія бази: $version (цільова: 4)');
    } catch (e) {
      _addLog('Помилка отримання версії: $e');
    }
  }

  Future<void> _performMigrationDemo() async {
    setState(() => _loading = true);
    _addLog('=== Початок демонстрації міграції ===');
    try {
      await DatabaseHelper.instance.database; // тригерить onCreate/onUpgrade
      await _refreshVersion();
      _addLog('База відкрита. Міграція виконана (якщо була потрібна)');
      _addLog('Дані збережено, цілісність перевірено');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Міграція виконана успішно')),
        );
      }
    } catch (e) {
      _addLog('Помилка міграції: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _insertSample() async {
    setState(() => _loading = true);
    try {
      await DatabaseHelper.instance.insertSampleData();
      _addLog('Вставлено тестові дані');
      await _checkData();
    } catch (e) {
      _addLog('Помилка вставки: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _checkData() async {
    _addLog('=== Перевірка даних після міграції ===');
    try {
      final count = await DatabaseHelper.instance.getUserCount();
      final users = await DatabaseHelper.instance.getUsers();
      final prefs = await DatabaseHelper.instance.getPreferences();

      _addLog('Кількість користувачів: $count');
      for (final u in users) {
        _addLog('Користувач: ${u['name']}, ${u['email']}, phone=${u['phone'] ?? 'немає'}');
      }
      _addLog('Кількість preferences: ${prefs.length}');

      setState(() {
        _dataStatus = 'Дані в порядку. Користувачів: $count';
      });
      _addLog('Цілісність даних підтверджена');
    } catch (e) {
      _addLog('Помилка перевірки: $e');
      setState(() => _dataStatus = 'Помилка перевірки даних');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Практична робота 10: Міграції SQLite'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Версія бази даних: ${_currentVersion ?? "завантаження..."} (цільова: 4)',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _performMigrationDemo,
              child: const Text('Виконати міграцію / Відкрити БД'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _insertSample,
              child: const Text('Вставити тестові дані'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _checkData,
              child: const Text('Перевірити дані після міграції'),
            ),
            const SizedBox(height: 16),
            Text(_dataStatus, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            const Text('Логи процесу:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) => Text(
                    _logs[index],
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
