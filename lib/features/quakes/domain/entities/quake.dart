import 'package:freezed_annotation/freezed_annotation.dart';

part 'quake.freezed.dart';

/// A single seismic event, in the shape the UI wants — not the shape the API
/// returns. The mapping lives in the data layer so a change at USGS does not
/// ripple into widgets.
@freezed
class Quake with _$Quake {
  const factory Quake({
    required String id,
    required double magnitude,
    required String place,
    required DateTime time,
    required double depthKm,
    required double latitude,
    required double longitude,
    required bool tsunami,
    required int significance,
    required String detailUrl,
    int? feltReports,
  }) = _Quake;

  const Quake._();

  /// USGS bands. Used for colour and for the accessibility label, so it lives
  /// on the entity rather than being re-derived in each widget.
  QuakeSeverity get severity {
    if (magnitude >= 7.0) return QuakeSeverity.major;
    if (magnitude >= 6.0) return QuakeSeverity.strong;
    if (magnitude >= 5.0) return QuakeSeverity.moderate;
    if (magnitude >= 4.0) return QuakeSeverity.light;
    return QuakeSeverity.minor;
  }

  /// Shallow quakes do more damage than deep ones of the same magnitude.
  bool get isShallow => depthKm < 70;
}

enum QuakeSeverity { minor, light, moderate, strong, major }
