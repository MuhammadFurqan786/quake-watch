import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_watch/core/error/failure.dart';
import 'package:quake_watch/core/error/result.dart';
import 'package:quake_watch/core/network/failure_mapper.dart';

DioException _dio(DioExceptionType type, {Response<dynamic>? response}) =>
    DioException(
      requestOptions: RequestOptions(path: '/'),
      type: type,
      response: response,
    );

Response<dynamic> _response(int status, dynamic body) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/'),
  statusCode: status,
  data: body,
);

void main() {
  group('mapDioException', () {
    test('every timeout and connection error becomes a network failure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(mapDioException(_dio(type)), const Failure.network());
      }
    });

    test('reads a flat server message', () {
      final failure = mapDioException(
        _dio(
          DioExceptionType.badResponse,
          response: _response(500, {'message': 'feed is down'}),
        ),
      );
      expect(failure, const Failure.server(message: 'feed is down'));
    });

    test('reads a nested server message', () {
      final failure = mapDioException(
        _dio(
          DioExceptionType.badResponse,
          response: _response(503, {
            'error': {'message': 'maintenance'},
          }),
        ),
      );
      expect(failure, const Failure.server(message: 'maintenance'));
    });

    test('falls back to the status code when there is no message', () {
      final failure = mapDioException(
        _dio(DioExceptionType.badResponse, response: _response(502, 'nope')),
      );
      expect(failure, const Failure.server(message: 'HTTP 502'));
    });

    test('a cancellation is unexpected, not a network error', () {
      expect(
        mapDioException(_dio(DioExceptionType.cancel)),
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('runApiCall', () {
    test('wraps a value in Success', () async {
      final result = await runApiCall(() async => 42);
      expect(result.valueOrNull, 42);
    });

    test('turns a FormatException into a parsing failure', () async {
      final result = await runApiCall<int>(
        () async => throw const FormatException('bad json'),
      );
      expect(result.failureOrNull, isA<ParsingFailure>());
    });

    test('turns a DioException into its mapped failure', () async {
      final result = await runApiCall<int>(
        () async => throw _dio(DioExceptionType.connectionError),
      );
      expect(result.failureOrNull, const Failure.network());
    });

    test('anything else is unexpected, not a crash', () async {
      final result = await runApiCall<int>(() async => throw StateError('x'));
      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });
}
