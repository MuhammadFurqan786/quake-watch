import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/quake.dart';

class QuakeDetailScreen extends StatelessWidget {
  const QuakeDetailScreen({required this.quake, super.key});

  final Quake quake;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final color = SeverityColors.of(context, quake.severity);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.detailTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(quake.place, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          if (quake.tsunami)
            Card(
              color: theme.colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(Icons.tsunami, color: theme.colorScheme.error),
                title: Text(l10n.tsunamiWarning),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          _Row(
            label: l10n.magnitude,
            value: quake.magnitude.toStringAsFixed(1),
            valueColor: color,
          ),
          _Row(
            label: l10n.depth,
            value: l10n.depthKm(quake.depthKm.toStringAsFixed(1)),
          ),
          _Row(
            label: l10n.time,
            value: DateFormat.yMMMd(
              locale,
            ).add_Hms().format(quake.time.toLocal()),
          ),
          _Row(
            label: l10n.coordinates,
            value:
                '${quake.latitude.toStringAsFixed(3)}, '
                '${quake.longitude.toStringAsFixed(3)}',
          ),
          _Row(label: l10n.significance, value: '${quake.significance}'),
          if (quake.feltReports != null)
            _Row(label: l10n.felt, value: '${quake.feltReports}'),
          const SizedBox(height: AppSpacing.lg),
          if (quake.detailUrl.isNotEmpty)
            FilledButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(quake.detailUrl),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.openUsgs),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
