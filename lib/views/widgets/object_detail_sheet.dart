import 'package:flutter/material.dart';
import '../../models/celestial_object.dart';

class ObjectDetailSheet extends StatelessWidget {
  final CelestialObject object;
  final VoidCallback onClose;

  const ObjectDetailSheet({
    super.key,
    required this.object,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final bool isVisible = object.altitude > -5.0;

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1424).withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: object.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: object.color.withValues(alpha: 0.6),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  object.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getTypeColor(object.type).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getTypeColor(object.type)),
                ),
                child: Text(
                  object.type.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    color: _getTypeColor(object.type),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: onClose,
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),

          // Core Physical Metrics Grid
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                icon: Icons.scale,
                label: 'Mass',
                value: object.mass,
                color: Colors.amberAccent,
              ),
              _buildMetricCard(
                icon: Icons.straighten,
                label: 'Distance',
                value: object.distance,
                color: Colors.lightBlueAccent,
              ),
              _buildMetricCard(
                icon: Icons.radar,
                label: 'Position (Az/Alt)',
                value: '${object.azimuth.toStringAsFixed(1)}° / ${object.altitude.toStringAsFixed(1)}°',
                color: Colors.greenAccent,
              ),
              _buildMetricCard(
                icon: Icons.brightness_6,
                label: 'Magnitude',
                value: object.magnitude.toStringAsFixed(2),
                color: Colors.purpleAccent,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Visibility Indicator
          Row(
            children: [
              Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: isVisible ? Colors.greenAccent : Colors.redAccent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isVisible ? 'Currently Visible Above Horizon' : 'Below Horizon (Not Visible)',
                style: TextStyle(
                  color: isVisible ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Short Description
          Text(
            object.description,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),

          // Facts List
          if (object.facts.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Key Astronomical Facts:',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            ...object.facts.map(
              (fact) => Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: Colors.amberAccent)),
                    Expanded(
                      child: Text(
                        fact,
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'star':
        return Colors.amberAccent;
      case 'planet':
        return Colors.cyanAccent;
      case 'satellite':
        return Colors.lightGreenAccent;
      case 'dwarf_planet':
        return Colors.orangeAccent;
      default:
        return Colors.blueAccent;
    }
  }
}
