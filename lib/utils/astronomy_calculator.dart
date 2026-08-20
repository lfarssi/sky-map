import 'dart:math';

/// A class representing Horizon Coordinates (Azimuth & Altitude in degrees)
class HorizonCoordinates {
  final double azimuth; // 0° to 360° (0 = North, 90 = East, 180 = South, 270 = West)
  final double altitude; // -90° to +90° (0 = Horizon, +90 = Zenith, -90 = Nadir)

  const HorizonCoordinates({required this.azimuth, required this.altitude});

  bool get isVisible => altitude > -5.0; // Visible if above or near horizon

  @override
  String toString() => 'Az: ${azimuth.toStringAsFixed(1)}°, Alt: ${altitude.toStringAsFixed(1)}°';
}

/// Utility for astronomical coordinate conversions and real-time planetary math
class AstronomyCalculator {
  /// Convert UTC DateTime to Julian Date (JD)
  static double getJulianDate(DateTime utcTime) {
    final int year = utcTime.year;
    final int month = utcTime.month;
    final double day = utcTime.day +
        (utcTime.hour + utcTime.minute / 60.0 + utcTime.second / 3600.0) / 24.0;

    int y = year;
    int m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }

    final int a = (y / 100).floor();
    final int b = 2 - a + (a / 4).floor();

    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  /// Calculate Greenwich Mean Sidereal Time (GMST) in hours
  static double getGMST(DateTime utcTime) {
    final double jd = getJulianDate(utcTime);
    final double d = jd - 2451545.0; // Days since J2000.0
    double gmst = 18.697374558 + 24.06570982441908 * d;
    gmst = gmst % 24.0;
    if (gmst < 0) gmst += 24.0;
    return gmst;
  }

  /// Calculate Local Sidereal Time (LST) in hours for a given longitude (degrees)
  static double getLST(DateTime utcTime, double longitude) {
    final double gmst = getGMST(utcTime);
    double lst = gmst + (longitude / 15.0);
    lst = lst % 24.0;
    if (lst < 0) lst += 24.0;
    return lst;
  }

  /// Convert Equatorial Coordinates (RA in hours, Dec in degrees)
  /// to Horizon Coordinates (Azimuth, Altitude in degrees) given Lat/Long & UTC
  static HorizonCoordinates equatorialToHorizon({
    required double rightAscensionHours,
    required double declinationDegrees,
    required double latitudeDegrees,
    required double longitudeDegrees,
    required DateTime utcTime,
  }) {
    final double lstHours = getLST(utcTime, longitudeDegrees);
    double haHours = lstHours - rightAscensionHours;
    haHours = haHours % 24.0;
    if (haHours < 0) haHours += 24.0;

    final double haRad = (haHours * 15.0) * pi / 180.0;
    final double decRad = declinationDegrees * pi / 180.0;
    final double latRad = latitudeDegrees * pi / 180.0;

    // Altitude calculation
    final double sinAlt = sin(decRad) * sin(latRad) +
        cos(decRad) * cos(latRad) * cos(haRad);
    final double altRad = asin(sinAlt.clamp(-1.0, 1.0));
    final double altDeg = altRad * 180.0 / pi;

    // Azimuth calculation
    final double cosAz = (sin(decRad) - sin(latRad) * sinAlt) /
        (cos(latRad) * cos(altRad));
    final double sinAz = -cos(decRad) * sin(haRad) / cos(altRad);

    double azRad = atan2(sinAz, cosAz);
    double azDeg = azRad * 180.0 / pi;
    if (azDeg < 0) azDeg += 360.0;

    return HorizonCoordinates(azimuth: azDeg, altitude: altDeg);
  }

  /// Dynamic Solar Position Algorithm: Returns accurate (RA in hours, Dec in degrees) for Sun
  static Map<String, double> getSunEquatorialPosition(DateTime utcTime) {
    final double jd = getJulianDate(utcTime);
    final double n = jd - 2451545.0; // Days since J2000.0

    // Mean longitude of Sun
    double L = (280.460 + 0.9856474 * n) % 360.0;
    if (L < 0) L += 360.0;

    // Mean anomaly of Sun
    double g = (357.528 + 0.9856003 * n) % 360.0;
    if (g < 0) g += 360.0;

    final double gRad = g * pi / 180.0;

    // Ecliptic longitude
    final double lambda = L + 1.915 * sin(gRad) + 0.020 * sin(2 * gRad);
    final double lambdaRad = lambda * pi / 180.0;

    // Obliquity of ecliptic
    final double epsilon = (23.439 - 0.0000004 * n) * pi / 180.0;

    // Right Ascension & Declination
    final double alphaRad = atan2(cos(epsilon) * sin(lambdaRad), cos(lambdaRad));
    double alphaHours = (alphaRad * 180.0 / pi) / 15.0;
    if (alphaHours < 0) alphaHours += 24.0;

    final double deltaRad = asin(sin(epsilon) * sin(lambdaRad));
    final double deltaDeg = deltaRad * 180.0 / pi;

    return {'ra': alphaHours, 'dec': deltaDeg};
  }

  /// Dynamic Lunar Position Algorithm: Approximate (RA in hours, Dec in degrees) for Moon
  static Map<String, double> getMoonEquatorialPosition(DateTime utcTime) {
    final double jd = getJulianDate(utcTime);
    final double d = jd - 2451545.0;

    // Lunar orbital elements
    final double L = (218.316 + 13.176396 * d) % 360.0;
    final double M = (134.963 + 13.064993 * d) % 360.0;
    final double F = (93.272 + 13.229350 * d) % 360.0;

    final double lRad = L * pi / 180.0;
    final double mRad = M * pi / 180.0;
    final double fRad = F * pi / 180.0;

    final double longitude = L + 6.289 * sin(mRad);
    final double latitude = 5.128 * sin(fRad);

    final double longRad = longitude * pi / 180.0;
    final double latRad = latitude * pi / 180.0;
    final double epsRad = 23.439 * pi / 180.0;

    final double sinDec = sin(latRad) * cos(epsRad) +
        cos(latRad) * sin(epsRad) * sin(longRad);
    final double decDeg = asin(sinDec.clamp(-1.0, 1.0)) * 180.0 / pi;

    final double y = sin(longRad) * cos(epsRad) - tan(latRad) * sin(epsRad);
    final double x = cos(longRad);
    double raHours = (atan2(y, x) * 180.0 / pi) / 15.0;
    if (raHours < 0) raHours += 24.0;

    return {'ra': raHours, 'dec': decDeg};
  }
}
