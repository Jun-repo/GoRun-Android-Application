// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:go_run/services/notification_service.dart';
import 'package:go_run/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initAppDefaults();

  // Force portrait mode
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set fullscreen mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Initialize timezone
  tz.initializeTimeZones();
  // Initialize Notification Service
  await NotificationService().init();
  // Android settings
  const AndroidInitializationSettings androidInitSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  // iOS settings
  const DarwinInitializationSettings iosInitSettings =
      DarwinInitializationSettings();

  // Combine settings
  const InitializationSettings initSettings = InitializationSettings(
    android: androidInitSettings,
    iOS: iosInitSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  runApp(const GoRunApp());
}

Future<void> initAppDefaults() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(
    'voiceBroadcast',
    prefs.getBool('voiceBroadcast') ?? true,
  );
  await prefs.setBool(
    'vibrationAlert',
    prefs.getBool('vibrationAlert') ?? true,
  );
}

class GoRunApp extends StatelessWidget {
  const GoRunApp({super.key});

  // Helper method to set system UI overlay style
  static void setSystemUIOverlayStyle(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
        systemStatusBarContrastEnforced: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        // Your light theme settings
      ),
      darkTheme: ThemeData.dark().copyWith(
        // Your dark theme settings
      ),
      themeMode: ThemeMode.system,
      home: Builder(
        builder: (context) {
          // Set initial system UI style
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setSystemUIOverlayStyle(context);
          });

          return ThemeAwareSystemUI(
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                systemNavigationBarColor: Colors.transparent,
                statusBarColor: Colors.transparent,
              ),
              child: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}

class ThemeAwareSystemUI extends StatelessWidget {
  final Widget child;

  const ThemeAwareSystemUI({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    // Set system UI overlay style whenever theme changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      GoRunApp.setSystemUIOverlayStyle(context);
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}
