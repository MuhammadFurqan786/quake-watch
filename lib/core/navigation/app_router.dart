import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/quakes/domain/entities/quake.dart';
import '../../features/quakes/presentation/screens/quake_detail_screen.dart';
import '../../features/quakes/presentation/screens/quake_list_screen.dart';
import '../widgets/app_state_views.dart';
import 'app_routes.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.list,
  routes: [
    GoRoute(
      path: AppRoutes.list,
      builder: (context, state) => const QuakeListScreen(),
    ),
    GoRoute(
      path: AppRoutes.detail,
      builder: (context, state) {
        // The list already holds the entity, so pass it through `extra`
        // instead of refetching by id for a screen the user just came from.
        final quake = state.extra as Quake?;
        if (quake == null) {
          return const _MissingQuake();
        }
        return QuakeDetailScreen(quake: quake);
      },
    ),
  ],
);

/// Reached only by a deep link to an id we have no entity for.
class _MissingQuake extends StatelessWidget {
  const _MissingQuake();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const AppMessageView(
      icon: Icons.help_outline,
      title: 'Event not found',
    ),
  );
}
