import 'package:flutter/material.dart';
import 'package:onlysands_mobile/providers/mpu_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';
import 'screens/connect_screen.dart';
import 'screens/run_live_screen.dart';
import 'screens/run_results_screen.dart';
import 'providers/app_provider.dart';
import 'providers/run_provider.dart';
import 'screens/home_screen.dart';

import 'services/language_service.dart';
import 'screens/documentation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final appProvider = AppProvider();

  runApp(
    MultiProvider(
      providers: [
        // 👉 AppProvider (already present)
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),

        // 👉 RunProvider (already present)
        ChangeNotifierProvider<RunProvider>(
          create: (_) => RunProvider(),
        ),

        // ⭐ NEW — MPU Provider real-time listener ⭐
        ChangeNotifierProvider<MpuProvider>(
          create: (_) => MpuProvider()..startMonitoring(),
        ),

        // Language Service
        ChangeNotifierProvider(create: (_) => LanguageService()),
      ],
      child: AppInitializer(appProvider: appProvider),
    ),
  );
}

// ... AppInitializer code ...

class OnlySandsApp extends StatelessWidget {
  const OnlySandsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OnlySands Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.interTextTheme(),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
      routes: {
        '/home': (_) => const HomeScreen(),
        '/connect': (_) => const ConnectScreen(),
        '/run_live': (_) => const RunLiveScreen(),
        '/run_results': (_) => const RunResultsScreen(),
        '/documentation': (_) => const DocumentationScreen(),
      },
    );
  }
}

class AppInitializer extends StatefulWidget {
  final AppProvider appProvider;
  const AppInitializer({required this.appProvider, super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = widget.appProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: SplashScreen(autoNavigate: false),
          );
        }

        return const OnlySandsApp();
      },
    );
  }
}
