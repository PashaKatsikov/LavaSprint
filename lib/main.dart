import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/loading_screen.dart';

/// Lets any screen (e.g. the home screen) know when it has become visible
/// again after a pushed route (like the game screen) was popped, so it can
/// refresh data such as persisted score/streak.
final RouteObserver<PageRoute<void>> routeObserver = RouteObserver<PageRoute<void>>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const LavaSprintApp());
}

class LavaSprintApp extends StatelessWidget {
  const LavaSprintApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.baloo2TextTheme(Theme.of(context).textTheme);
    return MaterialApp(
      title: 'Lava Sprint',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF160A07),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF7A29),
          brightness: Brightness.dark,
        ),
        textTheme: baseTextTheme,
      ),
      home: const LoadingScreen(),
    );
  }
}
