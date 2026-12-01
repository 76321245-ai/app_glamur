import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/auth_screens.dart';
import 'widgets/comunes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  final s = AppState();
  await s.iniciar();
  runApp(ChangeNotifierProvider.value(value: s, child: const GlamApp()));
}

class GlamApp extends StatelessWidget {
  const GlamApp({super.key});

  @override
  Widget build(BuildContext context) {
    final oscuro = context.watch<AppState>().modoOscuro;

    return MaterialApp(
      title: 'GlamAura',
      debugShowCheckedModeBanner: false,
      themeMode: oscuro ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: C.rosa,
          primary: C.rosa,
          surface: C.fondo1,
        ),
        textTheme: GoogleFonts.poppinsTextTheme().apply(
          bodyColor: C.negro,
          displayColor: C.negro,
        ),
        scaffoldBackgroundColor: C.fondo1,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: C.rosa,
          brightness: Brightness.dark,
          primary: C.rosaClaro,
          surface: const Color(0xFF1F0E18),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).apply(
          bodyColor: const Color(0xFFFFF0F6),
          displayColor: const Color(0xFFFFF0F6),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A0D14),
      ),
      home: const SplashScreen(),
    );
  }
}
