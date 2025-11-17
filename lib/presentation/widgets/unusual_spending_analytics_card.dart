//lib/presentation/widgets/unusual_spending_analytics_card.dart
import 'package:flutter/material.dart';
import 'package:tesis_final/domain/services/unusual_spending_service.dart';

class UnusualSpendingAnalyticsCard extends StatelessWidget {
  final List<UnusualTransaction> items;

  const UnusualSpendingAnalyticsCard({
    super.key,
    required this.items,
  });

  Color _severityColor(ColorScheme scheme, double factor) {
    if (factor >= 2.0) return scheme.error;            // 🔴 fuerte
    if (factor >= 1.4) return scheme.tertiary;         // 🟠 media
    return scheme.primary;                             // 🟡 leve
  }

  IconData _severityIcon(double factor) {
    if (factor >= 2.0) return Icons.warning_rounded;   // 🔴
    if (factor >= 1.4) return Icons.priority_high;     // 🟠
    return Icons.info_rounded;                         // 🟡
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (items.isEmpty) {
      return Card(
        elevation: 0.3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: scheme.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "No se detectaron gastos inusuales este mes 🎯",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (_, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: child,
          ),
        );
      },
      child: Card(
        elevation: 0.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: scheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Gastos inusuales del mes",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...items.map((u) {
                final color = _severityColor(scheme, u.factor);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(_severityIcon(u.factor),
                            color: color, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                u.category.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Gastaste ${u.amount.toStringAsFixed(2)} "
                                    "(promedio ${u.categoryMean.toStringAsFixed(2)})",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${u.factor.toStringAsFixed(1)}×",
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
