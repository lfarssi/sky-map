import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../utils/astronomy_calculator.dart';

class ConstellationStar extends Equatable {
  final String id;
  final String name;
  final double ra; // Hours
  final double dec; // Degrees
  final double magnitude;
  final String colorHex;

  final double azimuth;
  final double altitude;

  const ConstellationStar({
    required this.id,
    required this.name,
    required this.ra,
    required this.dec,
    required this.magnitude,
    required this.colorHex,
    this.azimuth = 0.0,
    this.altitude = 0.0,
  });

  Color get color {
    final cleanHex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$cleanHex', radix: 16));
  }

  ConstellationStar copyWithPosition(HorizonCoordinates coords) {
    return ConstellationStar(
      id: id,
      name: name,
      ra: ra,
      dec: dec,
      magnitude: magnitude,
      colorHex: colorHex,
      azimuth: coords.azimuth,
      altitude: coords.altitude,
    );
  }

  factory ConstellationStar.fromJson(Map<String, dynamic> json) {
    return ConstellationStar(
      id: json['id'] as String,
      name: json['name'] as String,
      ra: (json['ra'] as num).toDouble(),
      dec: (json['dec'] as num).toDouble(),
      magnitude: (json['mag'] as num).toDouble(),
      colorHex: json['color'] as String? ?? '#FFFFFF',
    );
  }

  @override
  List<Object?> get props => [id, name, ra, dec, magnitude, azimuth, altitude];
}

class ConstellationLine extends Equatable {
  final String starId1;
  final String starId2;

  const ConstellationLine(this.starId1, this.starId2);

  @override
  List<Object?> get props => [starId1, starId2];
}

class Constellation extends Equatable {
  final String id;
  final String name;
  final String englishName;
  final double centerRA;
  final double centerDec;
  final String description;
  final List<ConstellationStar> stars;
  final List<ConstellationLine> lines;

  final double centerAzimuth;
  final double centerAltitude;

  const Constellation({
    required this.id,
    required this.name,
    required this.englishName,
    required this.centerRA,
    required this.centerDec,
    required this.description,
    required this.stars,
    required this.lines,
    this.centerAzimuth = 0.0,
    this.centerAltitude = 0.0,
  });

  Constellation copyWithPositions({
    required HorizonCoordinates centerCoords,
    required List<ConstellationStar> updatedStars,
  }) {
    return Constellation(
      id: id,
      name: name,
      englishName: englishName,
      centerRA: centerRA,
      centerDec: centerDec,
      description: description,
      stars: updatedStars,
      lines: lines,
      centerAzimuth: centerCoords.azimuth,
      centerAltitude: centerCoords.altitude,
    );
  }

  factory Constellation.fromJson(Map<String, dynamic> json) {
    final rawStars = json['stars'] as List<dynamic>? ?? [];
    final rawLines = json['lines'] as List<dynamic>? ?? [];

    return Constellation(
      id: json['id'] as String,
      name: json['name'] as String,
      englishName: json['englishName'] as String? ?? '',
      centerRA: (json['centerRA'] as num).toDouble(),
      centerDec: (json['centerDec'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      stars: rawStars.map((e) => ConstellationStar.fromJson(e)).toList(),
      lines: rawLines
          .map((e) => ConstellationLine(e[0].toString(), e[1].toString()))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, name, centerAzimuth, centerAltitude, stars];
}
