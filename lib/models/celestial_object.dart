import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../utils/astronomy_calculator.dart';

class CelestialObject extends Equatable {
  final String id;
  final String name;
  final String type; // 'star', 'planet', 'satellite', 'dwarf_planet'
  final double rightAscension; // Hours (0 - 24)
  final double declination; // Degrees (-90 to +90)
  final double magnitude;
  final String mass;
  final String radius;
  final String distance;
  final String colorHex;
  final String description;
  final List<String> facts;

  // Real-time calculated positions
  final double azimuth;
  final double altitude;

  const CelestialObject({
    required this.id,
    required this.name,
    required this.type,
    required this.rightAscension,
    required this.declination,
    required this.magnitude,
    required this.mass,
    required this.radius,
    required this.distance,
    required this.colorHex,
    required this.description,
    required this.facts,
    this.azimuth = 0.0,
    this.altitude = 0.0,
  });

  Color get color {
    final cleanHex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$cleanHex', radix: 16));
  }

  bool get isVisible => altitude > -5.0;

  CelestialObject copyWithPosition({required HorizonCoordinates coords}) {
    return CelestialObject(
      id: id,
      name: name,
      type: type,
      rightAscension: rightAscension,
      declination: declination,
      magnitude: magnitude,
      mass: mass,
      radius: radius,
      distance: distance,
      colorHex: colorHex,
      description: description,
      facts: facts,
      azimuth: coords.azimuth,
      altitude: coords.altitude,
    );
  }

  factory CelestialObject.fromJson(Map<String, dynamic> json) {
    return CelestialObject(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      rightAscension: (json['rightAscension'] as num).toDouble(),
      declination: (json['declination'] as num).toDouble(),
      magnitude: (json['magnitude'] as num).toDouble(),
      mass: json['mass'] as String? ?? 'Unknown',
      radius: json['radius'] as String? ?? 'Unknown',
      distance: json['distance'] as String? ?? 'Unknown',
      colorHex: json['colorHex'] as String? ?? '#FFFFFF',
      description: json['description'] as String? ?? '',
      facts: (json['facts'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'rightAscension': rightAscension,
      'declination': declination,
      'magnitude': magnitude,
      'mass': mass,
      'radius': radius,
      'distance': distance,
      'colorHex': colorHex,
      'description': description,
      'facts': facts,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        rightAscension,
        declination,
        magnitude,
        azimuth,
        altitude,
      ];
}
