// lib/domain/services/unusual_spending_service.dart
import 'package:drift/drift.dart';
import 'package:tesis_final/data/db/app_database.dart';

/// Resultado de un gasto inusual
class UnusualTransaction {
  final Transaction tx;
  final Category category;

  /// Monto del gasto como positivo
  final double amount;

  /// Promedio dentro del mes para esa categoría
  final double categoryMean;

  /// Extra (no usamos en UI)
  final double categoryStdDev;
  final double zScore;

  const UnusualTransaction({
    required this.tx,
    required this.category,
    required this.amount,
    required this.categoryMean,
    required this.categoryStdDev,
    required this.zScore,
  });

  double get factor => categoryMean == 0 ? 0 : amount / categoryMean;
}

class _Sample {
  final Transaction tx;
  final Category category;
  final double amount;

  _Sample({
    required this.tx,
    required this.category,
    required this.amount,
  });
}

/// Servicio principal
class UnusualSpendingService {
  final AppDatabase db;

  const UnusualSpendingService(this.db);

  /// Detección de gastos inusuales en TODO el mes (para AnalyticsScreen)
  Future<List<UnusualTransaction>> findUnusualExpensesForMonth(
      DateTime month, {
        int minCountPerCategory = 3,
        double minAmount = 5.0,
        double factorThreshold = 1.4,
      }) async {
    final from = DateTime(month.year, month.month, 1);
    final to = DateTime(month.year, month.month + 1, 1);

    final t = db.transactions;
    final c = db.categories;

    final joinedQuery = db.select(t).join([
      leftOuterJoin(c, c.id.equalsExp(t.categoryId)),
    ]);

    final rows = await joinedQuery.get();

    final Map<int, List<_Sample>> samplesByCat = {};

    for (final row in rows) {
      final tx = row.readTable(t);
      final cat = row.readTable(c);

      if (cat.id == null) continue;

      if (tx.date.isBefore(from) || !tx.date.isBefore(to)) {
        continue;
      }

      final amountPos = tx.amount.abs().toDouble();
      if (amountPos < minAmount) continue;

      samplesByCat.putIfAbsent(cat.id!, () => []).add(
        _Sample(tx: tx, category: cat, amount: amountPos),
      );
    }

    final List<UnusualTransaction> result = [];

    samplesByCat.forEach((catId, samples) {
      if (samples.length < minCountPerCategory) return;

      double sum = 0;
      for (final s in samples) sum += s.amount;
      final mean = sum / samples.length;

      for (final s in samples) {
        final factor = mean == 0 ? 0 : s.amount / mean;

        if (factor >= factorThreshold) {
          result.add(
            UnusualTransaction(
              tx: s.tx,
              category: s.category,
              amount: s.amount,
              categoryMean: mean,
              categoryStdDev: 0,
              zScore: 0,
            ),
          );
        }
      }
    });

    result.sort((a, b) => b.factor.compareTo(a.factor));
    return result;
  }

  /// Detección de un SOLO gasto recién guardado (para AddTransactionScreen)
  Future<UnusualTransaction?> checkSingleExpenseUnusual(
      Transaction tx, {
        double minAmount = 5.0,
        int minCountPerCategory = 3,
        double factorThreshold = 1.4,
      }) async {
    final month = DateTime(tx.date.year, tx.date.month);
    final from = DateTime(month.year, month.month, 1);
    final to = DateTime(month.year, month.month + 1, 1);

    final t = db.transactions;
    final c = db.categories;

    final catRow = await (db.select(c)
      ..where((tbl) => tbl.id.equals(tx.categoryId)))
        .getSingleOrNull();

    if (catRow == null) return null;

    final rows = await (db.select(t)
      ..where((tbl) =>
      tbl.categoryId.equals(tx.categoryId) &
      tbl.date.isBetweenValues(from, to)))
        .get();

    final amounts = rows
        .map((r) => r.amount.abs().toDouble())
        .where((a) => a >= minAmount)
        .toList();

    if (amounts.length < minCountPerCategory) return null;

    final mean = amounts.reduce((a, b) => a + b) / amounts.length;

    final amountPos = tx.amount.abs().toDouble();
    final factor = mean == 0 ? 0 : amountPos / mean;

    if (factor >= factorThreshold) {
      return UnusualTransaction(
        tx: tx,
        category: catRow,
        amount: amountPos,
        categoryMean: mean,
        categoryStdDev: 0,
        zScore: 0,
      );
    }

    return null;
  }
}
