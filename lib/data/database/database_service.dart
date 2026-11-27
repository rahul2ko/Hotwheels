import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'hw_garage.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // 1. Catalog Metadata Table
        await db.execute('''
          CREATE TABLE catalog_metadata (
            key TEXT PRIMARY KEY,
            value TEXT
          );
        ''');

        // 2. Master Catalog Table
        await _createCatalogTable(db, 'catalog_cars');
        await _createCatalogIndexes(db, 'catalog_cars');

        // 3. User Garage Table
        await db.execute('''
          CREATE TABLE user_garage (
            id TEXT PRIMARY KEY,
            catalog_object_id TEXT,
            name TEXT,
            manufacturer TEXT,
            casting TEXT,
            series TEXT,
            series_number TEXT,
            year INTEGER,
            collector_number TEXT,
            color TEXT,
            category TEXT,
            quantity INTEGER,
            condition TEXT,
            packaging TEXT,
            image_path TEXT,
            is_favorite INTEGER,
            notes TEXT,
            date_added TEXT
          );
        ''');
      },
    );
  }

  static Future<void> _createCatalogTable(DatabaseExecutor db, String tableName) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        objectID TEXT PRIMARY KEY,
        title TEXT,
        series TEXT,
        casting_number TEXT,
        sku TEXT,
        sku_variation TEXT,
        release_year INTEGER,
        release_date TEXT,
        model_year TEXT,
        segment TEXT,
        assortment TEXT,
        assortment_number TEXT,
        scale TEXT,
        rarity TEXT,
        base_color TEXT,
        base_color_detailed TEXT,
        wheel_type TEXT,
        model TEXT,
        oem TEXT,
        country_of_origin TEXT,
        art_director TEXT,
        casting_designer TEXT,
        mainline_index TEXT,
        series_index TEXT,
        variantGroup TEXT,
        variant_group_count TEXT,
        tags TEXT
      );
    ''');
  }

  static Future<void> _createCatalogIndexes(DatabaseExecutor db, String tableName) async {
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${tableName}_title ON $tableName(title);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${tableName}_series ON $tableName(series);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${tableName}_year ON $tableName(release_year);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${tableName}_sku ON $tableName(sku);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${tableName}_casting ON $tableName(casting_number);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_${tableName}_model ON $tableName(model);');
  }

  // Atomic Staging Swap Method for Catalog Imports
  Future<void> replaceCatalogWithStaging(List<Map<String, dynamic>> records) async {
    final db = await database;
    final String stagingTable = 'catalog_cars_staging';

    await db.transaction((txn) async {
      // Create fresh staging table
      await txn.execute('DROP TABLE IF EXISTS $stagingTable;');
      await _createCatalogTable(txn, stagingTable);

      // Insert all records into staging in batches
      final Batch batch = txn.batch();
      for (final record in records) {
        batch.insert(
          stagingTable,
          record,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);

      // Add indexes to staging table before swap
      await _createCatalogIndexes(txn, stagingTable);

      // Swap staging table to master catalog_cars atomically
      await txn.execute('DROP TABLE IF EXISTS catalog_cars;');
      await txn.execute('ALTER TABLE $stagingTable RENAME TO catalog_cars;');

      // Update Metadata
      await txn.insert(
        'catalog_metadata',
        {'key': 'record_count', 'value': records.length.toString()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'catalog_metadata',
        {'key': 'last_updated', 'value': DateTime.now().toIso8601String()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'catalog_metadata',
        {'key': 'import_status', 'value': 'success'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  // Helper Metadata getters
  Future<String?> getMetadata(String key) async {
    final db = await database;
    final res = await db.query(
      'catalog_metadata',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (res.isNotEmpty) {
      return res.first['value'] as String?;
    }
    return null;
  }

  Future<void> setMetadata(String key, String value) async {
    final db = await database;
    await db.insert(
      'catalog_metadata',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
