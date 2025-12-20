import 'space_object.dart';

class RiskEvent {
  final SpaceObject targetSatellite;
  final SpaceObject approachingObject;
  final double closestDistance;
  final DateTime timeOfClosestApproach;
  final RiskLevel riskLevel;

  RiskEvent({
    required this.targetSatellite,
    required this.approachingObject,
    required this.closestDistance,
    required this.timeOfClosestApproach,
    required this.riskLevel,
  });

  RiskLevel calculateRiskLevel() {
    if (closestDistance < 1.0) {
      return RiskLevel.high;
    } else if (closestDistance < 5.0) {
      return RiskLevel.medium;
    } else {
      return RiskLevel.low;
    }
  }
}

enum RiskLevel {
  low,
  medium,
  high,
}

extension RiskLevelExtension on RiskLevel {
  String get emoji {
    switch (this) {
      case RiskLevel.low:
        return '🟢';
      case RiskLevel.medium:
        return '🟡';
      case RiskLevel.high:
        return '🔴';
    }
  }
}
