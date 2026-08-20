import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/sky_map_bloc.dart';
import '../bloc/sky_map_event.dart';
import '../bloc/sky_map_state.dart';
import 'widgets/control_panel.dart';
import 'widgets/object_detail_sheet.dart';
import 'widgets/sensor_stats_bar.dart';
import 'widgets/sky_canvas.dart';

class SkyMapScreen extends StatelessWidget {
  const SkyMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<SkyMapBloc, SkyMapState>(
        builder: (context, state) {
          if (state is SkyMapLoading || state is SkyMapInitial) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.cyanAccent),
                  SizedBox(height: 16),
                  Text(
                    'Initializing Sky Map & Sensors...',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            );
          }

          if (state is SkyMapError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyanAccent,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        context.read<SkyMapBloc>().add(const InitializeSkyMapEvent());
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is SkyMapLoaded) {
            return Stack(
              children: [
                // 1. Black Celestial Canvas Layer
                SkyCanvas(
                  objects: state.objects,
                  constellations: state.constellations,
                  selectedObject: state.selectedObject,
                  heading: state.heading,
                  pitch: state.pitch,
                  showConstellations: state.showConstellations,
                  showGrids: state.showGrids,
                  onObjectSelected: (obj) {
                    context.read<SkyMapBloc>().add(SelectCelestialObjectEvent(obj));
                  },
                  onPanUpdate: (deltaHeading, deltaPitch) {
                    context.read<SkyMapBloc>().add(
                          PanSkyMapEvent(
                            deltaHeading: deltaHeading,
                            deltaPitch: deltaPitch,
                          ),
                        );
                  },
                ),

                // 2. Top Sensor & Orientation Stats Bar (>10 Hz monitor)
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: SensorStatsBar(
                        heading: state.heading,
                        pitch: state.pitch,
                        latitude: state.latitude,
                        longitude: state.longitude,
                        refreshRateHz: state.refreshRateHz,
                        dataSource: state.dataSource,
                        isCompassLocked: state.isCompassLocked,
                      ),
                    ),
                  ),
                ),

                // 3. Right Floating Action Control Panel
                SafeArea(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 14.0),
                      child: ControlPanel(
                        isCompassLocked: state.isCompassLocked,
                        showConstellations: state.showConstellations,
                        showGrids: state.showGrids,
                        usePublicApi: state.usePublicApi,
                        heading: state.heading,
                        pitch: state.pitch,
                        objects: state.objects,
                        onToggleCompass: () {
                          context.read<SkyMapBloc>().add(const ToggleCompassLockEvent());
                        },
                        onToggleConstellations: () {
                          context
                              .read<SkyMapBloc>()
                              .add(const ToggleConstellationsEvent());
                        },
                        onToggleGrids: () {
                          context.read<SkyMapBloc>().add(const ToggleGridsEvent());
                        },
                        onToggleDataSource: () {
                          context.read<SkyMapBloc>().add(const ToggleDataSourceEvent());
                        },
                        onSelectObject: (obj) {
                          context.read<SkyMapBloc>().add(SelectCelestialObjectEvent(obj));
                        },
                        onSliderOrientationChange: (heading, pitch) {
                          context.read<SkyMapBloc>().add(
                                PanSkyMapEvent(
                                  deltaHeading: state.heading - heading,
                                  deltaPitch: pitch - state.pitch,
                                ),
                              );
                        },
                      ),
                    ),
                  ),
                ),

                // 4. Bottom Sheet Object Detail View (when an object is tapped)
                if (state.selectedObject != null)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ObjectDetailSheet(
                      object: state.selectedObject!,
                      onClose: () {
                        context
                            .read<SkyMapBloc>()
                            .add(const SelectCelestialObjectEvent(null));
                      },
                    ),
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
