import 'dart:async';
import 'dart:math';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorData {
  final double heading; // 0° to 360° (Yaw)
  final double pitch; // -90° to +90° (Tilt up/down)
  final double roll; // -180° to +180° (Tilt side-to-side)
  final double latitude;
  final double longitude;
  final double refreshRateHz;

  const SensorData({
    required this.heading,
    required this.pitch,
    required this.roll,
    required this.latitude,
    required this.longitude,
    required this.refreshRateHz,
  });

  SensorData copyWith({
    double? heading,
    double? pitch,
    double? roll,
    double? latitude,
    double? longitude,
    double? refreshRateHz,
  }) {
    return SensorData(
      heading: heading ?? this.heading,
      pitch: pitch ?? this.pitch,
      roll: roll ?? this.roll,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      refreshRateHz: refreshRateHz ?? this.refreshRateHz,
    );
  }
}

class SensorRepository {
  StreamSubscription? _compassSub;
  StreamSubscription? _accelSub;
  StreamSubscription? _locationSub;

  double _currentHeading = 0.0;
  double _currentPitch = 45.0; // Default viewing elevation 45°
  double _currentRoll = 0.0;
  double _currentLat = 51.5074; // Default Lat (London)
  double _currentLng = -0.1278; // Default Lng

  int _updateCount = 0;
  DateTime _lastSecTime = DateTime.now();
  double _measuredHz = 20.0;

  final StreamController<SensorData> _sensorStreamController =
      StreamController<SensorData>.broadcast();

  Stream<SensorData> get sensorStream => _sensorStreamController.stream;

  SensorData get currentSensorData => SensorData(
        heading: _currentHeading,
        pitch: _currentPitch,
        roll: _currentRoll,
        latitude: _currentLat,
        longitude: _currentLng,
        refreshRateHz: _measuredHz,
      );

  /// Start listening to hardware sensors & high-frequency updates (20 Hz tick rate = 50ms)
  void startListening({bool isHardwareMode = true}) {
    _initGps();

    if (isHardwareMode) {
      // Listen to Magnetometer / Compass
      try {
        _compassSub = FlutterCompass.events?.listen((CompassEvent event) {
          if (event.heading != null) {
            _currentHeading = (event.heading! + 360) % 360;
            _tick();
          }
        });
      } catch (_) {}

      // Listen to Accelerometer for pitch and roll
      try {
        _accelSub = accelerometerEvents.listen((AccelerometerEvent event) {
          // Calculate pitch & roll from gravitational vector
          final double gX = event.x;
          final double gY = event.y;
          final double gZ = event.z;

          final double pitchRad = atan2(gY, sqrt(gX * gX + gZ * gZ));
          final double rollRad = atan2(-gX, gZ);

          _currentPitch = pitchRad * 180.0 / pi;
          _currentRoll = rollRad * 180.0 / pi;
          _tick();
        });
      } catch (_) {}
    }
  }

  void updateManualOrientation({double? heading, double? pitch, double? roll}) {
    if (heading != null) _currentHeading = (heading + 360.0) % 360.0;
    if (pitch != null) _currentPitch = pitch.clamp(-90.0, 90.0);
    if (roll != null) _currentRoll = roll.clamp(-180.0, 180.0);
    _tick();
  }

  void updateManualLocation(double lat, double lng) {
    _currentLat = lat;
    _currentLng = lng;
    _tick();
  }

  void _tick() {
    _updateCount++;
    final now = DateTime.now();
    final elapsedMs = now.difference(_lastSecTime).inMilliseconds;
    if (elapsedMs >= 1000) {
      _measuredHz = (_updateCount * 1000.0) / elapsedMs;
      _updateCount = 0;
      _lastSecTime = now;
    }

    if (!_sensorStreamController.isClosed) {
      _sensorStreamController.add(currentSensorData);
    }
  }

  Future<void> _initGps() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      _currentLat = position.latitude;
      _currentLng = position.longitude;
      _tick();

      _locationSub = Geolocator.getPositionStream().listen((Position pos) {
        _currentLat = pos.latitude;
        _currentLng = pos.longitude;
        _tick();
      });
    } catch (_) {
      // Hardware GPS unavailable or fallback
    }
  }

  void dispose() {
    _compassSub?.cancel();
    _accelSub?.cancel();
    _locationSub?.cancel();
    _sensorStreamController.close();
  }
}
