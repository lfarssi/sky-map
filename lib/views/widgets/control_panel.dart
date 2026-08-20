import 'package:flutter/material.dart';
import '../../models/celestial_object.dart';

class ControlPanel extends StatelessWidget {
  final bool isCompassLocked;
  final bool showConstellations;
  final bool showGrids;
  final bool usePublicApi;
  final double heading;
  final double pitch;
  final List<CelestialObject> objects;
  final VoidCallback onToggleCompass;
  final VoidCallback onToggleConstellations;
  final VoidCallback onToggleGrids;
  final VoidCallback onToggleDataSource;
  final Function(CelestialObject) onSelectObject;
  final Function(double heading, double pitch) onSliderOrientationChange;

  const ControlPanel({
    super.key,
    required this.isCompassLocked,
    required this.showConstellations,
    required this.showGrids,
    required this.usePublicApi,
    required this.heading,
    required this.pitch,
    required this.objects,
    required this.onToggleCompass,
    required this.onToggleConstellations,
    required this.onToggleGrids,
    required this.onToggleDataSource,
    required this.onSelectObject,
    required this.onSliderOrientationChange,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Quick Action Action Floating Buttons
        Column(
          children: [
            // Search / Jump to Object Drawer Button
            _buildIconButton(
              icon: Icons.search,
              label: 'Search Objects',
              active: false,
              onPressed: () => _showSearchModal(context),
            ),
            const SizedBox(height: 8),

            // Toggle Compass Lock
            _buildIconButton(
              icon: isCompassLocked ? Icons.explore : Icons.open_with,
              label: isCompassLocked ? 'Sensors On' : 'Manual Pan',
              active: isCompassLocked,
              onPressed: onToggleCompass,
            ),
            const SizedBox(height: 8),

            // Toggle Constellations
            _buildIconButton(
              icon: Icons.auto_awesome,
              label: 'Constellations',
              active: showConstellations,
              onPressed: onToggleConstellations,
            ),
            const SizedBox(height: 8),

            // Toggle Grids
            _buildIconButton(
              icon: Icons.grid_4x4,
              label: 'Grid Lines',
              active: showGrids,
              onPressed: onToggleGrids,
            ),
            const SizedBox(height: 8),

            // Switch Data Source
            _buildIconButton(
              icon: Icons.cloud_sync,
              label: usePublicApi ? 'Public API' : 'JSON File',
              active: usePublicApi,
              onPressed: onToggleDataSource,
            ),
            const SizedBox(height: 8),

            // Desktop Simulation Controls Modal Button
            _buildIconButton(
              icon: Icons.tune,
              label: 'Tilt Controls',
              active: false,
              onPressed: () => _showSimulationDialog(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: active
            ? Colors.cyanAccent.withValues(alpha: 0.25)
            : const Color(0xFF0F1424).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? Colors.cyanAccent : Colors.white24,
        ),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8)],
      ),
      child: IconButton(
        tooltip: label,
        icon: Icon(
          icon,
          color: active ? Colors.cyanAccent : Colors.white70,
          size: 22,
        ),
        onPressed: onPressed,
      ),
    );
  }

  void _showSearchModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F1424),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Celestial Object',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: objects.length,
                  itemBuilder: (context, index) {
                    final obj = objects[index];
                    return ListTile(
                      leading: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: obj.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(
                        obj.name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        'Type: ${obj.type} | Az: ${obj.azimuth.toStringAsFixed(1)}° Alt: ${obj.altitude.toStringAsFixed(1)}°',
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                      trailing: Text(
                        obj.altitude > -5 ? 'Visible' : 'Below Horizon',
                        style: TextStyle(
                          color: obj.altitude > -5 ? Colors.greenAccent : Colors.redAccent,
                          fontSize: 11,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        onSelectObject(obj);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSimulationDialog(BuildContext context) {
    double currentHeading = heading;
    double currentPitch = pitch;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF0F1424),
              title: const Text(
                'Move Viewport / Orientation',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Heading (Azimuth): ${currentHeading.toStringAsFixed(0)}°',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Slider(
                    value: currentHeading,
                    min: 0,
                    max: 360,
                    activeColor: Colors.cyanAccent,
                    onChanged: (val) {
                      setState(() => currentHeading = val);
                      onSliderOrientationChange(currentHeading, currentPitch);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pitch (Elevation Tilt): ${currentPitch.toStringAsFixed(0)}°',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Slider(
                    value: currentPitch,
                    min: -90,
                    max: 90,
                    activeColor: Colors.amberAccent,
                    onChanged: (val) {
                      setState(() => currentPitch = val);
                      onSliderOrientationChange(currentHeading, currentPitch);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close', style: TextStyle(color: Colors.cyanAccent)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
