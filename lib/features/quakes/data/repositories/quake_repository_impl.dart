import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/result.dart';
import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/quake.dart';
import '../../domain/entities/quake_query.dart';
import '../../domain/repositories/quake_repository.dart';
import '../datasources/quake_data_source.dart';
import '../models/quake_dto.dart';

/// Fetches from the network and keeps the last good response per query.
///
/// The cache exists so a user who opens the app on a train sees the list they
/// saw yesterday instead of an error page.
class QuakeRepositoryImpl implements QuakeRepository {
  QuakeRepositoryImpl(this._source, this._prefs);

  final QuakeDataSource _source;
  final SharedPreferences _prefs;

  static String _key(QuakeQuery q) => 'cache:${q.feedPath}';

  @override
  Future<Result<List<Quake>>> fetch(QuakeQuery query) async {
    final result = await runApiCall(() => _source.fetch(query));
    return switch (result) {
      Success<QuakeFeedDto>(:final value) => _onSuccess(query, value),
      ResultFailure<QuakeFeedDto>(:final failure) => Result.failure(failure),
    };
  }

  Result<List<Quake>> _onSuccess(QuakeQuery query, QuakeFeedDto dto) {
    final quakes = dto.features.map((f) => f.toDomain()).toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    // Fire-and-forget: a cache write must never fail the request the user made.
    unawaitedCacheWrite(query, dto);
    return Result.success(quakes);
  }

  void unawaitedCacheWrite(QuakeQuery query, QuakeFeedDto dto) {
    _prefs.setString(_key(query), jsonEncode(dto.toJson())).ignore();
  }

  @override
  Future<List<Quake>?> cached(QuakeQuery query) async {
    final raw = _prefs.getString(_key(query));
    if (raw == null) return null;
    try {
      final dto = QuakeFeedDto.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return dto.features.map((f) => f.toDomain()).toList()
        ..sort((a, b) => b.time.compareTo(a.time));
    } catch (_) {
      // A cache we cannot read is a cache we should drop, not a crash.
      await _prefs.remove(_key(query));
      return null;
    }
  }
}
