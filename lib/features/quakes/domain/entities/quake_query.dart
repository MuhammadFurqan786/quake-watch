import 'package:freezed_annotation/freezed_annotation.dart';

part 'quake_query.freezed.dart';

/// How far back the feed should reach.
enum TimeWindow { hour, day, week, month }

/// The smallest magnitude band USGS publishes a feed for.
enum MagnitudeBand { all, m15, m25, m45, significant }

/// The user's current filter selection.
@freezed
class QuakeQuery with _$QuakeQuery {
  const factory QuakeQuery({
    @Default(MagnitudeBand.m25) MagnitudeBand band,
    @Default(TimeWindow.day) TimeWindow window,
    @Default('') String search,
  }) = _QuakeQuery;

  const QuakeQuery._();

  /// USGS publishes one static file per (band, window) pair. Building the path
  /// here keeps the URL convention in the domain's own words.
  String get feedPath {
    final b = switch (band) {
      MagnitudeBand.all => 'all',
      MagnitudeBand.m15 => '1.0',
      MagnitudeBand.m25 => '2.5',
      MagnitudeBand.m45 => '4.5',
      MagnitudeBand.significant => 'significant',
    };
    final w = switch (window) {
      TimeWindow.hour => 'hour',
      TimeWindow.day => 'day',
      TimeWindow.week => 'week',
      TimeWindow.month => 'month',
    };
    return '${b}_$w.geojson';
  }
}
