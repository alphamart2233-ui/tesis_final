import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tesis_final/data/db/app_database.dart';
import 'package:tesis_final/core/state/db_providers.dart';

/// Gastos recurrentes próximos a vencer (hoy + próximos 5 días)
final upcomingRecurringProvider =
FutureProvider<List<RecurringExpense>>((ref) async {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final limit = now.add(const Duration(days: 5));

  final r = db.recurringExpenses;

  final expiring = await (db.select(r)
    ..where((tbl) => tbl.nextDate.isSmallerOrEqualValue(limit)))
      .get();

  return expiring;
});
