import 'package:dio/dio.dart';

/// Base URL of the USGS earthquake feed. Public, no key, no auth.
const String usgsBaseUrl =
    'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/';

/// One configured client for the whole app.
///
/// Timeouts are deliberately short: this feed is small and a user staring at a
/// spinner for 30s is worse than an error they can retry.
Dio createApiClient({String baseUrl = usgsBaseUrl, Duration? timeout}) {
  final t = timeout ?? const Duration(seconds: 10);
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: t,
      receiveTimeout: t,
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    ),
  );
}
