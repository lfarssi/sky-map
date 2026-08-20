import 'package:flutter/material.dart';

class SensorStatsBar extends StatelessWidget {
  final double heading;
  final double pitch;
  final double latitude;
  final double longitude;
  final double refreshRateHz;
  final String dataSource;
  final bool isCompassLocked;

  const SensorStatsBar({
    super.key,
    required this.heading,
    required this.pitch,
    required this.latitude,
    required this.longitude,
    required this.refreshRateHz,
    required this.dataSource,
    required this.isCompassLocked,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHzValid = refreshRateHz >= 10.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF080D1A).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Refresh Rate Badge (>10 Hz verification)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isHzValid
                  ? Colors.greenAccent.withValues(alpha: 0.2)
                  : Colors.amberAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isHzValid ? Colors.greenAccent : Colors.amberAccent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.speed,
                  size: 14,
                  color: isHzValid ? Colors.greenAccent : Colors.amberAccent,
                ),
                const SizedBox(width: 4),
                Text(
                  '${refreshRateHz.toStringAsFixed(1)} Hz',
                  style: TextStyle(
                    color: isHzValid ? Colors.greenAccent : Colors.amberAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Orientation Stats
          Row(
            children: [
              const Icon(Icons.explore, size: 14, color: Colors.cyanAccent),
              const SizedBox(width: 4),
              Text(
                '${heading.toStringAsFixed(0)}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.height, size: 14, color: Colors.cyanAccent),
              const SizedBox(width: 4),
              Text(
                '${pitch.toStringAsFixed(0)}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // GPS Location
          Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: Colors.redAccent),
              const SizedBox(width: 4),
              Text(
                '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Data Source Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              dataSource.contains('API') ? 'API Source' : 'File Source',
              style: const TextStyle(
                color: Colors.lightBlueAccent,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
