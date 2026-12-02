import 'package:dio/dio.dart';

import '../../domain/entities/quake_query.dart';
import '../models/quake_dto.dart';

/// Contract both the real and the fake source implement.
abstract interface class QuakeDataSource {
  Future<QuakeFeedDto> fetch(QuakeQuery query);
}

class UsgsQuakeDataSource implements QuakeDataSource {
  UsgsQuakeDataSource(this._dio);

  final Dio _dio;

  @override
  Future<QuakeFeedDto> fetch(QuakeQuery query) async {
    final response = await _dio.get<Map<String, dynamic>>(query.feedPath);
    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty body from the earthquake feed');
    }
    return QuakeFeedDto.fromJson(data);
  }
}
