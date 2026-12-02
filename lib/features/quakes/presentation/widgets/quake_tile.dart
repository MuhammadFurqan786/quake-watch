import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../domain/entities/quake.dart';

/// One row in the feed.
class QuakeTile extends StatelessWidget {
  const QuakeTile({required this.quake, required this.onTap, super.key});

  final Quake quake;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = SeverityColors.of(context, quake.severity);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              _MagnitudeBadge(magnitude: quake.magnitude, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quake.place,
                      style: theme.textTheme.bodyLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          DateFormat.MMMd(
                            locale,
                          ).add_Hm().format(quake.time.toLocal()),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (quake.tsunami) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Icon(
                            Icons.tsunami,
                            size: 14,
                            color: theme.colorScheme.error,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _MagnitudeBadge extends StatelessWidget {
  const _MagnitudeBadge({required this.magnitude, required this.color});

  final double magnitude;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Tinted fill rather than a solid block: the number has to stay
        // readable, and a saturated badge fights the text next to it.
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        magnitude.toStringAsFixed(1),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
