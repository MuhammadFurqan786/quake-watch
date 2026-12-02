import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/quake.dart';

part 'quake_state.freezed.dart';

/// Every screen state as a closed set, so the widget's switch is exhaustive
/// and a new state cannot be forgotten in the UI.
@freezed
sealed class QuakeState with _$QuakeState {
  const factory QuakeState.initial() = QuakeInitial;
  const factory QuakeState.loading() = QuakeLoading;

  /// [fromCache] drives the "showing cached results" banner.
  const factory QuakeState.success(
    List<Quake> quakes, {
    @Default(false) bool fromCache,
  }) = QuakeSuccess;

  const factory QuakeState.error(Failure failure) = QuakeError;
}
