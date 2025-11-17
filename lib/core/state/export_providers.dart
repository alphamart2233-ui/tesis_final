import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as dr;

import '../../data/db/app_database.dart';
import 'db_providers.dart';

final allTransactionsProvider =
FutureProvider<List<(Transaction, Category)>>((ref) async {
  final db = ref.watch(databaseProvider);

  final t = db.transactions;

  final txs = await (db.select(t)
    ..orderBy([
          (tbl) => dr.OrderingTerm(
        expression: tbl.date,
        mode: dr.OrderingMode.desc,
      )
    ]))
      .get();

  final categories = await db.select(db.categories).get();
  final byId = {for (final c in categories) c.id: c};

  return [
    for (final t in txs)
      (t, byId[t.categoryId]!)
  ];
});
