import 'dart:math';
import '../models/space_object.dart';
import '../models/risk_event.dart';
import 'tle_parser.dart';
import 'real_analysis_engine.dart';

enum AnalysisMode {
  real,
  mock,
}

class AnalysisResult {
  final List<RiskEvent> events;
  final AnalysisMode mode;
  final int totalObjectsAnalyzed;
  final int totalObjectsAvailable;
  final Duration? analysisTime;
  final SpaceObject? targetSatellite;
  final List<ConjunctionData>? conjunctions;

  AnalysisResult({
    required this.events,
    required this.mode,
    required this.totalObjectsAnalyzed,
    required this.totalObjectsAvailable,
    this.analysisTime,
    this.targetSatellite,
    this.conjunctions,
  });

  bool get wasLimited => totalObjectsAnalyzed < totalObjectsAvailable;
}

class AnalysisService {
  Future<AnalysisResult> analyzeConjunctions({
    required SpaceObject targetSatellite,
    required List<SpaceObject> potentialThreats,
    AnalysisMode mode = AnalysisMode.real,
    int? objectLimit,
    Function(double progress, String status)? onProgress,
  }) async {
    if (mode == AnalysisMode.real) {
      return _analyzeReal(targetSatellite, potentialThreats, onProgress, objectLimit);
    } else {
      return _analyzeMock(targetSatellite, potentialThreats);
    }
  }

  Future<AnalysisResult> _analyzeReal(
    SpaceObject targetSatellite,
    List<SpaceObject> threats,
    Function(double progress, String status)? onProgress,
    int? objectLimit,
  ) async {
    final result = await RealAnalysisEngine.analyzeConjunctions(
      targetSatellite: targetSatellite,
      potentialThreats: threats,
      onProgress: onProgress,
      objectLimit: objectLimit,
    );

    final filteredTop = result.conjunctions.where((c) {
      return !_shouldIgnoreConjunction(targetSatellite, c.approachingObject, c.closestDistance);
    }).toList();

    final filteredAll = result.allConjunctions.where((c) {
      return !_shouldIgnoreConjunction(targetSatellite, c.approachingObject, c.closestDistance);
    }).toList();

    final events = filteredTop.map((conjunction) {
      final distance = conjunction.closestDistance;
      final riskLevel = distance < 1.0
          ? RiskLevel.high
          : distance < 5.0
              ? RiskLevel.medium
              : RiskLevel.low;

      return RiskEvent(
        targetSatellite: conjunction.targetSatellite,
        approachingObject: conjunction.approachingObject,
        closestDistance: distance,
        timeOfClosestApproach: conjunction.timeOfClosestApproach,
        riskLevel: riskLevel,
      );
    }).toList();

    return AnalysisResult(
      events: events,
      mode: AnalysisMode.real,
      totalObjectsAnalyzed: result.totalObjectsAnalyzed,
      totalObjectsAvailable: result.totalObjectsAvailable,
      analysisTime: result.analysisTime,
      targetSatellite: targetSatellite,
      conjunctions: filteredAll,
    );
  }

  bool _shouldIgnoreConjunction(SpaceObject target, SpaceObject approaching, double distanceKm) {
    if (approaching.noradId == target.noradId) {
      return true;
    }

    if (distanceKm < 0.001) {
      return true;
    }

    // Exclude exact duplicates (sometimes different catalogs can contain identical TLE).
    final targetL1 = target.line1.trim();
    final targetL2 = target.line2.trim();
    if (targetL1.isNotEmpty && targetL2.isNotEmpty) {
      if (approaching.line1.trim() == targetL1 && approaching.line2.trim() == targetL2) {
        return true;
      }
    }

    if (distanceKm < 0.05 && _areNearlySameOrbit(target, approaching)) {
      return true;
    }

    // Special-case ISS: docked vehicles / station modules often share near-identical orbits.
    // Our simple center-of-mass distance model can't represent docking geometry,
    // so distances like < 1 m are expected artifacts and should not be shown as "collision".
    final targetName = target.name.toUpperCase();
    final isIss = targetName.contains('ISS') || target.noradId == '25544';
    if (!isIss) return false;

    if (distanceKm > 20.0) return false;

    final name = approaching.name.toUpperCase();
    const dockedKeywords = <String>[
      'ISS',
      'NAUKA',
      'ZARYA',
      'ZVEZDA',
      'UNITY',
      'HARMONY',
      'TRANQUILITY',
      'COLUMBUS',
      'KIBO',
      'PROGRESS',
      'SOYUZ',
      'DRAGON',
      'CREW DRAGON',
      'HTV',
      'KOUNOTORI',
      'H-II',
      'CYGNUS',
      'STARLINER',
    ];

    return dockedKeywords.any(name.contains);
  }

  bool _areNearlySameOrbit(SpaceObject a, SpaceObject b) {
    final ea = _tryParseOrbitElements(a.line2);
    final eb = _tryParseOrbitElements(b.line2);
    if (ea == null || eb == null) return false;

    bool closeAngle(double x, double y, double toleranceDeg) {
      final d = (x - y).abs();
      final wrapped = 360.0 - d;
      return min(d, wrapped) <= toleranceDeg;
    }

    return closeAngle(ea.inclinationDeg, eb.inclinationDeg, 0.05) &&
        closeAngle(ea.raanDeg, eb.raanDeg, 0.1) &&
        (ea.eccentricity - eb.eccentricity).abs() <= 0.0002 &&
        closeAngle(ea.argPerigeeDeg, eb.argPerigeeDeg, 0.5) &&
        closeAngle(ea.meanAnomalyDeg, eb.meanAnomalyDeg, 1.0) &&
        (ea.meanMotionRevPerDay - eb.meanMotionRevPerDay).abs() <= 0.0002;
  }

  _OrbitElements? _tryParseOrbitElements(String line2) {
    final m = RegExp(
      r'^2\s+\d+\s+([0-9.]+)\s+([0-9.]+)\s+(\d+)\s+([0-9.]+)\s+([0-9.]+)\s+([0-9.]+)',
    ).firstMatch(line2.trim());
    if (m == null) return null;

    final inc = double.tryParse(m.group(1) ?? '');
    final raan = double.tryParse(m.group(2) ?? '');
    final eccRaw = m.group(3);
    final argp = double.tryParse(m.group(4) ?? '');
    final ma = double.tryParse(m.group(5) ?? '');
    final mm = double.tryParse(m.group(6) ?? '');
    if (inc == null || raan == null || eccRaw == null || argp == null || ma == null || mm == null) {
      return null;
    }

    final ecc = double.tryParse('0.$eccRaw');
    if (ecc == null) return null;

    return _OrbitElements(
      inclinationDeg: inc,
      raanDeg: raan,
      eccentricity: ecc,
      argPerigeeDeg: argp,
      meanAnomalyDeg: ma,
      meanMotionRevPerDay: mm,
    );
  }

  Future<AnalysisResult> _analyzeMock(
    SpaceObject targetSatellite,
    List<SpaceObject> threats,
  ) async {
    final random = Random();
    final events = <RiskEvent>[];
    final now = DateTime.now().toUtc();

    final validThreats = threats.where((threat) {
      return TLEParser.parseTLE(threat.line1, threat.line2);
    }).toList();

    final count = min(10, validThreats.length);
    for (int i = 0; i < count; i++) {
      final distance = 0.5 + random.nextDouble() * 15;
      final hours = random.nextInt(24);
      final minutes = random.nextInt(60);

      final riskLevel = distance < 1.0
          ? RiskLevel.high
          : distance < 5.0
              ? RiskLevel.medium
              : RiskLevel.low;

      events.add(RiskEvent(
        targetSatellite: targetSatellite,
        approachingObject: validThreats[i],
        closestDistance: distance,
        timeOfClosestApproach: now.add(Duration(hours: hours, minutes: minutes)),
        riskLevel: riskLevel,
      ));
    }

    events.sort((a, b) => a.closestDistance.compareTo(b.closestDistance));

    return AnalysisResult(
      events: events,
      mode: AnalysisMode.mock,
      totalObjectsAnalyzed: count,
      totalObjectsAvailable: validThreats.length,
    );
  }
}

class _OrbitElements {
  final double inclinationDeg;
  final double raanDeg;
  final double eccentricity;
  final double argPerigeeDeg;
  final double meanAnomalyDeg;
  final double meanMotionRevPerDay;

  _OrbitElements({
    required this.inclinationDeg,
    required this.raanDeg,
    required this.eccentricity,
    required this.argPerigeeDeg,
    required this.meanAnomalyDeg,
    required this.meanMotionRevPerDay,
  });
}
