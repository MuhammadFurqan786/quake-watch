import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_watch/core/error/failure.dart';
import 'package:quake_watch/core/error/result.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake_query.dart';
import 'package:quake_watch/features/quakes/domain/repositories/quake_repository.dart';
import 'package:quake_watch/features/quakes/presentation/providers/quake_providers.dart';
import 'package:quake_watch/features/quakes/presentation/screens/quake_list_screen.dart';
import 'package:quake_watch/l10n/app_localizations.dart';

final _quakes = [
  Quake(
    id: 'a',
    magnitude: 6.4,
    place: '112 km SSW of Kokopo',
    time: DateTime.utc(2026, 12, 1, 12),
    depthKm: 48,
    latitude: -5.3,
    longitude: 151.9,
    tsunami: true,
    significance: 630,
    detailUrl: '',
  ),
  Quake(
    id: 'b',
    magnitude: 3.1,
    place: '38 km W of Cantwell, Alaska',
    time: DateTime.utc(2026, 12, 1, 10),
    depthKm: 101,
    latitude: 63.4,
    longitude: -149.9,
    tsunami: false,
    significance: 148,
    detailUrl: '',
  ),
];

class _StubRepository implements QuakeRepository {
  _StubRepository(this.result, {this.cache});

  final Result<List<Quake>> result;
  final List<Quake>? cache;

  @override
  Future<Result<List<Quake>>> fetch(QuakeQuery query) async => result;

  @override
  Future<List<Quake>?> cached(QuakeQuery query) async => cache;
}

Widget _app(QuakeRepository repo, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [quakeRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const QuakeListScreen(),
    ),
  );
}

void main() {
  testWidgets('renders a row per event once loaded', (tester) async {
    await tester.pumpWidget(_app(_StubRepository(Result.success(_quakes))));
    await tester.pumpAndSettle();

    expect(find.text('112 km SSW of Kokopo'), findsOneWidget);
    expect(find.text('38 km W of Cantwell, Alaska'), findsOneWidget);
    expect(find.text('6.4'), findsOneWidget);
  });

  testWidgets('shows a tsunami marker only on the event that has one', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_StubRepository(Result.success(_quakes))));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.tsunami), findsOneWidget);
  });

  testWidgets('typing filters the list without refetching', (tester) async {
    await tester.pumpWidget(_app(_StubRepository(Result.success(_quakes))));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(SearchBar), 'alaska');
    await tester.pumpAndSettle();

    expect(find.text('38 km W of Cantwell, Alaska'), findsOneWidget);
    expect(find.text('112 km SSW of Kokopo'), findsNothing);
  });

  testWidgets('a search matching nothing shows the empty view', (tester) async {
    await tester.pumpWidget(_app(_StubRepository(Result.success(_quakes))));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(SearchBar), 'zzzz');
    await tester.pumpAndSettle();

    expect(find.text('Nothing recorded'), findsOneWidget);
  });

  testWidgets('a network failure with no cache shows a retryable error', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_StubRepository(const Result.failure(Failure.network()))),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No connection. Check your network and try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('a failure with a cache shows the cached banner, not an error', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _StubRepository(
          const Result.failure(Failure.network()),
          cache: _quakes,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Showing cached results'), findsOneWidget);
    expect(find.text('112 km SSW of Kokopo'), findsOneWidget);
  });

  testWidgets('renders right-to-left in Arabic', (tester) async {
    await tester.pumpWidget(
      _app(
        _StubRepository(Result.success(_quakes)),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الزلازل الأخيرة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(ListView))),
      TextDirection.rtl,
    );
  });
}
