import 'package:flutter/foundation.dart';

enum AppErrorKind {
  noInternet,
  timeout,
  httpClient,
  httpServer,
  rateLimit,
  invalidResponse,
  unknown,
}

class AppException implements Exception {
  final AppErrorKind kind;
  final String localizationKey;
  final int? statusCode;
  final Object? cause;

  AppException(
    this.kind,
    this.localizationKey, {
    this.statusCode,
    this.cause,
  });

  @override
  String toString() {
    final sc = statusCode == null ? '' : ' (status=$statusCode)';
    debugPrint('AppException: $kind$sc cause=$cause');
    return 'AppException($kind$sc)';
  }
}
