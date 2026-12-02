import 'package:dio/dio.dart';

import '../error/failure.dart';
import '../error/result.dart';

/// Translates a [DioException] into a [Failure].
///
/// Kept in one place so every data source maps errors the same way — the
/// alternative is each repository inventing its own idea of what a timeout is.
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const Failure.network();
    case DioExceptionType.transformTimeout:
      return const Failure.network();
    case DioExceptionType.badCertificate:
      return const Failure.server(message: 'Bad certificate');
    case DioExceptionType.badResponse:
      return Failure.server(message: _serverMessage(e.response));
    case DioExceptionType.cancel:
    case DioExceptionType.unknown:
      return Failure.unexpected(detail: e.message ?? e.toString());
  }
}

/// Real services are inconsistent about where they put the message, so check
/// both the flat and the nested shape before giving up.
String? _serverMessage(Response<dynamic>? response) {
  final data = response?.data;
  if (data is Map<String, dynamic>) {
    final flat = data['message'];
    if (flat is String && flat.isNotEmpty) return flat;
    final nested = data['error'];
    if (nested is Map<String, dynamic>) {
      final inner = nested['message'];
      if (inner is String && inner.isNotEmpty) return inner;
    }
  }
  final code = response?.statusCode;
  return code == null ? null : 'HTTP $code';
}

/// Wraps a data-source call so no exception escapes the data layer.
Future<Result<T>> runApiCall<T>(Future<T> Function() call) async {
  try {
    return Result.success(await call());
  } on DioException catch (e) {
    return Result.failure(mapDioException(e));
  } on FormatException catch (e) {
    return Result.failure(Failure.parsing(detail: e.message));
  } on TypeError catch (e) {
    // A field arrived with a type the model does not expect.
    return Result.failure(Failure.parsing(detail: e.toString()));
  } catch (e) {
    return Result.failure(Failure.unexpected(detail: e.toString()));
  }
}
