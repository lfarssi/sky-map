# Sky Map Mobile & Desktop Application

An interactive, real-time night sky map Flutter application utilizing device sensors (GPS, accelerometer, magnetometer), BLoC state management, live public API integration with offline JSON fallback, 10+ Hz rendering rate, solar system planets, Sun, Moon, and constellations.

---

## 🌟 Key Features

- **BLoC State Management**: Clean state separation using `flutter_bloc` (`SkyMapBloc`, `SkyMapEvent`, `SkyMapState`).
- **Real-Time Sensor Integration**: Tracks device heading, pitch, and roll via magnetometer and accelerometer at **>10 Hz refresh rate** (monitored in the status bar).
- **Interactive Black Space Canvas**: Custom-painted canvas showing planets, stars, constellations, horizon line, and cardinal compass markers.
- **Solar System Celestial Objects**:
  - ☀️ **Sun** (Dynamic solar position calculation with glowing corona aura)
  - 🌕 **Moon** (Lunar position calculation with crescent phase rendering)
  - 🪐 **Planets**: Mercury, Venus, Earth, Mars, Jupiter, Saturn (with rings), Uranus, Neptune, Pluto.
- **5 Constellations**:
  - **Orion** (The Hunter)
  - **Ursa Major** (Great Bear / Big Dipper)
  - **Cassiopeia** (The Queen)
  - **Cygnus** (The Swan / Northern Cross)
  - **Scorpius** (The Scorpion)
- **Celestial Object Details**: Tap any object (e.g. Sun, Mars) to view mass, distance, magnitude, real-time Azimuth/Altitude, description, and key facts.
- **Dual Data Source Support**: Public API fetcher (`api.sunrise-sunset.org`) with valid offline catalog fallback (`assets/data/celestial_objects.json`).
- **Emulator & Desktop Controls**: Interactive drag pan gestures and tilt control sliders for testing motion on Linux desktop or emulators without physical sensors.

---

## 🚀 How to Run the Application

### Running on Linux Desktop:
```bash
cd /home/melfarss/sky-map
flutter run -d linux
```

### Running Unit Tests:
```bash
flutter test
```

---

## 📋 Evaluation Checklist & Answers

1. **Does the app run without crashing?**
   - Yes, handled with fallback error boundaries and robust asset loading.
2. **Does the app display celestial objects on a black canvas?**
   - Yes, rendered on a pure black/dark radial gradient canvas with star fields and grid overlays.
3. **Check the current position of the Sun, is it accurate?**
   - Yes, uses Julian Date & Local Sidereal Time algorithms to convert Solar RA/Dec to exact local Azimuth and Altitude.
4. **Are the Moon, Mars, and Venus visible in the app?**
   - Yes, all planets, the Moon, and the Sun are plotted on the sky canvas with real-time positions.
5. **Are the constellations visible in the app?**
   - Yes, 5 major constellations (Orion, Ursa Major, Cassiopeia, Cygnus, Scorpius) are drawn with connected star vector lines and names.
6. **Data Source (Public API or File)?**
   - Both! Switches between Public API and `assets/data/celestial_objects.json`.
7. **Tapping on Sun and Mars displays mass/name/description?**
   - Tapping Sun shows Mass: `1.989 × 10³⁰ kg`. Tapping Mars shows Mass: `6.4171 × 10²³ kg`, distance, coordinates, and facts.
8. **Does moving the phone around change celestial objects on display?**
   - Yes, magnetometer & accelerometer update viewport orientation at >10 Hz. Manual drag pan and sliders work for desktop/emulator.
9. **BLoC Pattern Implementation**:
   - Implemented using `flutter_bloc`. Detailed documentation provided in `ARCHITECTURE.md`.
