import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/quake_query.dart';
import '../providers/quake_providers.dart';

class QuakeFilterBar extends ConsumerWidget {
  const QuakeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final query = ref.watch(quakeQueryProvider);

    String windowLabel(TimeWindow w) => switch (w) {
      TimeWindow.hour => l10n.windowHour,
      TimeWindow.day => l10n.windowDay,
      TimeWindow.week => l10n.windowWeek,
      TimeWindow.month => l10n.windowMonth,
    };

    String bandLabel(MagnitudeBand b) => switch (b) {
      MagnitudeBand.all => 'All',
      MagnitudeBand.m15 => 'M1.0+',
      MagnitudeBand.m25 => 'M2.5+',
      MagnitudeBand.m45 => 'M4.5+',
      MagnitudeBand.significant => 'Significant',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          for (final w in TimeWindow.values) ...[
            ChoiceChip(
              label: Text(windowLabel(w)),
              selected: query.window == w,
              onSelected: (_) =>
                  ref.read(quakeQueryProvider.notifier).setWindow(w),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          const _Divider(),
          for (final b in MagnitudeBand.values) ...[
            ChoiceChip(
              label: Text(bandLabel(b)),
              selected: query.band == b,
              onSelected: (_) =>
                  ref.read(quakeQueryProvider.notifier).setBand(b),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    child: SizedBox(
      height: 24,
      child: VerticalDivider(
        width: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    ),
  );
}
