import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/sensor_service.dart';
import 'services/weather_service.dart';
import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final storage = StorageService();
  await storage.init();
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: storage),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => SensorService(storage)),
        ChangeNotifierProvider(create: (_) => WeatherService()),
        ChangeNotifierProvider(create: (_) => AiService()),
      ],
      child: const FitProApp(),
    ),
  );
}

class FitProApp extends StatefulWidget {
  const FitProApp({super.key});

  @override
  State<FitProApp> createState() => _FitProAppState();
}

class _FitProAppState extends State<FitProApp> {
  bool _initialSyncDone = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final storage = context.watch<StorageService>();

    // Initial Sync Pull for persistent sessions
    if (auth.isInitialized && auth.currentUser != null && !_initialSyncDone) {
      _initialSyncDone = true;
      Future.microtask(() async {
        final cloudData = await auth.getUserData();
        if (cloudData != null) {
          storage.syncLocalFromCloud(cloudData);
        }
      });
    }

    // Listen for storage changes and sync to MongoDB if logged in
    if (auth.currentUser != null && storage.initialized) {
      auth.syncUserData({
        'xp': storage.totalXp,
        'level': storage.level,
        'step_goal': storage.stepGoal,
        'workout_history': storage.workoutHistory,
      });
    }

    if (!auth.isInitialized) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFF0F0F1A),
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFF8A76D6)),
          ),
        ),
      );
    }
    
    return MaterialApp(
      key: ValueKey(auth.currentUser),
      title: 'FitPro',
      debugShowCheckedModeBanner: false,
      home: auth.currentUser == null ? const AuthScreen() : const SplashScreen(),
    );
  }
}
