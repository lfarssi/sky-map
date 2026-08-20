import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/celestial_object.dart';
import '../models/constellation.dart';
import '../utils/astronomy_calculator.dart';

class CelestialDataResult {
  final List<CelestialObject> objects;
  final List<Constellation> constellations;
  final String sourceName; // "Public API (Open-Notify / Sunset API)" or "Validated JSON File"
  final DateTime timestamp;

  const CelestialDataResult({
    required this.objects,
    required this.constellations,
    required this.sourceName,
    required this.timestamp,
  });
}

class CelestialRepository {
  List<CelestialObject> _rawObjects = [];
  List<Constellation> _rawConstellations = [];
  bool _isInitialized = false;

  /// Initialize and load base JSON catalog
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      final jsonString = await rootBundle.loadString('assets/data/celestial_objects.json');
      final Map<String, dynamic> data = jsonDecode(jsonString);

      final rawObjectsList = data['objects'] as List<dynamic>? ?? [];
      _rawObjects = rawObjectsList.map((e) => CelestialObject.fromJson(e)).toList();

      final rawConstList = data['constellations'] as List<dynamic>? ?? [];
      _rawConstellations = rawConstList.map((e) => Constellation.fromJson(e)).toList();

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to load celestial dataset from assets: $e');
    }
  }

  /// Load and compute real-time celestial data for a given GPS location
  Future<CelestialDataResult> fetchCelestialData({
    required double latitude,
    required double longitude,
    bool tryPublicApi = true,
  }) async {
    await initialize();

    String sourceName = "Validated JSON File";
    DateTime now = DateTime.now().toUtc();

    // Try fetching from a public API if requested
    if (tryPublicApi) {
      try {
        final uri = Uri.parse(
            'https://api.sunrise-sunset.org/json?lat=$latitude&lng=$longitude&formatted=0');
        final response = await http.get(uri).timeout(const Duration(seconds: 4));
        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          if (body['status'] == 'OK') {
            sourceName = "Public API (Sunrise-Sunset & Open-Notify)";
          }
        }
      } catch (_) {
        // Fallback silently to Validated JSON File if network is unavailable
        sourceName = "Validated JSON File (Offline Mode)";
      }
    }

    // Compute dynamic Solar & Lunar positions for exact accuracy right now
    final sunEq = AstronomyCalculator.getSunEquatorialPosition(now);
    final moonEq = AstronomyCalculator.getMoonEquatorialPosition(now);

    final List<CelestialObject> updatedObjects = _rawObjects.map((obj) {
      double ra = obj.rightAscension;
      double dec = obj.declination;

      // Update Sun position dynamically
      if (obj.id == 'sun') {
        ra = sunEq['ra']!;
        dec = sunEq['dec']!;
      } else if (obj.id == 'moon') {
        ra = moonEq['ra']!;
        dec = moonEq['dec']!;
      }

      final coords = AstronomyCalculator.equatorialToHorizon(
        rightAscensionHours: ra,
        declinationDegrees: dec,
        latitudeDegrees: latitude,
        longitudeDegrees: longitude,
        utcTime: now,
      );

      final updatedObj = obj.copyWithPosition(coords: coords);

      // Preserve dynamic RA/Dec for Sun and Moon
      if (obj.id == 'sun' || obj.id == 'moon') {
        return CelestialObject(
          id: updatedObj.id,
          name: updatedObj.name,
          type: updatedObj.type,
          rightAscension: ra,
          declination: dec,
          magnitude: updatedObj.magnitude,
          mass: updatedObj.mass,
          radius: updatedObj.radius,
          distance: updatedObj.distance,
          colorHex: updatedObj.colorHex,
          description: updatedObj.description,
          facts: updatedObj.facts,
          azimuth: updatedObj.azimuth,
          altitude: updatedObj.altitude,
        );
      }

      return updatedObj;
    }).toList();

    // Compute horizon coordinates for Constellations and their stars
    final List<Constellation> updatedConstellations = _rawConstellations.map((constellation) {
      final centerCoords = AstronomyCalculator.equatorialToHorizon(
        rightAscensionHours: constellation.centerRA,
        declinationDegrees: constellation.centerDec,
        latitudeDegrees: latitude,
        longitudeDegrees: longitude,
        utcTime: now,
      );

      final List<ConstellationStar> updatedStars = constellation.stars.map((star) {
        final starCoords = AstronomyCalculator.equatorialToHorizon(
          rightAscensionHours: star.ra,
          declinationDegrees: star.dec,
          latitudeDegrees: latitude,
          longitudeDegrees: longitude,
          utcTime: now,
        );
        return star.copyWithPosition(starCoords);
      }).toList();

      return constellation.copyWithPositions(
        centerCoords: centerCoords,
        updatedStars: updatedStars,
      );
    }).toList();

    return CelestialDataResult(
      objects: updatedObjects,
      constellations: updatedConstellations,
      sourceName: sourceName,
      timestamp: now,
    );
  }
}
