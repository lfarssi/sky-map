import 'package:equatable/equatable.dart';
import '../models/celestial_object.dart';
import '../repositories/sensor_repository.dart';

abstract class SkyMapEvent extends Equatable {
  const SkyMapEvent();

  @override
  List<Object?> get props => [];
}

/// Event triggered when Sky Map initial loads
class InitializeSkyMapEvent extends SkyMapEvent {
  const InitializeSkyMapEvent();
}

/// Event triggered on sensor/orientation updates (10+ Hz)
class UpdateSensorDataEvent extends SkyMapEvent {
  final SensorData sensorData;

  const UpdateSensorDataEvent(this.sensorData);

  @override
  List<Object?> get props => [sensorData];
}

/// Event triggered when user selects a celestial object on canvas or search
class SelectCelestialObjectEvent extends SkyMapEvent {
  final CelestialObject? object;

  const SelectCelestialObjectEvent(this.object);

  @override
  List<Object?> get props => [object];
}

/// Toggle hardware compass lock vs gesture pan mode
class ToggleCompassLockEvent extends SkyMapEvent {
  const ToggleCompassLockEvent();
}

/// Toggle constellation vector rendering
class ToggleConstellationsEvent extends SkyMapEvent {
  const ToggleConstellationsEvent();
}

/// Toggle celestial coordinate grid (Az/Alt lines)
class ToggleGridsEvent extends SkyMapEvent {
  const ToggleGridsEvent();
}

/// Switch data source mode (Public API vs Valid JSON File)
class ToggleDataSourceEvent extends SkyMapEvent {
  const ToggleDataSourceEvent();
}

/// User pan gesture on canvas
class PanSkyMapEvent extends SkyMapEvent {
  final double deltaHeading;
  final double deltaPitch;

  const PanSkyMapEvent({required this.deltaHeading, required this.deltaPitch});

  @override
  List<Object?> get props => [deltaHeading, deltaPitch];
}
