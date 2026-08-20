import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bloc/sky_map_bloc.dart';
import 'bloc/sky_map_event.dart';
import 'repositories/celestial_repository.dart';
import 'repositories/sensor_repository.dart';
import 'views/sky_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SkyMapApp());
}

class SkyMapApp extends StatelessWidget {
  const SkyMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    final celestialRepository = CelestialRepository();
    final sensorRepository = SensorRepository();

    return RepositoryProvider.value(
      value: celestialRepository,
      child: BlocProvider(
        create: (context) => SkyMapBloc(
          celestialRepository: celestialRepository,
          sensorRepository: sensorRepository,
        )..add(const InitializeSkyMapEvent()),
        child: MaterialApp(
          title: 'Sky Map - Celestial Observer',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: Colors.black,
            primaryColor: Colors.cyanAccent,
            colorScheme: const ColorScheme.dark(
              primary: Colors.cyanAccent,
              secondary: Colors.amberAccent,
              surface: Color(0xFF0F1424),
            ),
            textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
          ),
          home: const SkyMapScreen(),
        ),
      ),
    );
  }
}
