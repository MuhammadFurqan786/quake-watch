import 'package:freezed_annotation/freezed_annotation.dart';

import 'failure.dart';

part 'result.freezed.dart';

/// The return type of every repository method.
///
/// Using a union rather than exceptions means a caller cannot forget the
/// failure path — the analyzer rejects a non-exhaustive switch.
@freezed
sealed class Result<T> with _$Result<T> {
  const factory Result.success(T value) = Success<T>;
  const factory Result.failure(Failure failure) = ResultFailure<T>;
}

extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;

  /// The value, or null on failure. Handy in tests; prefer a switch in app code.
  T? get valueOrNull => switch (this) {
    Success<T>(:final value) => value,
    ResultFailure<T>() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Success<T>() => null,
    ResultFailure<T>(:final failure) => failure,
  };
}
