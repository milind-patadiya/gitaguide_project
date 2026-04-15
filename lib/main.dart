import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'language_provider.dart';

/// ===============================
/// MAIN ENTRY POINT
/// ===============================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// 🔥 Disable Google Fonts runtime fetching (prevents black screen in release APK)
  GoogleFonts.config.allowRuntimeFetching = false;

  /// 🔥 Load ENV safely (Prevents crash in Release APK)
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("ENV not loaded: $e");
  }

  /// 🔥 Initialize Firebase safely
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase Init Error: $e");
  }

  /// 🔥 Global Error Protection (Stops White/Black Screen)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint(details.exceptionAsString());
  };

  runApp(const GitaGuideApp());
}

/// ===============================
/// ROOT APP
/// ===============================
class GitaGuideApp extends StatelessWidget {
  const GitaGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: const MyApp(),
    );
  }
}

/// ===============================
/// MAIN MATERIAL APP
/// ===============================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<LanguageProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GitaGuide',

      themeMode: settings.themeMode,

      /// LIGHT THEME
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.light,
        ),
        textTheme:
        _buildTextTheme(settings.fontSizeMultiplier, Brightness.light),
      ),

      /// DARK THEME
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
        ),
        textTheme:
        _buildTextTheme(settings.fontSizeMultiplier, Brightness.dark),
      ),

      /// FIRST SCREEN
      home: const SplashScreen(),
    );
  }

  /// ===============================
  /// TEXT SCALE SYSTEM
  /// ===============================
  TextTheme _buildTextTheme(double multiplier, Brightness brightness) {
    final base = brightness == Brightness.light
        ? Typography.material2021().black
        : Typography.material2021().white;

    TextStyle? scale(TextStyle? style) {
      if (style == null || style.fontSize == null) return style;
      return style.copyWith(fontSize: style.fontSize! * multiplier);
    }

    return base.copyWith(
      displayLarge: scale(base.displayLarge),
      displayMedium: scale(base.displayMedium),
      displaySmall: scale(base.displaySmall),
      headlineLarge: scale(base.headlineLarge),
      headlineMedium: scale(base.headlineMedium),
      headlineSmall: scale(base.headlineSmall),
      titleLarge: scale(base.titleLarge),
      titleMedium: scale(base.titleMedium),
      titleSmall: scale(base.titleSmall),
      bodyLarge: scale(base.bodyLarge),
      bodyMedium: scale(base.bodyMedium),
      bodySmall: scale(base.bodySmall),
      labelLarge: scale(base.labelLarge),
      labelMedium: scale(base.labelMedium),
      labelSmall: scale(base.labelSmall),
    );
  }
}