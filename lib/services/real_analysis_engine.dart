import 'dart:math';
import 'package:sgp4_sdp4/sgp4_sdp4.dart';
import '../models/space_object.dart';

class RealAnalysisEngine {
  static const int analysisHours = 24;
  static const int timeStepMinutes = 10;
  static const int maxObjectsToAnalyze = 150;
  static const double warningDistanceKm = 500.0;
  static const int maxResultsToShow = 50;
  static const Duration _refineWindow = Duration(minutes: 10);
  static const Duration _refineStep = Duration(minutes: 1);
  static const double _refineWhenCloserThanKm = 10.0;

  static Future<ConjunctionResult> analyzeConjunctions({
    required SpaceObject targetSatellite,
    required List<SpaceObject> potentialThreats,
    Function(double progress, String status)? onProgress,
    int? objectLimit,
  }) async {
    final results = <ConjunctionData>[];
    final now = DateTime.now().toUtc();

    try {
      final targetTLE = TLE(
        targetSatellite.name,
        targetSatellite.line1,
        targetSatellite.line2,
      );
      final targetOrbit = Orbit(targetTLE);

      final limit = objectLimit ?? maxObjectsToAnalyze;
      final threatsToAnalyze = potentialThreats.take(limit).toList();
      final totalSteps = threatsToAnalyze.length;

      for (int i = 0; i < threatsToAnalyze.length; i++) {
        final threat = threatsToAnalyze[i];

        if (onProgress != null) {
          final progress = (i + 1) / totalSteps;
          onProgress(progress, '');
        }

        try {
          final threatTLE = TLE(threat.name, threat.line1, threat.line2);
          final threatOrbit = Orbit(threatTLE);

          final conjunction = await _findClosestApproach(
            targetOrbit,
            threatOrbit,
            targetSatellite,
            threat,
            now,
          );

          if (conjunction != null) {
            results.add(conjunction);
          }
        } catch (e) {
          continue;
        }

        await Future.delayed(const Duration(milliseconds: 1));
      }

      results.sort((a, b) => a.closestDistance.compareTo(b.closestDistance));

      final topResults = results.length > maxResultsToShow
          ? results.take(maxResultsToShow).toList()
          : results;

      return ConjunctionResult(
        conjunctions: topResults,
        allConjunctions: results,
        totalObjectsAnalyzed: threatsToAnalyze.length,
        totalObjectsAvailable: potentialThreats.length,
        analysisStartTime: now,
        analysisEndTime: DateTime.now().toUtc(),
        timeWindow: Duration(hours: analysisHours),
        timeStep: Duration(minutes: timeStepMinutes),
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<ConjunctionData?> _findClosestApproach(
    Orbit targetOrbit,
    Orbit threatOrbit,
    SpaceObject targetObj,
    SpaceObject threatObj,
    DateTime startTime,
  ) async {
    double minDistance = double.infinity;
    DateTime? timeOfClosest;

    final targetEpoch = targetOrbit.epoch();
    final threatEpoch = threatOrbit.epoch();

    final totalMinutes = analysisHours * 60;
    final steps = totalMinutes ~/ timeStepMinutes;

    for (int step = 0; step <= steps; step++) {
      final currentTime = startTime.add(Duration(minutes: step * timeStepMinutes));

      final targetJulian = Julian.fromFullDate(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        currentTime.hour,
        currentTime.minute,
      );

      final threatJulian = Julian.fromFullDate(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        currentTime.hour,
        currentTime.minute,
      );

      final targetTSince = (targetJulian.getDate() - targetEpoch.getDate()) * MIN_PER_DAY;
      final threatTSince = (threatJulian.getDate() - threatEpoch.getDate()) * MIN_PER_DAY;

      try {
        final targetEci = targetOrbit.getPosition(targetTSince);
        final threatEci = threatOrbit.getPosition(threatTSince);

        if (targetEci.unitsAreAe()) {
          targetEci.ae2Km();
        }
        if (threatEci.unitsAreAe()) {
          threatEci.ae2Km();
        }

        final distance = _calculateDistance(targetEci.pos, threatEci.pos);

        if (distance < minDistance) {
          minDistance = distance;
          timeOfClosest = currentTime;
        }
      } catch (e) {
        continue;
      }
    }

    if (timeOfClosest != null && minDistance.isFinite && minDistance < _refineWhenCloserThanKm) {
      final endTime = startTime.add(const Duration(hours: analysisHours));
      final windowStart = timeOfClosest.subtract(_refineWindow);
      final windowEnd = timeOfClosest.add(_refineWindow);

      final refineStart = windowStart.isBefore(startTime) ? startTime : windowStart;
      final refineEnd = windowEnd.isAfter(endTime) ? endTime : windowEnd;

      for (var t = refineStart; !t.isAfter(refineEnd); t = t.add(_refineStep)) {
        final targetJulian = Julian.fromFullDate(
          t.year,
          t.month,
          t.day,
          t.hour,
          t.minute,
        );

        final threatJulian = Julian.fromFullDate(
          t.year,
          t.month,
          t.day,
          t.hour,
          t.minute,
        );

        final targetTSince = (targetJulian.getDate() - targetEpoch.getDate()) * MIN_PER_DAY;
        final threatTSince = (threatJulian.getDate() - threatEpoch.getDate()) * MIN_PER_DAY;

        try {
          final targetEci = targetOrbit.getPosition(targetTSince);
          final threatEci = threatOrbit.getPosition(threatTSince);

          if (targetEci.unitsAreAe()) {
            targetEci.ae2Km();
          }
          if (threatEci.unitsAreAe()) {
            threatEci.ae2Km();
          }

          final distance = _calculateDistance(targetEci.pos, threatEci.pos);

          if (distance < minDistance) {
            minDistance = distance;
            timeOfClosest = t;
          }
        } catch (e) {
          continue;
        }
      }
    }

    if (timeOfClosest != null && minDistance < double.infinity) {
      return ConjunctionData(
        targetSatellite: targetObj,
        approachingObject: threatObj,
        closestDistance: minDistance,
        timeOfClosestApproach: timeOfClosest,
      );
    }

    return null;
  }

  static double _calculateDistance(Vector pos1, Vector pos2) {
    final dx = pos1.x - pos2.x;
    final dy = pos1.y - pos2.y;
    final dz = pos1.z - pos2.z;
    return sqrt(dx * dx + dy * dy + dz * dz);
  }
}

class ConjunctionData {
  final SpaceObject targetSatellite;
  final SpaceObject approachingObject;
  final double closestDistance;
  final DateTime timeOfClosestApproach;

  ConjunctionData({
    required this.targetSatellite,
    required this.approachingObject,
    required this.closestDistance,
    required this.timeOfClosestApproach,
  });
}

class ConjunctionResult {
  final List<ConjunctionData> conjunctions;
  final List<ConjunctionData> allConjunctions;
  final int totalObjectsAnalyzed;
  final int totalObjectsAvailable;
  final DateTime analysisStartTime;
  final DateTime analysisEndTime;
  final Duration timeWindow;
  final Duration timeStep;

  ConjunctionResult({
    required this.conjunctions,
    List<ConjunctionData>? allConjunctions,
    required this.totalObjectsAnalyzed,
    required this.totalObjectsAvailable,
    required this.analysisStartTime,
    required this.analysisEndTime,
    required this.timeWindow,
    required this.timeStep,
  }) : allConjunctions = allConjunctions ?? conjunctions;

  Duration get analysisTime => analysisEndTime.difference(analysisStartTime);

  bool get wasLimited => totalObjectsAnalyzed < totalObjectsAvailable;
  
  bool get hasSignificantConjunctions => conjunctions.any((c) => c.closestDistance < RealAnalysisEngine.warningDistanceKm);
  
  bool get showingTopOnly => allConjunctions.length > conjunctions.length;
}
