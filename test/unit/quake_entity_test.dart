import 'package:flutter_test/flutter_test.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake.dart';

Quake _quake({double magnitude = 4.0, double depthKm = 10}) => Quake(
  id: 'x',
  magnitude: magnitude,
  place: 'Somewhere',
  time: DateTime.utc(2026),
  depthKm: depthKm,
  latitude: 0,
  longitude: 0,
  tsunami: false,
  significance: 0,
  detailUrl: '',
);

void main() {
  group('Quake.severity', () {
    test('maps each USGS band', () {
      expect(_quake(magnitude: 1.2).severity, QuakeSeverity.minor);
      expect(_quake(magnitude: 4.0).severity, QuakeSeverity.light);
      expect(_quake(magnitude: 5.0).severity, QuakeSeverity.moderate);
      expect(_quake(magnitude: 6.0).severity, QuakeSeverity.strong);
      expect(_quake(magnitude: 7.0).severity, QuakeSeverity.major);
    });

    test('uses the lower band just under each boundary', () {
      expect(_quake(magnitude: 3.99).severity, QuakeSeverity.minor);
      expect(_quake(magnitude: 6.99).severity, QuakeSeverity.strong);
    });

    test('treats a zero magnitude as minor rather than throwing', () {
      expect(_quake(magnitude: 0).severity, QuakeSeverity.minor);
    });
  });

  group('Quake.isShallow', () {
    test(
      'is true below 70 km',
      () => expect(_quake(depthKm: 69.9).isShallow, isTrue),
    );
    test(
      'is false at 70 km',
      () => expect(_quake(depthKm: 70).isShallow, isFalse),
    );
  });
}
