import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Every error that can reach the presentation layer, as a closed set.
///
/// Repositories never throw. They return [Result] carrying one of these, so a
/// notifier handles failure with an exhaustive switch instead of a try/catch
/// that silently misses a case.
@freezed
sealed class Failure with _$Failure {
  /// No usable connection, DNS failure, or a timeout.
  const factory Failure.network() = NetworkFailure;

  /// Reached the server, but it answered 5xx or something unparseable.
  const factory Failure.server({String? message}) = ServerFailure;

  /// The response arrived but did not match the contract we decode against.
  const factory Failure.parsing({required String detail}) = ParsingFailure;

  /// Anything we did not anticipate. Carries the original for logging.
  const factory Failure.unexpected({required String detail}) =
      UnexpectedFailure;
}
