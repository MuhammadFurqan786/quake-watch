import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/quake_providers.dart';
import '../providers/quake_state.dart';
import '../widgets/quake_filter_bar.dart';
import '../widgets/quake_tile.dart';

class QuakeListScreen extends ConsumerWidget {
  const QuakeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(quakeNotifierProvider);
    final visible = ref.watch(visibleQuakesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.feedTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(quakeNotifierProvider.notifier).refresh(),
            tooltip: l10n.retry,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(92),
          child: Column(
            children: [
              const QuakeFilterBar(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: SearchBar(
                  hintText: '${l10n.feedTitle}…',
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(0),
                  onChanged: (v) =>
                      ref.read(quakeQueryProvider.notifier).setSearch(v),
                ),
              ),
            ],
          ),
        ),
      ),
      body: switch (state) {
        QuakeInitial() || QuakeLoading() => const AppLoader(),
        QuakeError(:final failure) => AppMessageView(
          icon: Icons.cloud_off,
          title: _failureMessage(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => ref.read(quakeNotifierProvider.notifier).refresh(),
        ),
        QuakeSuccess(:final fromCache) => RefreshIndicator(
          onRefresh: () => ref.read(quakeNotifierProvider.notifier).refresh(),
          child: visible.isEmpty
              ? AppMessageView(
                  icon: Icons.search_off,
                  title: l10n.emptyTitle,
                  body: l10n.emptyBody,
                )
              : Column(
                  children: [
                    if (fromCache)
                      MaterialBanner(
                        content: Text(l10n.offlineBanner),
                        leading: const Icon(Icons.wifi_off),
                        actions: [
                          TextButton(
                            onPressed: () => ref
                                .read(quakeNotifierProvider.notifier)
                                .refresh(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, i) {
                          final quake = visible[i];
                          return QuakeTile(
                            quake: quake,
                            onTap: () => context.push(
                              AppRoutes.detailPath(quake.id),
                              extra: quake,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      },
    );
  }

  String _failureMessage(AppLocalizations l10n, Failure failure) =>
      switch (failure) {
        NetworkFailure() => l10n.errorNetwork,
        ServerFailure() => l10n.errorServer,
        ParsingFailure() || UnexpectedFailure() => l10n.errorUnexpected,
      };
}
