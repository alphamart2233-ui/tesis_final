import 'package:drift/drift.dart';
import 'package:tesis_final/data/db/app_database.dart';

import 'notification_service.dart';

class RecurringCandidate {
  final Transaction tx;
  final String matchName;
  final double avgAmount;
  final int occurrences;

  RecurringCandidate({
    required this.tx,
    required this.matchName,
    required this.avgAmount,
    required this.occurrences,
  });
}

class RecurringService {
  final AppDatabase db;

  RecurringService(this.db);

  /// Detecta y guarda recurrente si aplica
  Future<RecurringCandidate?> detectAndStoreRecurring(Transaction tx) async {
    final candidate = await _detectRecurringInternal(tx);
    if (candidate == null) return null;
    await _saveRecurring(candidate);
    return candidate;
  }

  Future<RecurringCandidate?> _detectRecurringInternal(Transaction tx) async {
    final t = db.transactions;

    final baseText = (tx.note ?? "").toLowerCase().trim();
    if (baseText.isEmpty) return null;

    final baseWords = baseText
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3)
        .toList();
    if (baseWords.isEmpty) return null;

    final previous = await (db.select(t)
      ..where((tbl) => tbl.categoryId.equals(tx.categoryId))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]))
        .get();

    if (previous.length < 2) return null;

    int matches = 0;
    double sum = 0;
    for (final p in previous) {
      final otherText = (p.note ?? "").toLowerCase().trim();
      if (otherText.isEmpty) continue;
      final otherWords = otherText.split(RegExp(r'\s+'));
      final intersects = otherWords.toSet().intersection(baseWords.toSet());
      if (intersects.isNotEmpty) {
        matches++;
        sum += p.amount.abs();
      }
    }
    if (matches < 2) return null;

    return RecurringCandidate(
      tx: tx,
      matchName: baseWords.first,
      avgAmount: sum / matches,
      occurrences: matches,
    );
  }

  Future<void> _saveRecurring(RecurringCandidate c) async {
    final r = db.recurringExpenses;
    final existing = await (db.select(r)
      ..where((tbl) =>
      tbl.categoryId.equals(c.tx.categoryId) &
      tbl.name.equals(c.matchName)))
        .getSingleOrNull();

    if (existing == null) {
      await db.into(r).insert(
        RecurringExpensesCompanion(
          categoryId: Value(c.tx.categoryId),
          name: Value(c.matchName),
          avgAmount: Value(c.avgAmount),
          periodDays: const Value(30),
          nextDate: Value(c.tx.date.add(const Duration(days: 30))),
        ),
      );
    }  else {
  final newAvg = (existing.avgAmount + c.avgAmount) / 2;
  final newNextDate = existing.nextDate.add(Duration(days: existing.periodDays));

  await db.update(r).replace(
  existing.copyWith(
  avgAmount: newAvg,
  nextDate: newNextDate,
  ),
  );

  // ID del recurrente ya existente
  final recId = existing.id;
  final nextDate = newNextDate;

  await NotificationService.scheduleNotification(
  id: recId,
  title: 'Próximo pago: ${c.matchName}',
  body:
  'Tu suscripción de ${c.matchName} de \$${c.avgAmount.toStringAsFixed(2)} vence el ${nextDate.day}/${nextDate.month}/${nextDate.year}.',
  scheduledDate: nextDate.subtract(const Duration(days: 1)), // día antes
  );
  }
}

  /// Intenta que la transacción coincida con un recurrente existente
  Future<bool> tryMatchExistingRecurring(Transaction tx) async {
    final r = db.recurringExpenses;

    final text = (tx.note ?? "").toLowerCase().trim();
    if (text.isEmpty) return false;

    final words = text.split(RegExp(r'\s+')).where((w) => w.length >= 3).toList();
    if (words.isEmpty) return false;

    final all = await (db.select(r)
      ..where((tbl) => tbl.categoryId.equals(tx.categoryId)))
        .get();

    for (final rec in all) {
      if (!text.contains(rec.name.toLowerCase())) continue;

      final amount = tx.amount.abs();
      final avg = rec.avgAmount;
      final low = avg * 0.6;
      final high = avg * 1.4;
      if (amount < low || amount > high) continue;

      // SI coincide → actualizar
      final newAvg = (avg + amount) / 2;
      final newNext = rec.nextDate.add(Duration(days: rec.periodDays));

      await db.update(r).replace(
        rec.copyWith(
          avgAmount: newAvg,
          nextDate: newNext,
        ),
      );
      return true;
    }

    return false;
  }
}
