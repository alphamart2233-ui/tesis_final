import 'package:flutter/material.dart';

class RecurringDetectedDialog extends StatelessWidget {
  final String name;
  final double amount;
  final double avg;
  final int occurrences;

  const RecurringDetectedDialog({
    super.key,
    required this.name,
    required this.amount,
    required this.avg,
    required this.occurrences,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.autorenew_rounded,
                size: 48, color: scheme.primary),

            const SizedBox(height: 12),

            Text(
              "Posible gasto recurrente",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "Detectamos que este gasto (${name}) aparece en "
                  "$occurrences meses.\n\n"
                  "Monto promedio: \$${avg.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Entendido"),
            )
          ],
        ),
      ),
    );
  }
}
