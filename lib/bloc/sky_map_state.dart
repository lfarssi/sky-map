import 'package:equatable/equatable.dart';
import '../models/celestial_object.dart';
import '../models/constellation.dart';

abstract class SkyMapState extends Equatable {
  const SkyMapState();

  @override
  List<Object?> get props => [];
}

class SkyMapInitial extends SkyMapState {
  const SkyMapInitial();
}

class SkyMapLoading extends SkyMapState {
  const SkyMapLoading();
}

class SkyMapLoaded extends SkyMapState {
  final List<CelestialObject> objects;
  final List<Constellation> constellations;
  final CelestialObject? selectedObject;
  final double heading; // 0-360°
  final double pitch; // -90 to +90°
  final double roll;
  final double latitude;
  final double longitude;
  final double refreshRateHz;
  final String dataSource; // "Public API" or "Validated JSON File"
  final bool isCompassLocked;
  final bool showConstellations;
  final bool showGrids;
  final bool usePublicApi;

  const SkyMapLoaded({
    required this.objects,
    required this.constellations,
    this.selectedObject,
    required this.heading,
    required this.pitch,
    required this.roll,
    required this.latitude,
    required this.longitude,
    required this.refreshRateHz,
    required this.dataSource,
    this.isCompassLocked = true,
    this.showConstellations = true,
    this.showGrids = true,
    this.usePublicApi = true,
  });

  SkyMapLoaded copyWith({
    List<CelestialObject>? objects,
    List<Constellation>? constellations,
    CelestialObject? selectedObject,
    bool clearSelectedObject = false,
    double? heading,
    double? pitch,
    double? roll,
    double? latitude,
    double? longitude,
    double? refreshRateHz,
    String? dataSource,
    bool? isCompassLocked,
    bool? showConstellations,
    bool? showGrids,
    bool? usePublicApi,
  }) {
    return SkyMapLoaded(
      objects: objects ?? this.objects,
      constellations: constellations ?? this.constellations,
      selectedObject: clearSelectedObject ? null : (selectedObject ?? this.selectedObject),
      heading: heading ?? this.heading,
      pitch: pitch ?? this.pitch,
      roll: roll ?? this.roll,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      refreshRateHz: refreshRateHz ?? this.refreshRateHz,
      dataSource: dataSource ?? this.dataSource,
      isCompassLocked: isCompassLocked ?? this.isCompassLocked,
      showConstellations: showConstellations ?? this.showConstellations,
      showGrids: showGrids ?? this.showGrids,
      usePublicApi: usePublicApi ?? this.usePublicApi,
    );
  }

  @override
  List<Object?> get props => [
        objects,
        constellations,
        selectedObject,
        heading,
        pitch,
        roll,
        latitude,
        longitude,
        refreshRateHz,
        dataSource,
        isCompassLocked,
        showConstellations,
        showGrids,
        usePublicApi,
      ];
}

class SkyMapError extends SkyMapState {
  final String message;

  const SkyMapError(this.message);

  @override
  List<Object?> get props => [message];
}
