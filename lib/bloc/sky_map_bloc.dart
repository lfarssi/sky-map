import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/celestial_repository.dart';
import '../repositories/sensor_repository.dart';
import 'sky_map_event.dart';
import 'sky_map_state.dart';

class SkyMapBloc extends Bloc<SkyMapEvent, SkyMapState> {
  final CelestialRepository celestialRepository;
  final SensorRepository sensorRepository;

  StreamSubscription<SensorData>? _sensorSubscription;
  Timer? _periodicCalculationTimer;

  SkyMapBloc({
    required this.celestialRepository,
    required this.sensorRepository,
  }) : super(const SkyMapInitial()) {
    on<InitializeSkyMapEvent>(_onInitialize);
    on<UpdateSensorDataEvent>(_onUpdateSensorData);
    on<SelectCelestialObjectEvent>(_onSelectObject);
    on<ToggleCompassLockEvent>(_onToggleCompassLock);
    on<ToggleConstellationsEvent>(_onToggleConstellations);
    on<ToggleGridsEvent>(_onToggleGrids);
    on<ToggleDataSourceEvent>(_onToggleDataSource);
    on<PanSkyMapEvent>(_onPanSkyMap);
  }

  Future<void> _onInitialize(
    InitializeSkyMapEvent event,
    Emitter<SkyMapState> emit,
  ) async {
    emit(const SkyMapLoading());
    try {
      final sensorData = sensorRepository.currentSensorData;
      final result = await celestialRepository.fetchCelestialData(
        latitude: sensorData.latitude,
        longitude: sensorData.longitude,
        tryPublicApi: true,
      );

      emit(SkyMapLoaded(
        objects: result.objects,
        constellations: result.constellations,
        heading: sensorData.heading,
        pitch: sensorData.pitch,
        roll: sensorData.roll,
        latitude: sensorData.latitude,
        longitude: sensorData.longitude,
        refreshRateHz: sensorData.refreshRateHz,
        dataSource: result.sourceName,
        isCompassLocked: true,
        usePublicApi: true,
      ));

      // Listen to high frequency sensor updates (10+ Hz)
      _sensorSubscription?.cancel();
      _sensorSubscription = sensorRepository.sensorStream.listen((data) {
        add(UpdateSensorDataEvent(data));
      });
      sensorRepository.startListening(isHardwareMode: true);

      // Periodically refresh celestial positions (every 5 seconds or on location change)
      _periodicCalculationTimer?.cancel();
      _periodicCalculationTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
        if (state is SkyMapLoaded) {
          final currentState = state as SkyMapLoaded;
          final updatedResult = await celestialRepository.fetchCelestialData(
            latitude: currentState.latitude,
            longitude: currentState.longitude,
            tryPublicApi: currentState.usePublicApi,
          );
          if (!isClosed && state is SkyMapLoaded) {
            add(UpdateSensorDataEvent(sensorRepository.currentSensorData));
          }
        }
      });
    } catch (e) {
      emit(SkyMapError('Failed to load Sky Map data: $e'));
    }
  }

  void _onUpdateSensorData(
    UpdateSensorDataEvent event,
    Emitter<SkyMapState> emit,
  ) {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      final data = event.sensorData;

      // Update heading & pitch only if compass is locked
      double newHeading = currentState.heading;
      double newPitch = currentState.pitch;

      if (currentState.isCompassLocked) {
        newHeading = data.heading;
        newPitch = data.pitch;
      }

      emit(currentState.copyWith(
        heading: newHeading,
        pitch: newPitch,
        roll: data.roll,
        latitude: data.latitude,
        longitude: data.longitude,
        refreshRateHz: data.refreshRateHz,
      ));
    }
  }

  void _onSelectObject(
    SelectCelestialObjectEvent event,
    Emitter<SkyMapState> emit,
  ) {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      emit(currentState.copyWith(
        selectedObject: event.object,
        clearSelectedObject: event.object == null,
      ));
    }
  }

  void _onToggleCompassLock(
    ToggleCompassLockEvent event,
    Emitter<SkyMapState> emit,
  ) {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      final newLockState = !currentState.isCompassLocked;
      emit(currentState.copyWith(isCompassLocked: newLockState));
    }
  }

  void _onToggleConstellations(
    ToggleConstellationsEvent event,
    Emitter<SkyMapState> emit,
  ) {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      emit(currentState.copyWith(showConstellations: !currentState.showConstellations));
    }
  }

  void _onToggleGrids(
    ToggleGridsEvent event,
    Emitter<SkyMapState> emit,
  ) {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      emit(currentState.copyWith(showGrids: !currentState.showGrids));
    }
  }

  Future<void> _onToggleDataSource(
    ToggleDataSourceEvent event,
    Emitter<SkyMapState> emit,
  ) async {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      final newUsePublicApi = !currentState.usePublicApi;

      final updatedResult = await celestialRepository.fetchCelestialData(
        latitude: currentState.latitude,
        longitude: currentState.longitude,
        tryPublicApi: newUsePublicApi,
      );

      emit(currentState.copyWith(
        usePublicApi: newUsePublicApi,
        dataSource: updatedResult.sourceName,
        objects: updatedResult.objects,
        constellations: updatedResult.constellations,
      ));
    }
  }

  void _onPanSkyMap(
    PanSkyMapEvent event,
    Emitter<SkyMapState> emit,
  ) {
    if (state is SkyMapLoaded) {
      final currentState = state as SkyMapLoaded;
      // Unlock compass when manually dragging canvas
      double newHeading = (currentState.heading - event.deltaHeading + 360.0) % 360.0;
      double newPitch = (currentState.pitch + event.deltaPitch).clamp(-90.0, 90.0);

      sensorRepository.updateManualOrientation(heading: newHeading, pitch: newPitch);

      emit(currentState.copyWith(
        heading: newHeading,
        pitch: newPitch,
        isCompassLocked: false,
      ));
    }
  }

  @override
  Future<void> close() {
    _sensorSubscription?.cancel();
    _periodicCalculationTimer?.cancel();
    sensorRepository.dispose();
    return super.close();
  }
}
