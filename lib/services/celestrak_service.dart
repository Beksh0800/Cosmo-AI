import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/space_object.dart';
import '../utils/app_exception.dart';

class CelesTrakService {
  static const String baseUrl = 'https://celestrak.org/NORAD/elements/gp.php';
  // Longer timeout to account for on-device network/CPU constraints.
  static const Duration _timeout = Duration(seconds: 90);

  static const Map<String, String> _headers = {
    'Accept': 'text/plain',
    'User-Agent': 'CosmoAI-MVP/1.0 (+https://cosmo-ai-mvp.app)',
  };

  Future<http.Response> _getWithRetry(Uri url, {int retries = 2}) async {
    var attempt = 0;
    while (true) {
      try {
        return await http.get(url, headers: _headers).timeout(_timeout);
      } on TimeoutException catch (e) {
        attempt++;
        if (attempt > retries) rethrow;
        debugPrint('CelesTrak timeout, retrying ($attempt/$retries): $e');
        await Future.delayed(const Duration(milliseconds: 1500));
      } on SocketException catch (e) {
        attempt++;
        if (attempt > retries) rethrow;
        debugPrint('CelesTrak socket error, retrying ($attempt/$retries): $e');
        await Future.delayed(const Duration(milliseconds: 1500));
      } on http.ClientException catch (e) {
        attempt++;
        if (attempt > retries) rethrow;
        debugPrint('CelesTrak client error, retrying ($attempt/$retries): $e');
        await Future.delayed(const Duration(milliseconds: 1500));
      }
    }
  }

  Future<List<SpaceObject>> fetchDebris() async {
    return _fetchTLEByName('DEB', ObjectType.debris, limit: 200);
  }

  Future<List<SpaceObject>> fetchRocketBodies() async {
    return _fetchTLEByName('R/B', ObjectType.rocketBody, limit: 200);
  }

  Future<List<SpaceObject>> fetchInactiveSatellites() async {
    return _fetchTLEGroup('stations', ObjectType.inactiveSatellite, limit: 100);
  }

  Future<SpaceObject?> fetchSatelliteByNoradId(String noradId) async {
    try {
      final url = Uri.parse('$baseUrl?CATNR=$noradId&FORMAT=TLE');
      final response = await _getWithRetry(url, retries: 1);

      if (response.statusCode == 200) {
        if (response.body.isEmpty) return null;

        final lines = response.body
            .split('\n')
            .where((line) => line.trim().isNotEmpty)
            .toList();
        if (lines.length < 3) return null;

        return SpaceObject.fromTLE(
          lines[0],
          lines[1],
          lines[2],
          ObjectType.activeSatellite,
        );
      }
      if (response.statusCode >= 400 && response.statusCode < 500) {
        throw AppException(
          AppErrorKind.httpClient,
          'error_http_4xx',
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode >= 500) {
        throw AppException(
          AppErrorKind.httpServer,
          'error_http_5xx',
          statusCode: response.statusCode,
        );
      }

      throw AppException(AppErrorKind.unknown, 'error_unknown', statusCode: response.statusCode);
    } on AppException {
      rethrow;
    } on http.ClientException catch (e) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet', cause: e);
    } on SocketException catch (e) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet', cause: e);
    } on FormatException {
      return null;
    } on TimeoutException catch (e) {
      throw AppException(AppErrorKind.timeout, 'error_timeout', cause: e);
    } catch (e) {
      debugPrint('Error fetching satellite $noradId: $e');
      throw AppException(AppErrorKind.unknown, 'error_unknown', cause: e);
    }
  }

  Future<List<SpaceObject>> _fetchTLEGroup(
    String group,
    ObjectType type, {
    int limit = 50,
  }) async {
    try {
      final url = Uri.parse('$baseUrl?GROUP=$group&FORMAT=TLE&LIMIT=$limit');
      final response = await _getWithRetry(url, retries: 1);

      if (response.statusCode == 200) {
        return _parseTLEData(response.body, type, limit);
      }

      if (response.statusCode == 429) {
        throw AppException(AppErrorKind.rateLimit, 'error_rate_limit', statusCode: response.statusCode);
      }
      if (response.statusCode >= 400 && response.statusCode < 500) {
        throw AppException(AppErrorKind.httpClient, 'error_http_4xx', statusCode: response.statusCode);
      }
      if (response.statusCode >= 500) {
        throw AppException(AppErrorKind.httpServer, 'error_http_5xx', statusCode: response.statusCode);
      }

      throw AppException(AppErrorKind.unknown, 'error_unknown', statusCode: response.statusCode);
    } on AppException {
      rethrow;
    } on http.ClientException catch (e) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet', cause: e);
    } on SocketException catch (e) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet', cause: e);
    } on TimeoutException catch (e) {
      throw AppException(AppErrorKind.timeout, 'error_timeout', cause: e);
    } catch (e) {
      debugPrint('Error fetching TLE group $group: $e');
      throw AppException(AppErrorKind.unknown, 'error_unknown', cause: e);
    }
  }

  Future<List<SpaceObject>> _fetchTLEByName(
    String name,
    ObjectType type, {
    int limit = 50,
  }) async {
    try {
      final encodedName = Uri.encodeComponent(name);
      final url = Uri.parse('$baseUrl?NAME=$encodedName&FORMAT=TLE&LIMIT=$limit');
      final response = await _getWithRetry(url, retries: 1);

      if (response.statusCode == 200) {
        return _parseTLEData(response.body, type, limit);
      }

      if (response.statusCode == 429) {
        throw AppException(AppErrorKind.rateLimit, 'error_rate_limit', statusCode: response.statusCode);
      }
      if (response.statusCode >= 400 && response.statusCode < 500) {
        throw AppException(AppErrorKind.httpClient, 'error_http_4xx', statusCode: response.statusCode);
      }
      if (response.statusCode >= 500) {
        throw AppException(AppErrorKind.httpServer, 'error_http_5xx', statusCode: response.statusCode);
      }

      throw AppException(AppErrorKind.unknown, 'error_unknown', statusCode: response.statusCode);
    } on AppException {
      rethrow;
    } on http.ClientException catch (e) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet', cause: e);
    } on SocketException catch (e) {
      throw AppException(AppErrorKind.noInternet, 'error_no_internet', cause: e);
    } on TimeoutException catch (e) {
      throw AppException(AppErrorKind.timeout, 'error_timeout', cause: e);
    } catch (e) {
      debugPrint('Error fetching TLE by name $name: $e');
      throw AppException(AppErrorKind.unknown, 'error_unknown', cause: e);
    }
  }

  List<SpaceObject> _parseTLEData(String data, ObjectType type, int limit) {
    final lines = data.split('\n').where((line) => line.trim().isNotEmpty).toList();
    final objects = <SpaceObject>[];

    for (int i = 0; i < lines.length - 2 && objects.length < limit; i += 3) {
      try {
        final name = lines[i];
        final line1 = lines[i + 1];
        final line2 = lines[i + 2];

        if (line1.startsWith('1 ') && line2.startsWith('2 ')) {
          objects.add(SpaceObject.fromTLE(name, line1, line2, type));
        }
      } catch (e) {
        debugPrint('Error parsing TLE at index $i: $e');
      }
    }

    return objects;
  }
}
