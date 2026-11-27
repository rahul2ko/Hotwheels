import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:csv/csv.dart';
import '../database/database_service.dart';
import '../models/catalog_model.dart';

class CatalogRepository {
  static const String csvUrl =
      'https://raw.githubusercontent.com/rabernethy/HotWheelsCompleteList/main/hotwheels_catalog.csv';

  final DatabaseService _dbService = DatabaseService.instance;

  Future<bool> hasLocalCatalog() async {
    final status = await _dbService.getMetadata('import_status');
    final countStr = await _dbService.getMetadata('record_count');
    if (status == 'success' && countStr != null) {
      final count = int.tryParse(countStr) ?? 0;
      return count > 0;
    }
    return false;
  }

  Future<Map<String, String>> getCatalogStats() async {
    final count = await _dbService.getMetadata('record_count') ?? '0';
    final lastUpdated = await _dbService.getMetadata('last_updated') ?? 'Never';
    final status = await _dbService.getMetadata('import_status') ?? 'Not Started';
    return {
      'record_count': count,
      'last_updated': lastUpdated,
      'import_status': status,
    };
  }

  Future<int> downloadAndImportCatalog({
    void Function(int imported, int total, String status)? onProgress,
  }) async {
    try {
      onProgress?.call(0, 0, 'Downloading catalog from GitHub...');

      final response = await http.get(Uri.parse(csvUrl));
      if (response.statusCode != 200) {
        throw Exception('Failed to download CSV: HTTP ${response.statusCode}');
      }

      onProgress?.call(0, 0, 'Parsing CSV catalog records...');

      final String csvText = utf8.decode(response.bodyBytes);
      final List<List<dynamic>> rows = const CsvToListConverter(
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(csvText);

      if (rows.isEmpty) {
        throw Exception('Downloaded CSV file is empty');
      }

      // First row is header
      final dataRows = rows.skip(1).toList();
      final totalRecords = dataRows.length;

      onProgress?.call(0, totalRecords, 'Importing $totalRecords records into local database...');

      final List<Map<String, dynamic>> records = [];
      for (int i = 0; i < dataRows.length; i++) {
        final row = dataRows[i];
        if (row.isEmpty || (row.length == 1 && row[0].toString().trim().isEmpty)) {
          continue;
        }
        final model = CatalogModel.fromCsvRow(row);
        records.add(model.toMap());

        if (i % 2500 == 0 || i == dataRows.length - 1) {
          onProgress?.call(i + 1, totalRecords, 'Processing records ${i + 1} / $totalRecords...');
        }
      }

      onProgress?.call(records.length, totalRecords, 'Finalizing database index swap...');

      await _dbService.replaceCatalogWithStaging(records);

      onProgress?.call(records.length, totalRecords, 'Catalog import completed successfully!');
      return records.length;
    } catch (e) {
      await _dbService.setMetadata('import_status', 'failed');
      rethrow;
    }
  }

  // Paginated and Filtered Local Master Catalog Search
  Future<List<CatalogModel>> searchCatalog({
    required String query,
    String? category,
    int? year,
    String? series,
    int limit = 30,
    int offset = 0,
  }) async {
    final db = await _dbService.database;

    final List<String> whereClauses = [];
    final List<dynamic> whereArgs = [];

    if (query.trim().isNotEmpty) {
      final q = '%${query.trim().toLowerCase()}%';
      whereClauses.add('''
        (LOWER(title) LIKE ? OR
         LOWER(series) LIKE ? OR
         LOWER(model) LIKE ? OR
         LOWER(oem) LIKE ? OR
         LOWER(sku) LIKE ? OR
         LOWER(casting_number) LIKE ? OR
         LOWER(tags) LIKE ?)
      ''');
      whereArgs.addAll([q, q, q, q, q, q, q]);
    }

    if (year != null && year > 0) {
      whereClauses.add('release_year = ?');
      whereArgs.add(year);
    }

    if (series != null && series.isNotEmpty && series != 'All') {
      whereClauses.add('LOWER(series) LIKE ?');
      whereArgs.add('%${series.toLowerCase()}%');
    }

    if (category != null && category.isNotEmpty && category != 'All') {
      final cat = category.toLowerCase();
      if (cat == 'th') {
        whereClauses.add('(LOWER(rarity) LIKE ? OR LOWER(title) LIKE ? OR LOWER(tags) LIKE ?)');
        whereArgs.addAll(['%th%', '%th%', '%treasure hunt%']);
      } else if (cat == 'premium') {
        whereClauses.add('(LOWER(assortment) LIKE ? OR LOWER(segment) LIKE ?)');
        whereArgs.addAll(['%premium%', '%premium%']);
      } else if (cat == 'mainline') {
        whereClauses.add('(LOWER(assortment) LIKE ? OR LOWER(segment) LIKE ?)');
        whereArgs.addAll(['%mainline%', '%hot wheels%']);
      }
    }

    final whereString =
        whereClauses.isNotEmpty ? 'WHERE ${whereClauses.join(' AND ')}' : '';

    final sql = '''
      SELECT * FROM catalog_cars
      $whereString
      ORDER BY release_year DESC, title ASC
      LIMIT ? OFFSET ?
    ''';

    whereArgs.add(limit);
    whereArgs.add(offset);

    final List<Map<String, dynamic>> maps = await db.rawQuery(sql, whereArgs);
    return maps.map((map) => CatalogModel.fromMap(map)).toList();
  }

  // Dynamic filter helpers
  Future<List<int>> getUniqueYears() async {
    final db = await _dbService.database;
    final res = await db.rawQuery('''
      SELECT DISTINCT release_year FROM catalog_cars
      WHERE release_year > 0
      ORDER BY release_year DESC
    ''');
    return res.map((r) => r['release_year'] as int).toList();
  }

  Future<List<String>> getUniqueSeries() async {
    final db = await _dbService.database;
    final res = await db.rawQuery('''
      SELECT DISTINCT series FROM catalog_cars
      WHERE series IS NOT NULL AND series != ''
      ORDER BY series ASC
      LIMIT 100
    ''');
    return res.map((r) => r['series'] as String).toList();
  }
}
