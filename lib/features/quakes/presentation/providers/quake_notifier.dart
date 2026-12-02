import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/quake.dart';
import '../../domain/entities/quake_query.dart';
import '../../domain/repositories/quake_repository.dart';
import 'quake_providers.dart';
import 'quake_state.dart';

/// Owns the feed for the current query.
///
/// On failure it falls back to the cache rather than showing an error page, so
/// a flaky connection degrades instead of blocking.
class QuakeNotifier extends Notifier<QuakeState> {
  @override
  QuakeState build() {
    // Deliberately narrow: only band and window change which feed file we
    // fetch. Watching the whole query would refetch on every search keystroke
    // and wipe the list the user is typing against.
    ref.watch(quakeQueryProvider.select((q) => (q.band, q.window)));
    Future<void>.microtask(() => load(ref.read(quakeQueryProvider)));
    return const QuakeState.loading();
  }

  QuakeRepository get _repo => ref.read(quakeRepositoryProvider);

  Future<void> load(QuakeQuery query) async {
    state = const QuakeState.loading();
    final result = await _repo.fetch(query);

    switch (result) {
      case Success<List<Quake>>(:final value):
        state = QuakeState.success(value);
      case ResultFailure<List<Quake>>(:final failure):
        final cached = await _repo.cached(query);
        state = (cached != null && cached.isNotEmpty)
            ? QuakeState.success(cached, fromCache: true)
            : QuakeState.error(failure);
    }
  }

  Future<void> refresh() => load(ref.read(quakeQueryProvider));
}
