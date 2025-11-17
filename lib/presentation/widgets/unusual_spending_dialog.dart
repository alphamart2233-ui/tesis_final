import 'package:flutter/material.dart';

class UnusualSpendingDialog extends StatelessWidget {
  final String category;
  final double amount;
  final double mean;
  final double factor;

  const UnusualSpendingDialog({
    super.key,
    required this.category,
    required this.amount,
    required this.mean,
    required this.factor,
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
            Icon(Icons.warning_rounded,
                size: 48,
                color: scheme.error),

            const SizedBox(height: 12),

            Text(
              "Gasto inusual detectado",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "En la categoría **$category**, hiciste un gasto de **\$${amount.toStringAsFixed(2)}**.\n\n"
                  "Esto es aproximadamente **${factor.toStringAsFixed(1)}×** tu promedio del mes "
                  "(**${mean.toStringAsFixed(2)}**).",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text("Entendido"),
            )
          ],
        ),
      ),
    );
  }
}
