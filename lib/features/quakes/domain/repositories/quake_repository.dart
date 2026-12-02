import '../../../../core/error/result.dart';
import '../entities/quake.dart';
import '../entities/quake_query.dart';

/// The contract the presentation layer depends on.
///
/// Presentation never sees Dio, GeoJSON, or SharedPreferences — swapping the
/// remote source for a fake in a test is a one-line provider override.
abstract interface class QuakeRepository {
  Future<Result<List<Quake>>> fetch(QuakeQuery query);

  /// The last successful response for this query, if one was stored.
  Future<List<Quake>?> cached(QuakeQuery query);
}
