import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('soscidade.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE chamados(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT UNIQUE,
        descricao TEXT,
        categoria TEXT,
        prioridade TEXT,
        bairro TEXT,
        responsavel TEXT,
        status TEXT,
        data TEXT,
        imagens TEXT,
        latitude REAL DEFAULT -23.5505,
        longitude REAL DEFAULT -46.6333,
        favorito INTEGER DEFAULT 0,
        sincronizado INTEGER DEFAULT 0,
        origem TEXT DEFAULT 'app'
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _addColumnIfMissing(
        db,
        'chamados',
        'latitude',
        'REAL DEFAULT -23.5505',
      );
      await _addColumnIfMissing(
        db,
        'chamados',
        'longitude',
        'REAL DEFAULT -46.6333',
      );
      await _addColumnIfMissing(
        db,
        'chamados',
        'favorito',
        'INTEGER DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        'chamados',
        'sincronizado',
        'INTEGER DEFAULT 0',
      );
      await _addColumnIfMissing(
        db,
        'chamados',
        'origem',
        "TEXT DEFAULT 'app'",
      );
    }
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final exists = info.any((row) => row['name'] == column);

    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }
}
