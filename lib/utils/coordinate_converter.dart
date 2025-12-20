import 'dart:math';

class CoordinateConverter {
  static const double earthRadiusKm = 6378.137;
  static const double earthFlattening = 1.0 / 298.257223563;
  static const double earthEccentricitySquared = 2 * earthFlattening - earthFlattening * earthFlattening;

  /// Конвертирует ECI (x,y,z в км) в географические координаты (lat, lon, alt)
  /// gmst - Greenwich Mean Sidereal Time в радианах
  static Map<String, double> eciToGeographic(double x, double y, double z, double gmst) {
    // ECI → ECEF (учитываем вращение Земли)
    final cosGmst = cos(gmst);
    final sinGmst = sin(gmst);
    
    final ecefX = x * cosGmst + y * sinGmst;
    final ecefY = -x * sinGmst + y * cosGmst;
    final ecefZ = z;

    // ECEF → lat/lon/alt
    final longitude = atan2(ecefY, ecefX);
    final p = sqrt(ecefX * ecefX + ecefY * ecefY);
    final theta = atan2(ecefZ * earthRadiusKm, p * (1 - earthEccentricitySquared));
    
    final latitude = atan2(
      ecefZ + earthEccentricitySquared * earthRadiusKm * pow(sin(theta), 3),
      p - earthEccentricitySquared * earthRadiusKm * pow(cos(theta), 3),
    );
    
    final sinLat = sin(latitude);
    final n = earthRadiusKm / sqrt(1 - earthEccentricitySquared * sinLat * sinLat);
    final altitude = p / cos(latitude) - n;

    return {
      'latitude': _radToDeg(latitude),
      'longitude': _radToDeg(longitude),
      'altitude': altitude,
    };
  }

  /// Вычисляет GMST (Greenwich Mean Sidereal Time) для заданного времени UTC
  static double calculateGMST(DateTime utc) {
    final jd = _dateTimeToJulianDate(utc);
    final t = (jd - 2451545.0) / 36525.0;
    
    // GMST в секундах
    var gmst = 67310.54841 +
        (876600.0 * 3600.0 + 8640184.812866) * t +
        0.093104 * t * t -
        6.2e-6 * t * t * t;
    
    // Конвертируем в радианы и нормализуем
    gmst = (gmst % 86400.0) / 240.0 * (pi / 180.0);
    
    return gmst;
  }

  static double _dateTimeToJulianDate(DateTime utc) {
    final year = utc.year;
    final month = utc.month;
    final day = utc.day;
    final hour = utc.hour;
    final minute = utc.minute;
    final second = utc.second + utc.millisecond / 1000.0;
    
    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;
    
    var jdn = day + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
    
    final jd = jdn + (hour - 12) / 24.0 + minute / 1440.0 + second / 86400.0;
    
    return jd.toDouble();
  }

  static double _radToDeg(double rad) => rad * 180.0 / pi;
}
