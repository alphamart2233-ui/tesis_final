import 'package:flutter/material.dart';

class UnusualSpendingHomeCard extends StatelessWidget {
  final int count;
  final double? maxFactor;
  final String? maxCategory;

  const UnusualSpendingHomeCard({
    super.key,
    required this.count,
    this.maxFactor,
    this.maxCategory,
  });

  Color _severityColor(ColorScheme scheme, double factor) {
    if (factor >= 2.0) return scheme.error;               // 🔴 fuerte
    if (factor >= 1.4) return scheme.tertiary;            // 🟠 media
    return scheme.primary;                                // 🟡 ligera
  }

  IconData _severityIcon(double factor) {
    if (factor >= 2.0) return Icons.warning_rounded;      // 🔴
    if (factor >= 1.4) return Icons.priority_high_rounded; // 🟠
    return Icons.info_rounded;                             // 🟡
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 20),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Card(
        elevation: 0.3,
        color: scheme.errorContainer.withValues(alpha: 0.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                _severityIcon(maxFactor ?? 1.0),
                size: 32,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Gastos inusuales este mes",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    if (maxCategory != null && maxFactor != null)
                      Text(
                        "Mayor irregularidad: $maxCategory (${maxFactor!.toStringAsFixed(1)}×)",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer.withValues(alpha: 0.9),
                        ),
                      ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.onErrorContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "$count",
                  style: TextStyle(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
