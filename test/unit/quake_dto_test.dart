import 'package:flutter_test/flutter_test.dart';
import 'package:quake_watch/features/quakes/data/datasources/fake_quake_data_source.dart';
import 'package:quake_watch/features/quakes/data/models/quake_dto.dart';

void main() {
  group('QuakeFeedDto', () {
    test('decodes the sample feed', () {
      final dto = QuakeFeedDto.fromJson(sampleFeedJson);
      expect(dto.features, hasLength(3));
    });

    test('maps a feature to the domain entity', () {
      final quake = QuakeFeedDto.fromJson(
        sampleFeedJson,
      ).features.first.toDomain();
      expect(quake.id, 'us7000abcd');
      expect(quake.magnitude, 6.4);
      expect(quake.tsunami, isTrue);
      expect(quake.feltReports, 42);
      // GeoJSON order is [lon, lat, depth] — the usual place to get this wrong.
      expect(quake.longitude, 151.9);
      expect(quake.latitude, -5.3);
      expect(quake.depthKm, 48.2);
    });

    test('survives a feature with null magnitude and place', () {
      final quake = QuakeFeatureDto.fromJson(const {
        'id': 'n1',
        'properties': <String, dynamic>{},
        'geometry': <String, dynamic>{'coordinates': <double>[]},
      }).toDomain();

      expect(quake.magnitude, 0);
      expect(quake.place, 'Unknown location');
      expect(quake.latitude, 0);
      expect(quake.tsunami, isFalse);
    });

    test('treats a blank place string as unknown', () {
      final quake = QuakeFeatureDto.fromJson(const {
        'id': 'n2',
        'properties': {'place': '   '},
        'geometry': {'coordinates': <double>[]},
      }).toDomain();

      expect(quake.place, 'Unknown location');
    });

    test('an empty feature list decodes to an empty feed', () {
      final dto = QuakeFeedDto.fromJson(const {'features': <dynamic>[]});
      expect(dto.features, isEmpty);
    });
  });
}
