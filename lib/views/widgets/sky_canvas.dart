import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/celestial_object.dart';
import '../../models/constellation.dart';

class SkyCanvas extends StatelessWidget {
  final List<CelestialObject> objects;
  final List<Constellation> constellations;
  final CelestialObject? selectedObject;
  final double heading; // Azimuth yaw (0-360°)
  final double pitch; // Altitude tilt (-90 to +90°)
  final bool showConstellations;
  final bool showGrids;
  final Function(CelestialObject object) onObjectSelected;
  final Function(double deltaHeading, double deltaPitch) onPanUpdate;

  const SkyCanvas({
    super.key,
    required this.objects,
    required this.constellations,
    this.selectedObject,
    required this.heading,
    required this.pitch,
    required this.showConstellations,
    required this.showGrids,
    required this.onObjectSelected,
    required this.onPanUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) {
        // Convert screen delta to degrees based on sensitivity
        const sensitivity = 0.15;
        final deltaHeading = details.delta.dx * sensitivity;
        final deltaPitch = details.delta.dy * sensitivity;
        onPanUpdate(deltaHeading, deltaPitch);
      },
      onTapDown: (details) {
        final RenderBox box = context.findRenderObject() as RenderBox;
        final Offset localPos = details.localPosition;
        final Size size = box.size;

        _handleHitTest(localPos, size);
      },
      child: CustomPaint(
        size: Size.infinite,
        painter: SkyPainter(
          objects: objects,
          constellations: constellations,
          selectedObject: selectedObject,
          heading: heading,
          pitch: pitch,
          showConstellations: showConstellations,
          showGrids: showGrids,
        ),
      ),
    );
  }

  void _handleHitTest(Offset tapPos, Size size) {
    CelestialObject? closestObj;
    double minDistance = double.infinity;

    final fovX = 70.0; // degrees
    final fovY = (fovX * (size.height / size.width));

    for (final obj in objects) {
      final pos = _projectAzAltToScreen(
        azimuth: obj.azimuth,
        altitude: obj.altitude,
        heading: heading,
        pitch: pitch,
        screenSize: size,
        fovX: fovX,
        fovY: fovY,
      );

      if (pos != null) {
        final dist = (pos - tapPos).distance;
        if (dist < 40.0 && dist < minDistance) {
          minDistance = dist;
          closestObj = obj;
        }
      }
    }

    if (closestObj != null) {
      onObjectSelected(closestObj);
    }
  }

  static Offset? _projectAzAltToScreen({
    required double azimuth,
    required double altitude,
    required double heading,
    required double pitch,
    required Size screenSize,
    required double fovX,
    required double fovY,
  }) {
    // Difference in azimuth (-180 to +180)
    double deltaAz = azimuth - heading;
    while (deltaAz > 180.0) {
      deltaAz -= 360.0;
    }
    while (deltaAz < -180.0) {
      deltaAz += 360.0;
    }

    // Difference in altitude
    double deltaAlt = altitude - pitch;

    // Check if within FOV range plus margin
    if (deltaAz.abs() > fovX / 1.5 || deltaAlt.abs() > fovY / 1.5) {
      return null;
    }

    // Convert angle deltas to screen offset
    final double centerX = screenSize.width / 2.0;
    final double centerY = screenSize.height / 2.0;

    final double x = centerX + (deltaAz / (fovX / 2.0)) * (screenSize.width / 2.0);
    final double y = centerY - (deltaAlt / (fovY / 2.0)) * (screenSize.height / 2.0);

    return Offset(x, y);
  }
}

class SkyPainter extends CustomPainter {
  final List<CelestialObject> objects;
  final List<Constellation> constellations;
  final CelestialObject? selectedObject;
  final double heading;
  final double pitch;
  final bool showConstellations;
  final bool showGrids;

  SkyPainter({
    required this.objects,
    required this.constellations,
    this.selectedObject,
    required this.heading,
    required this.pitch,
    required this.showConstellations,
    required this.showGrids,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double fovX = 70.0;
    final double fovY = (fovX * (size.height / size.width));

    // 1. Black Canvas Background
    final bgPaint = Paint()..color = const Color(0xFF020208);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Deep space radial glow gradient
    final Rect bgRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final Gradient spaceGrad = RadialGradient(
      center: Alignment.center,
      radius: 1.2,
      colors: [
        const Color(0xFF0D1127),
        const Color(0xFF04060F),
        const Color(0xFF000000),
      ],
    );
    canvas.drawRect(bgRect, Paint()..shader = spaceGrad.createShader(bgRect));

    // 2. Background Star Field
    _drawBackgroundStarField(canvas, size);

    // 3. Grid Lines & Horizon
    if (showGrids) {
      _drawCelestialGrids(canvas, size, fovX, fovY);
    }
    _drawHorizonAndCompass(canvas, size, fovX, fovY);

    // 4. Constellations & Lines
    if (showConstellations) {
      _drawConstellations(canvas, size, fovX, fovY);
    }

    // 5. Celestial Objects (Sun, Moon, Planets)
    _drawCelestialObjects(canvas, size, fovX, fovY);
  }

  void _drawBackgroundStarField(Canvas canvas, Size size) {
    final Random rand = Random(42); // Fixed seed for consistent background stars
    final starPaint = Paint()..color = Colors.white;

    for (int i = 0; i < 150; i++) {
      final double x = rand.nextDouble() * size.width;
      final double y = rand.nextDouble() * size.height;
      final double radius = rand.nextDouble() * 1.5 + 0.5;
      final double opacity = rand.nextDouble() * 0.7 + 0.3;

      starPaint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }
  }

  void _drawCelestialGrids(Canvas canvas, Size size, double fovX, double fovY) {
    final gridPaint = Paint()
      ..color = Colors.cyan.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Altitude lines at 0°, 30°, 60°
    for (double alt = -60; alt <= 90; alt += 30) {
      final List<Offset> points = [];
      for (double az = 0; az <= 360; az += 5) {
        final pos = SkyCanvas._projectAzAltToScreen(
          azimuth: az,
          altitude: alt,
          heading: heading,
          pitch: pitch,
          screenSize: size,
          fovX: fovX,
          fovY: fovY,
        );
        if (pos != null) points.add(pos);
      }
      for (int i = 0; i < points.length - 1; i++) {
        if ((points[i] - points[i + 1]).distance < 100) {
          canvas.drawLine(points[i], points[i + 1], gridPaint);
        }
      }
    }
  }

  void _drawHorizonAndCompass(Canvas canvas, Size size, double fovX, double fovY) {
    // Horizon line (Altitude 0°)
    final horizonPaint = Paint()
      ..color = const Color(0xFF00FFCC).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final List<Offset> horizonPoints = [];
    final cardinalPoints = <String, double>{
      'N': 0,
      'NE': 45,
      'E': 90,
      'SE': 135,
      'S': 180,
      'SW': 225,
      'W': 270,
      'NW': 315
    };

    for (double az = 0; az <= 360; az += 2) {
      final pos = SkyCanvas._projectAzAltToScreen(
        azimuth: az,
        altitude: 0.0,
        heading: heading,
        pitch: pitch,
        screenSize: size,
        fovX: fovX,
        fovY: fovY,
      );
      if (pos != null) horizonPoints.add(pos);
    }

    for (int i = 0; i < horizonPoints.length - 1; i++) {
      if ((horizonPoints[i] - horizonPoints[i + 1]).distance < 80) {
        canvas.drawLine(horizonPoints[i], horizonPoints[i + 1], horizonPaint);
      }
    }

    // Cardinal direction text labels
    cardinalPoints.forEach((label, az) {
      final pos = SkyCanvas._projectAzAltToScreen(
        azimuth: az,
        altitude: 0.0,
        heading: heading,
        pitch: pitch,
        screenSize: size,
        fovX: fovX,
        fovY: fovY,
      );

      if (pos != null) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: (label == 'N') ? Colors.redAccent : Colors.cyanAccent,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        textPainter.paint(
            canvas, Offset(pos.dx - textPainter.width / 2, pos.dy - 20));
      }
    });
  }

  void _drawConstellations(Canvas canvas, Size size, double fovX, double fovY) {
    final linePaint = Paint()
      ..color = Colors.lightBlueAccent.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final starPaint = Paint()..style = PaintingStyle.fill;

    for (final constellation in constellations) {
      final Map<String, Offset> starScreenPositions = {};

      for (final star in constellation.stars) {
        final pos = SkyCanvas._projectAzAltToScreen(
          azimuth: star.azimuth,
          altitude: star.altitude,
          heading: heading,
          pitch: pitch,
          screenSize: size,
          fovX: fovX,
          fovY: fovY,
        );

        if (pos != null) {
          starScreenPositions[star.id] = pos;

          // Draw star node
          starPaint.color = star.color;
          canvas.drawCircle(pos, 2.5, starPaint);
        }
      }

      // Draw constellation lines
      for (final line in constellation.lines) {
        final p1 = starScreenPositions[line.starId1];
        final p2 = starScreenPositions[line.starId2];

        if (p1 != null && p2 != null) {
          canvas.drawLine(p1, p2, linePaint);
        }
      }

      // Draw constellation center label
      final centerPos = SkyCanvas._projectAzAltToScreen(
        azimuth: constellation.centerAzimuth,
        altitude: constellation.centerAltitude,
        heading: heading,
        pitch: pitch,
        screenSize: size,
        fovX: fovX,
        fovY: fovY,
      );

      if (centerPos != null) {
        final labelPainter = TextPainter(
          text: TextSpan(
            text: '${constellation.name.toUpperCase()}\n(${constellation.englishName})',
            style: TextStyle(
              color: Colors.blueAccent.withValues(alpha: 0.8),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout();

        labelPainter.paint(
            canvas, Offset(centerPos.dx - labelPainter.width / 2, centerPos.dy));
      }
    }
  }

  void _drawCelestialObjects(Canvas canvas, Size size, double fovX, double fovY) {
    for (final obj in objects) {
      final pos = SkyCanvas._projectAzAltToScreen(
        azimuth: obj.azimuth,
        altitude: obj.altitude,
        heading: heading,
        pitch: pitch,
        screenSize: size,
        fovX: fovX,
        fovY: fovY,
      );

      if (pos == null) continue;

      final bool isSelected = selectedObject?.id == obj.id;

      if (isSelected) {
        // Selection highlight glow
        final selectPaint = Paint()
          ..color = Colors.amberAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;
        canvas.drawCircle(pos, 22.0, selectPaint);
      }

      // Render custom object visuals based on type & ID
      if (obj.id == 'sun') {
        _drawSun(canvas, pos);
      } else if (obj.id == 'moon') {
        _drawMoon(canvas, pos);
      } else if (obj.type == 'planet') {
        _drawPlanet(canvas, pos, obj);
      } else {
        _drawStarObject(canvas, pos, obj);
      }

      // Object Name Label
      final namePainter = TextPainter(
        text: TextSpan(
          text: obj.name,
          style: TextStyle(
            color: isSelected ? Colors.amberAccent : Colors.white.withValues(alpha: 0.9),
            fontSize: isSelected ? 13 : 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      namePainter.paint(canvas, Offset(pos.dx - namePainter.width / 2, pos.dy + 14));
    }
  }

  void _drawSun(Canvas canvas, Offset pos) {
    // Outer Corona Aura Glow
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD700).withValues(alpha: 0.8),
          const Color(0xFFFF4500).withValues(alpha: 0.4),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: pos, radius: 35.0));
    canvas.drawCircle(pos, 35.0, auraPaint);

    // Sun Body
    final sunPaint = Paint()..color = const Color(0xFFFFF099);
    canvas.drawCircle(pos, 14.0, sunPaint);
  }

  void _drawMoon(Canvas canvas, Offset pos) {
    // Moon Body Glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE6E6FA).withValues(alpha: 0.6),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: pos, radius: 22.0));
    canvas.drawCircle(pos, 22.0, glowPaint);

    // Moon Body
    final moonPaint = Paint()..color = const Color(0xFFE0E0E0);
    canvas.drawCircle(pos, 11.0, moonPaint);

    // Moon Shadow Crescent effect
    final shadowPaint = Paint()..color = const Color(0xFF04060F);
    canvas.drawCircle(Offset(pos.dx - 3.5, pos.dy), 9.0, shadowPaint);
  }

  void _drawPlanet(Canvas canvas, Offset pos, CelestialObject obj) {
    final Color planetColor = obj.color;

    // Saturn Ring rendering
    if (obj.id == 'saturn') {
      final ringPaint = Paint()
        ..color = const Color(0xFFE4D191).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      final Rect ringRect = Rect.fromCenter(center: pos, width: 26, height: 8);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(-0.3);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 26, height: 8), ringPaint);
      canvas.restore();
    }

    // Planet Outer Glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          planetColor.withValues(alpha: 0.6),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: pos, radius: 18.0));
    canvas.drawCircle(pos, 18.0, glowPaint);

    // Planet Body
    final bodyPaint = Paint()..color = planetColor;
    final double radius = (obj.magnitude < 0) ? 8.0 : 6.0;
    canvas.drawCircle(pos, radius, bodyPaint);
  }

  void _drawStarObject(Canvas canvas, Offset pos, CelestialObject obj) {
    final starPaint = Paint()..color = obj.color;
    final double radius = (4.0 - obj.magnitude * 0.3).clamp(2.0, 7.0);
    canvas.drawCircle(pos, radius, starPaint);
  }

  @override
  bool shouldRepaint(covariant SkyPainter oldDelegate) {
    return oldDelegate.heading != heading ||
        oldDelegate.pitch != pitch ||
        oldDelegate.objects != objects ||
        oldDelegate.selectedObject != selectedObject ||
        oldDelegate.showConstellations != showConstellations ||
        oldDelegate.showGrids != showGrids;
  }
}
