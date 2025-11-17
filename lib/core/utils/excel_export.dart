import 'package:excel/excel.dart';
import '../../data/db/app_database.dart';

Future<List<int>> generateExcel(List<(Transaction, Category)> data) async {
  final excel = Excel.createExcel();
  final sheet = excel['Transacciones'];

  // Encabezado
  sheet.appendRow([
    "Fecha",
    "Categoría",
    "Tipo",
    "Descripción",
    "Monto"
  ]);

  for (final (t, c) in data) {
    sheet.appendRow([
      t.date.toIso8601String(),
      c.name,
      c.type,
      t.note ?? '',
      t.amount,
    ]);
  }

  return excel.encode()!;
}
