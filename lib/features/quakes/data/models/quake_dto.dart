import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/quake.dart';

part 'quake_dto.freezed.dart';
part 'quake_dto.g.dart';

/// GeoJSON FeatureCollection as USGS returns it.
@freezed
class QuakeFeedDto with _$QuakeFeedDto {
  const factory QuakeFeedDto({
    @Default(<QuakeFeatureDto>[]) List<QuakeFeatureDto> features,
  }) = _QuakeFeedDto;

  factory QuakeFeedDto.fromJson(Map<String, dynamic> json) =>
      _$QuakeFeedDtoFromJson(json);
}

@freezed
class QuakeFeatureDto with _$QuakeFeatureDto {
  const factory QuakeFeatureDto({
    required String id,
    required QuakePropertiesDto properties,
    required QuakeGeometryDto geometry,
  }) = _QuakeFeatureDto;

  const QuakeFeatureDto._();

  factory QuakeFeatureDto.fromJson(Map<String, dynamic> json) =>
      _$QuakeFeatureDtoFromJson(json);

  /// Maps transport shape to domain entity.
  ///
  /// The feed really does send nulls for mag and place on some events, and
  /// coordinates is a bare `[lon, lat, depth]` array — so every read here is
  /// defensive on purpose.
  Quake toDomain() {
    final coords = geometry.coordinates;
    return Quake(
      id: id,
      magnitude: properties.mag ?? 0,
      place: (properties.place?.trim().isNotEmpty ?? false)
          ? properties.place!
          : 'Unknown location',
      time: DateTime.fromMillisecondsSinceEpoch(
        properties.time ?? 0,
        isUtc: true,
      ),
      longitude: coords.isNotEmpty ? coords[0] : 0,
      latitude: coords.length > 1 ? coords[1] : 0,
      depthKm: coords.length > 2 ? coords[2] : 0,
      tsunami: properties.tsunami == 1,
      significance: properties.sig ?? 0,
      detailUrl: properties.url ?? '',
      feltReports: properties.felt,
    );
  }
}

@freezed
class QuakePropertiesDto with _$QuakePropertiesDto {
  const factory QuakePropertiesDto({
    double? mag,
    String? place,
    int? time,
    String? url,
    int? tsunami,
    int? sig,
    int? felt,
  }) = _QuakePropertiesDto;

  factory QuakePropertiesDto.fromJson(Map<String, dynamic> json) =>
      _$QuakePropertiesDtoFromJson(json);
}

@freezed
class QuakeGeometryDto with _$QuakeGeometryDto {
  const factory QuakeGeometryDto({
    @Default(<double>[]) List<double> coordinates,
  }) = _QuakeGeometryDto;

  factory QuakeGeometryDto.fromJson(Map<String, dynamic> json) =>
      _$QuakeGeometryDtoFromJson(json);
}
