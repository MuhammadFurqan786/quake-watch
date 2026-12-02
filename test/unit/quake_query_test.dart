import 'package:flutter_test/flutter_test.dart';
import 'package:quake_watch/features/quakes/domain/entities/quake_query.dart';

void main() {
  group('QuakeQuery.feedPath', () {
    test('defaults to the 2.5+ daily feed', () {
      expect(const QuakeQuery().feedPath, '2.5_day.geojson');
    });

    test('builds every band', () {
      expect(
        const QuakeQuery(band: MagnitudeBand.all).feedPath,
        'all_day.geojson',
      );
      expect(
        const QuakeQuery(band: MagnitudeBand.m15).feedPath,
        '1.0_day.geojson',
      );
      expect(
        const QuakeQuery(band: MagnitudeBand.m45).feedPath,
        '4.5_day.geojson',
      );
      expect(
        const QuakeQuery(band: MagnitudeBand.significant).feedPath,
        'significant_day.geojson',
      );
    });

    test('builds every window', () {
      for (final (window, expected) in const [
        (TimeWindow.hour, '2.5_hour.geojson'),
        (TimeWindow.day, '2.5_day.geojson'),
        (TimeWindow.week, '2.5_week.geojson'),
        (TimeWindow.month, '2.5_month.geojson'),
      ]) {
        expect(QuakeQuery(window: window).feedPath, expected);
      }
    });

    test('search does not affect the feed path', () {
      expect(
        const QuakeQuery(search: 'alaska').feedPath,
        const QuakeQuery().feedPath,
      );
    });
  });
}
