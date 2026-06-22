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

class ReporteExpressApp extends StatelessWidget {
  const ReporteExpressApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reporte Express',
      debugShowCheckedModeBanner: false,
      
      // Premium industrial dark theme configuration
      theme: ThemeData(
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
