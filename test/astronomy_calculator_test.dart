import 'package:flutter_test/flutter_test.dart';
import 'package:sky_map/utils/astronomy_calculator.dart';

void main() {
  group('AstronomyCalculator Tests', () {
    test('Julian Date calculation for known epoch J2000', () {
      final utcTime = DateTime.utc(2000, 1, 1, 12, 0, 0);
      final jd = AstronomyCalculator.getJulianDate(utcTime);
      expect(jd, closeTo(2451545.0, 0.1));
    });

    test('Sun position algorithm returns valid RA and Dec', () {
      final now = DateTime.now().toUtc();
      final sunPos = AstronomyCalculator.getSunEquatorialPosition(now);
      expect(sunPos['ra'], isNotNull);
      expect(sunPos['dec'], isNotNull);
      expect(sunPos['ra']! >= 0 && sunPos['ra']! <= 24, isTrue);
      expect(sunPos['dec']! >= -90 && sunPos['dec']! <= 90, isTrue);
    });

    test('Equatorial to Horizon coordinate conversion returns valid Azimuth and Altitude', () {
      final utcTime = DateTime.utc(2026, 8, 20, 12, 0, 0);
      final coords = AstronomyCalculator.equatorialToHorizon(
        rightAscensionHours: 10.0,
        declinationDegrees: 20.0,
        latitudeDegrees: 51.5074,
        longitudeDegrees: -0.1278,
        utcTime: utcTime,
      );

      expect(coords.azimuth >= 0.0 && coords.azimuth <= 360.0, isTrue);
      expect(coords.altitude >= -90.0 && coords.altitude <= 90.0, isTrue);
    });
  });
}
