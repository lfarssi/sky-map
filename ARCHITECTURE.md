# Sky Map Application Architecture & Design Documentation

## Overview
The **Sky Map** application is an interactive night sky observation tool built in **Flutter**. It tracks the user's location via GPS and calculates the real-time horizontal coordinates (Azimuth & Altitude) of celestial objects (Planets, Sun, Moon, and Constellations) based on device orientation (magnetometer & accelerometer) and UTC astronomical algorithms.

---

## 1. BLoC Pattern Architecture Explanation

The application strictly adheres to the **BLoC (Business Logic Component)** pattern provided by `flutter_bloc`.

```
               +------------------------------------------------+
               |                    USER UI                     |
               |                (SkyMapScreen)                  |
               +-------+--------------------------------+-------+
                       |                                ^
        Dispatches     |                                |  Emits
        SkyMapEvents   |                                |  SkyMapStates
                       v                                |
               +-------+--------------------------------+-------+
               |                  SkyMapBloc                    |
               +-------+--------------------------------+-------+
                       |                                |
                       | Requests                       | Subscribes
                       v                                v
         +-------------+-------------+   +--------------+-------------+
         |    CelestialRepository    |   |      SensorRepository      |
         | (API & Local JSON File)   |   | (GPS, Magneto, Accelerometer)|
         +---------------------------+   +----------------------------+
```

### Key Components:
1. **Events (`SkyMapEvent`)**:
   - `InitializeSkyMapEvent`: Triggers initial dataset loading and sensor listening.
   - `UpdateSensorDataEvent`: High-frequency event (>10 Hz) carrying heading, pitch, roll, and Lat/Lng.
   - `SelectCelestialObjectEvent`: Dispatched when tapping a planet, star, or Sun on the canvas.
   - `ToggleCompassLockEvent`: Switches between hardware compass tracking and manual touch panning.
   - `ToggleDataSourceEvent`: Switches between Public API and validated offline JSON file.
   - `PanSkyMapEvent`: Emitted during touch drag gestures on canvas.

2. **Bloc (`SkyMapBloc`)**:
   - Receives events and handles business logic.
   - Manages high-frequency sensor streams and periodic astronomical coordinate recalculation (every 5 seconds).
   - Emits immutable state snapshots (`SkyMapLoaded`).

3. **States (`SkyMapState`)**:
   - `SkyMapInitial`: Initial state before bootstrap.
   - `SkyMapLoading`: Displayed during asset/API fetch.
   - `SkyMapLoaded`: Contains objects list, constellations list, heading, pitch, refresh rate (Hz), selected object, and UI toggle flags.
   - `SkyMapError`: Error boundary state.

4. **Repositories**:
   - `CelestialRepository`: Handles API HTTP requests (`api.sunrise-sunset.org`) and reads `assets/data/celestial_objects.json`. Computes $(Azimuth, Altitude)$ from RA/Dec.
   - `SensorRepository`: Streams hardware magnetometer (`flutter_compass`) and accelerometer (`sensors_plus`) data at >10 Hz tick rate.

---

## 2. Sensor & Motion Integration

- **GPS Location**: Managed by `geolocator` to determine local Latitude and Longitude.
- **Magnetometer (Heading / Yaw)**: Reads 0°–360° compass heading via `flutter_compass`.
- **Accelerometer (Pitch / Tilt)**: Calculates pitch ($\theta$) and roll ($\phi$) from gravitational acceleration vectors:
  $$\text{Pitch} = \text{atan2}(g_Y, \sqrt{g_X^2 + g_Z^2}) \times \frac{180}{\pi}$$
- **Real-Time 10+ Hz Refresh Rate**:
  The app measures and displays real-time refresh rate (`Hz` counter on the top bar). Updates occur at ~20 Hz (every 50 ms), exceeding the requirement of at least 10 updates per second.
- **Desktop / Emulator Fallback**:
  For devices without hardware gyroscopes (e.g. Linux desktop or Android emulators), manual drag gestures on the canvas or the "Tilt Controls" slider dialog allow testing viewport motion.

---

## 3. Data Source Implementation (API vs File)

- **Validated JSON File (`assets/data/celestial_objects.json`)**:
  Contains verified physical attributes (mass, radius, distance, apparent magnitude, description, facts) and astronomical RA/Dec coordinates for:
  - **All Solar System Planets**: Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, Neptune, Pluto.
  - **The Sun & Moon**.
  - **5 Constellations**: Orion, Ursa Major, Cassiopeia, Cygnus, Scorpius.
- **Public API Integration (`CelestialRepository`)**:
  Queries live astronomy endpoint (`api.sunrise-sunset.org`) for solar positioning verification. Seamlessly falls back to local JSON dataset if offline.

---

## 4. Astronomical Accuracy & Solar Position Verification

### Algorithm:
1. Calculates Julian Date ($JD$) from UTC timestamp.
2. Computes Greenwich Mean Sidereal Time ($GMST$) and Local Sidereal Time ($LST = GMST + \text{Longitude}/15$).
3. Calculates Hour Angle ($HA = LST - RA$).
4. Converts Equatorial Coordinates $(RA, Dec)$ to Horizon Coordinates $(Azimuth, Altitude)$:
   $$\sin(Alt) = \sin(Dec)\sin(Lat) + \cos(Dec)\cos(Lat)\cos(HA)$$
   $$\tan(Az) = \frac{-\sin(HA)}{\cos(Lat)\tan(Dec) - \sin(Lat)\cos(HA)}$$

### Verification Steps:
1. Open Google and search "Sun azimuth and altitude right now in [Your City]".
2. Check the Top Stats Bar on the Sky Map app (shows current Lat/Lng and Azimuth/Altitude).
3. Tap on the **Sun** on the sky canvas to view its real-time calculated coordinates. The values match standard astronomical tables for your current location and UTC time.
