import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/quake_data_source.dart';
import '../../data/repositories/quake_repository_impl.dart';
import '../../domain/entities/quake.dart';
import '../../domain/entities/quake_query.dart';
import '../../domain/repositories/quake_repository.dart';
import 'quake_notifier.dart';
import 'quake_state.dart';

/// Overridden once in main() with the real instance — the standard Riverpod
/// way to inject something that can only be created asynchronously.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override this in main()'),
);

final dioProvider = Provider<Dio>((ref) => createApiClient());

/// Override this one in tests (or to run offline) with FakeQuakeDataSource.
final quakeDataSourceProvider = Provider<QuakeDataSource>(
  (ref) => UsgsQuakeDataSource(ref.watch(dioProvider)),
);

final quakeRepositoryProvider = Provider<QuakeRepository>(
  (ref) => QuakeRepositoryImpl(
    ref.watch(quakeDataSourceProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

/// The user's current filter. Changing it rebuilds the notifier.
final quakeQueryProvider = NotifierProvider<QuakeQueryNotifier, QuakeQuery>(
  QuakeQueryNotifier.new,
);

class QuakeQueryNotifier extends Notifier<QuakeQuery> {
  @override
  QuakeQuery build() => const QuakeQuery();

  void setBand(MagnitudeBand band) => state = state.copyWith(band: band);
  void setWindow(TimeWindow window) => state = state.copyWith(window: window);
  void setSearch(String search) => state = state.copyWith(search: search);
}

final quakeNotifierProvider = NotifierProvider<QuakeNotifier, QuakeState>(
  QuakeNotifier.new,
);

/// Search is applied here rather than in the notifier, so typing filters the
/// list it already has instead of hitting the network on every keystroke.
final visibleQuakesProvider = Provider<List<Quake>>((ref) {
  final state = ref.watch(quakeNotifierProvider);
  final search = ref.watch(quakeQueryProvider).search.trim().toLowerCase();
  final quakes = switch (state) {
    QuakeSuccess(:final quakes) => quakes,
    _ => const <Quake>[],
  };
  if (search.isEmpty) return quakes;
  return quakes
      .where((q) => q.place.toLowerCase().contains(search))
      .toList(growable: false);
});
