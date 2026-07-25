import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  // Ensure Flutter engine is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Shared Preferences storage service
  final storage = StorageService();
  await storage.init();

  runApp(const ReporteExpressApp());
}

class ReporteExpressApp extends StatefulWidget {
  const ReporteExpressApp({Key? key}) : super(key: key);

  static void setThemeMode(BuildContext context, ThemeMode mode) {
    context.findAncestorStateOfType<_ReporteExpressAppState>()?.setThemeMode(mode);
  }

  @override
  State<ReporteExpressApp> createState() => _ReporteExpressAppState();
}

class _ReporteExpressAppState extends State<ReporteExpressApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  void _loadTheme() {
    final storage = StorageService();
    final savedMode = storage.getThemeMode(); // 0: system, 1: light, 2: dark
    setState(() {
      _themeMode = _getThemeModeFromInt(savedMode);
    });
  }

  void setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
    final storage = StorageService();
    storage.setThemeMode(_getIntFromThemeMode(mode));
  }

  ThemeMode _getThemeModeFromInt(int mode) {
    switch (mode) {
      case 0: return ThemeMode.system;
      case 1: return ThemeMode.light;
      case 2: return ThemeMode.dark;
      default: return ThemeMode.light;
    }
  }

  int _getIntFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system: return 0;
      case ThemeMode.light: return 1;
      case ThemeMode.dark: return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reporte Express',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      
      // Light theme configuration
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFFF7043),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFFF7043),
          secondary: Color(0xFF00E676),
          background: Color(0xFFF5F5F5),
          surface: Colors.white,
          error: Colors.redAccent,
        ),
        
        fontFamily: 'Roboto',
        
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: Colors.black87),
          bodyMedium: TextStyle(color: Colors.black54),
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: const TextStyle(color: Colors.black54),
          hintStyle: TextStyle(color: Colors.black.withOpacity(0.3)),
          filled: true,
          fillColor: Colors.black.withOpacity(0.02),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withOpacity(0.04)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFFF7043)),
          ),
        ),
        
        useMaterial3: true,
      ),
      
      // Premium industrial dark theme configuration
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFFF7043), // Neon Orange
        scaffoldBackgroundColor: const Color(0xFF0F1015), // Deep dark gray/black
        
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF7043),
          secondary: Color(0xFF00E676), // Success Green
          background: Color(0xFF0F1015),
          surface: Color(0xFF181922),
          error: Colors.redAccent,
        ),
        
        // Font families and configurations
        fontFamily: 'Roboto', // Default standard font, clean and readable
        
        // Custom text theme styling
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
        
        // Custom input decoration theme for modern glassmorphism inputs
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: const TextStyle(color: Colors.white60),
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          filled: true,
          fillColor: Colors.white.withOpacity(0.02),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.04)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFFF7043)),
          ),
        ),
        
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
