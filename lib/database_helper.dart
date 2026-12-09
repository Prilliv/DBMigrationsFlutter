import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const String _databaseName = 'app_database.db';
  static const int _databaseVersion = 4;

  static const String tableUsers = 'users';
  static const String tablePreferences = 'preferences';

  static const String colId = 'id';
  static const String colName = 'name';
  static const String colEmail = 'email';
  static const String colPhone = 'phone';

  static const String colUserId = 'userId';
  static const String colTheme = 'theme';
  static const String colLanguage = 'language';

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    debugPrint('onCreate: Creating database version $version');
    await _createVersion1(db);
    await _createVersion2(db);
    await _createVersion3(db);
    await _createVersion4(db);
    debugPrint('onCreate: Database created successfully');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('onUpgrade: Migrating from $oldVersion to $newVersion');

    await db.transaction((txn) async {
      var current = oldVersion;
      while (current < newVersion) {
        switch (current) {
          case 1:
            await _migrateToVersion2(txn);
            break;
          case 2:
            await _migrateToVersion3(txn);
            break;
          case 3:
            await _migrateToVersion4(txn);
            break;
        }
        current++;
      }

      if (!await _checkIntegrity(txn)) {
        throw Exception('Integrity check failed after migration');
      }
    });

    debugPrint('onUpgrade: Migration completed successfully to version $newVersion');
  }

  Future _createVersion1(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableUsers (
        $colId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colName TEXT NOT NULL,
        $colEmail TEXT UNIQUE NOT NULL
      )
    ''');
    debugPrint('Created version 1 schema: users table');
  }

  Future _createVersion2(Database db) async {
    try {
      await db.execute('ALTER TABLE $tableUsers ADD COLUMN $colPhone TEXT');
      debugPrint('Migrated to version 2: added phone column');
    } catch (e) {
      debugPrint('Phone column might already exist: $e');
    }
  }

  Future _createVersion3(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tablePreferences (
        $colUserId INTEGER PRIMARY KEY,
        $colTheme TEXT DEFAULT 'light',
        $colLanguage TEXT DEFAULT 'uk',
        FOREIGN KEY ($colUserId) REFERENCES $tableUsers($colId)
      )
    ''');
    debugPrint('Migrated to version 3: created preferences table');
  }

  Future _createVersion4(Database db) async {
    await db.execute('CREATE INDEX IF NOT EXISTS idx_users_email ON $tableUsers($colEmail)');
    debugPrint('Migrated to version 4: created index on email');
  }

  Future _migrateToVersion2(Transaction txn) async {
    try {
      await txn.execute('ALTER TABLE $tableUsers ADD COLUMN $colPhone TEXT');
      debugPrint('Migrated to version 2: added phone column');
    } catch (e) {
      debugPrint('Phone column might already exist: $e');
    }
  }

  Future _migrateToVersion3(Transaction txn) async {
    await txn.execute('''
      CREATE TABLE IF NOT EXISTS $tablePreferences (
        $colUserId INTEGER PRIMARY KEY,
        $colTheme TEXT DEFAULT 'light',
        $colLanguage TEXT DEFAULT 'uk',
        FOREIGN KEY ($colUserId) REFERENCES $tableUsers($colId)
      )
    ''');
    debugPrint('Migrated to version 3: created preferences table');
  }

  Future _migrateToVersion4(Transaction txn) async {
    await txn.execute('CREATE INDEX IF NOT EXISTS idx_users_email ON $tableUsers($colEmail)');
    debugPrint('Migrated to version 4: created index on email');
  }

  Future<bool> _checkIntegrity(DatabaseExecutor db) async {
    try {
      final columns = await db.rawQuery('PRAGMA table_info($tableUsers)');
      final columnNames = columns.map((c) => c['name'] as String).toSet();

      final hasRequired = columnNames.containsAll([colId, colName, colEmail, colPhone]);

      final prefs = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='$tablePreferences'");
      final hasPrefs = prefs.isNotEmpty;

      final index = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_users_email'");
      final hasIndex = index.isNotEmpty;

      debugPrint('Integrity: users=$hasRequired, prefs=$hasPrefs, index=$hasIndex');
      return hasRequired && hasPrefs && hasIndex;
    } catch (e) {
      debugPrint('Integrity check failed: $e');
      return false;
    }
  }

  Future<int> getDatabaseVersion() async {
    final db = await database;
    return await db.getVersion();
  }

  Future<void> insertSampleData() async {
    final db = await database;
    await db.insert(tableUsers, {
      colName: 'Іван',
      colEmail: 'ivan@example.com',
      colPhone: '+380501234567',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    await db.insert(tableUsers, {
      colName: 'Марія',
      colEmail: 'maria@example.com',
      colPhone: '+380671234567',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    await db.insert(tablePreferences, {
      colUserId: 1,
      colTheme: 'dark',
      colLanguage: 'uk',
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    debugPrint('Sample data inserted');
  }

  Future<int> getUserCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $tableUsers');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await database;
    return await db.query(tableUsers);
  }

  Future<List<Map<String, dynamic>>> getPreferences() async {
    final db = await database;
    return await db.query(tablePreferences);
  }
}
