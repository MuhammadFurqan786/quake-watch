import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quake_watch/core/error/failure.dart';
import 'package:quake_watch/core/error/result.dart';
import 'package:quake_watch/features/quakes/data/datasources/fake_quake_data_source.dart';
import 'package:quake_watch/features/quakes/data/datasources/quake_data_source.dart';
import 'package:quake_watch/features/quakes/data/models/quake_dto.dart';
import 'package:quake_watch/features/quakes/data/repositories/quake_repository_impl.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake_query.dart';

class _ThrowingSource implements QuakeDataSource {
  @override
  Future<QuakeFeedDto> fetch(QuakeQuery query) async =>
      throw const FormatException('broken');
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
  });

  test('a successful fetch returns events newest first', () async {
    final repo = QuakeRepositoryImpl(FakeQuakeDataSource(), prefs);
    final result = await repo.fetch(const QuakeQuery());

    final quakes = result.valueOrNull!;
    expect(quakes, hasLength(3));
    for (var i = 1; i < quakes.length; i++) {
      expect(quakes[i - 1].time.isAfter(quakes[i].time), isTrue);
    }
  });

  test('a successful fetch populates the cache for that query', () async {
    final repo = QuakeRepositoryImpl(FakeQuakeDataSource(), prefs);
    expect(await repo.cached(const QuakeQuery()), isNull);

    await repo.fetch(const QuakeQuery());
    expect(await repo.cached(const QuakeQuery()), hasLength(3));
  });

  test('the cache is keyed per query, not shared across filters', () async {
    final repo = QuakeRepositoryImpl(FakeQuakeDataSource(), prefs);
    await repo.fetch(const QuakeQuery());

    expect(
      await repo.cached(const QuakeQuery(window: TimeWindow.week)),
      isNull,
    );
  });

  test('a parse error becomes a parsing failure, not an exception', () async {
    final repo = QuakeRepositoryImpl(_ThrowingSource(), prefs);
    final result = await repo.fetch(const QuakeQuery());

    expect(result.failureOrNull, isA<ParsingFailure>());
  });

  test('a corrupt cache entry is dropped rather than crashing', () async {
    await prefs.setString('cache:2.5_day.geojson', 'not json at all');
    final repo = QuakeRepositoryImpl(FakeQuakeDataSource(), prefs);

    expect(await repo.cached(const QuakeQuery()), isNull);
    expect(prefs.getString('cache:2.5_day.geojson'), isNull);
  });
}
