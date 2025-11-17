// lib/core/state/import_providers.dart
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as dr;

import '../../data/db/app_database.dart';
import '../state/db_providers.dart';

/// Provider del servicio de importación
final importServiceProvider = Provider<ImportService>((ref) {
  final db = ref.watch(databaseProvider);
  return ImportService(db);
});

class ImportService {
  final AppDatabase db;
  ImportService(this.db);

  /// ----------- IMPORT CSV / EXCEL -------------
  Future<int> importFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'csv'],
    );

    if (result == null) return 0;

    final file = File(result.files.single.path!);

    if (file.path.endsWith('.csv')) {
      return await _importCsv(file);
    } else {
      return await _importExcel(file);
    }
  }

  /// ----------- CSV -------------
  Future<int> _importCsv(File file) async {
    final lines = await file.readAsLines();
    if (lines.isEmpty) return 0;

    // Salta cabecera
    final rows = lines.skip(1);

    int count = 0;

    for (final line in rows) {
      final cells = line.split(',');

      if (cells.length < 3) continue;

      final dateStr = cells[0].trim();
      final category = cells[1].trim();
      final amountStr = cells[2].trim();
      final noteStr = cells.length > 3 ? cells[3].trim() : null;

      final date = DateTime.tryParse(dateStr);
      final amount = double.tryParse(amountStr);

      if (date == null || amount == null) continue;

      // Obtener / crear categoría
      final catId = await _ensureCategory(category);

      await db.insertTransaction(
        TransactionsCompanion.insert(
          amount: amount,
          date: date,
          categoryId: catId,
          note: dr.Value(noteStr), // <-- CORREGIDO
        ),
      );

      count++;
    }

    return count;
  }

  /// ----------- EXCEL -------------
  Future<int> _importExcel(File file) async {
    final bytes = file.readAsBytesSync();
    final excel = Excel.decodeBytes(bytes);

    int count = 0;

    for (final table in excel.tables.keys) {
      final sheet = excel.tables[table];
      if (sheet == null) continue;

      for (int i = 1; i < sheet.rows.length; i++) {
        final row = sheet.rows[i];
        if (row.length < 3) continue;

        final dateStr = row[0]?.value.toString();
        final category = row[1]?.value.toString();
        final amountStr = row[2]?.value.toString();
        final noteStr = row.length > 3 ? row[3]?.value.toString() : null;

        if (dateStr == null || category == null || amountStr == null) continue;

        final date = DateTime.tryParse(dateStr);
        final amount = double.tryParse(amountStr);

        if (date == null || amount == null) continue;

        final catId = await _ensureCategory(category);

        await db.insertTransaction(
          TransactionsCompanion.insert(
            amount: amount,
            date: date,
            categoryId: catId,
            note: dr.Value(noteStr), // <-- CORREGIDO
          ),
        );

        count++;
      }
    }

    return count;
  }

  /// Crear categoría si no existe
  Future<int> _ensureCategory(String name) async {
    final existing = await (db.select(db.categories)
      ..where((c) => c.name.equals(name)))
        .getSingleOrNull();

    if (existing != null) return existing.id;

    return await db.insertCategory(
      CategoriesCompanion.insert(
        name: name,
        type: 'expense',
      ),
    );
  }
}
