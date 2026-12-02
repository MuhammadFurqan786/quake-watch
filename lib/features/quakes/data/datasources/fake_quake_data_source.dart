import '../../domain/entities/quake_query.dart';
import '../models/quake_dto.dart';
import 'quake_data_source.dart';

/// Lets the app run, and the widget tests pass, with no network at all.
///
/// Overriding one provider with this is how the UI is developed offline — the
/// same reason it is also what the widget tests inject.
class FakeQuakeDataSource implements QuakeDataSource {
  FakeQuakeDataSource({this.delay = Duration.zero, this.throwError = false});

  final Duration delay;
  final bool throwError;

  @override
  Future<QuakeFeedDto> fetch(QuakeQuery query) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (throwError) throw const FormatException('fake failure');
    return QuakeFeedDto.fromJson(sampleFeedJson);
  }
}

const Map<String, dynamic> sampleFeedJson = <String, dynamic>{
  'type': 'FeatureCollection',
  'features': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'us7000abcd',
      'properties': <String, dynamic>{
        'mag': 6.4,
        'place': '112 km SSW of Kokopo, Papua New Guinea',
        'time': 1764633600000,
        'url': 'https://earthquake.usgs.gov/earthquakes/eventpage/us7000abcd',
        'tsunami': 1,
        'sig': 630,
        'felt': 42,
      },
      'geometry': <String, dynamic>{
        'coordinates': <double>[151.9, -5.3, 48.2],
      },
    },
    <String, dynamic>{
      'id': 'ak0229xyz',
      'properties': <String, dynamic>{
        'mag': 3.1,
        'place': '38 km W of Cantwell, Alaska',
        'time': 1764626400000,
        'url': 'https://earthquake.usgs.gov/earthquakes/eventpage/ak0229xyz',
        'tsunami': 0,
        'sig': 148,
      },
      'geometry': <String, dynamic>{
        'coordinates': <double>[-149.9, 63.4, 101.0],
      },
    },
    <String, dynamic>{
      'id': 'ci40912345',
      'properties': <String, dynamic>{
        'mag': 4.7,
        'place': '9 km NE of Ridgecrest, CA',
        'time': 1764619200000,
        'url': 'https://earthquake.usgs.gov/earthquakes/eventpage/ci40912345',
        'tsunami': 0,
        'sig': 340,
        'felt': 1203,
      },
      'geometry': <String, dynamic>{
        'coordinates': <double>[-117.6, 35.7, 8.4],
      },
    },
  ],
};
