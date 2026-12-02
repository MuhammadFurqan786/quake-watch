import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quake_watch/core/error/failure.dart';
import 'package:quake_watch/core/error/result.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake_query.dart';
import 'package:quake_watch/features/quakes/domain/repositories/quake_repository.dart';
import 'package:quake_watch/features/quakes/presentation/providers/quake_providers.dart';
import 'package:quake_watch/features/quakes/presentation/providers/quake_state.dart';

final _quake = Quake(
  id: 'a',
  magnitude: 5.5,
  place: 'Test Ridge',
  time: DateTime.utc(2026, 6, 1),
  depthKm: 12,
  latitude: 1,
  longitude: 2,
  tsunami: false,
  significance: 100,
  detailUrl: '',
);

class _StubRepository implements QuakeRepository {
  _StubRepository({required this.result, this.cache});

  final Result<List<Quake>> result;
  final List<Quake>? cache;

  @override
  Future<Result<List<Quake>>> fetch(QuakeQuery query) async => result;

  @override
  Future<List<Quake>?> cached(QuakeQuery query) async => cache;
}

ProviderContainer _container(QuakeRepository repo) {
  final container = ProviderContainer(
    overrides: [quakeRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('starts in loading', () {
    final container = _container(
      _StubRepository(result: Result.success([_quake])),
    );
    expect(container.read(quakeNotifierProvider), isA<QuakeLoading>());
  });

  test('a successful fetch produces a live success state', () async {
    final container = _container(
      _StubRepository(result: Result.success([_quake])),
    );
    container.read(quakeNotifierProvider);
    await container.read(quakeNotifierProvider.notifier).refresh();

    final state = container.read(quakeNotifierProvider);
    expect(state, isA<QuakeSuccess>());
    expect((state as QuakeSuccess).fromCache, isFalse);
    expect(state.quakes.single.place, 'Test Ridge');
  });

  test(
    'a failure with a usable cache falls back instead of erroring',
    () async {
      final container = _container(
        _StubRepository(
          result: const Result.failure(Failure.network()),
          cache: [_quake],
        ),
      );
      await container.read(quakeNotifierProvider.notifier).refresh();

      final state = container.read(quakeNotifierProvider);
      expect(state, isA<QuakeSuccess>());
      expect((state as QuakeSuccess).fromCache, isTrue);
    },
  );

  test('a failure with no cache surfaces the failure', () async {
    final container = _container(
      _StubRepository(result: const Result.failure(Failure.network())),
    );
    await container.read(quakeNotifierProvider.notifier).refresh();

    final state = container.read(quakeNotifierProvider);
    expect(state, isA<QuakeError>());
    expect((state as QuakeError).failure, const Failure.network());
  });

  test('an empty cache is not treated as a usable fallback', () async {
    final container = _container(
      _StubRepository(
        result: const Result.failure(Failure.network()),
        cache: const [],
      ),
    );
    await container.read(quakeNotifierProvider.notifier).refresh();
    expect(container.read(quakeNotifierProvider), isA<QuakeError>());
  });

  group('visibleQuakesProvider', () {
    test('returns everything when the search is empty', () async {
      final container = _container(
        _StubRepository(result: Result.success([_quake])),
      );
      await container.read(quakeNotifierProvider.notifier).refresh();
      expect(container.read(visibleQuakesProvider), hasLength(1));
    });

    test('filters by place, case-insensitively', () async {
      final container = _container(
        _StubRepository(result: Result.success([_quake])),
      );
      await container.read(quakeNotifierProvider.notifier).refresh();

      container.read(quakeQueryProvider.notifier).setSearch('RIDGE');
      expect(container.read(visibleQuakesProvider), hasLength(1));

      container.read(quakeQueryProvider.notifier).setSearch('antarctica');
      expect(container.read(visibleQuakesProvider), isEmpty);
    });
  });

  group('QuakeQueryNotifier', () {
    test('setters change only their own field', () {
      final container = _container(
        _StubRepository(result: Result.success(const [])),
      );
      final notifier = container.read(quakeQueryProvider.notifier);

      notifier.setBand(MagnitudeBand.m45);
      notifier.setWindow(TimeWindow.week);

      final query = container.read(quakeQueryProvider);
      expect(query.band, MagnitudeBand.m45);
      expect(query.window, TimeWindow.week);
      expect(query.search, '');
      expect(query.feedPath, '4.5_week.geojson');
    });
  });
}
