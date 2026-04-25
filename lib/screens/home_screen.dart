import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/common_widgets.dart';
import '../services/storage_service.dart';
import '../services/sensor_service.dart';
import '../services/weather_service.dart';
import '../services/ai_service.dart';
import 'dashboard_screen.dart';
import 'coach_screen.dart';
import 'workouts_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SPLASH / LOADING SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late AnimationController _particleCtrl;
  late AnimationController _textCtrl;
  late AnimationController _progressCtrl;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _progressValue;

  @override
  void initState() {
    super.initState();

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _particleCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));

    _logoScale = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut));
    _textOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));
    _textSlide = Tween(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic));
    _progressValue = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _progressCtrl, curve: Curves.easeInOut));

    _runAnimation();
  }

  Future<void> _runAnimation() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _textCtrl.forward();
    await _progressCtrl.forward();
    
    // Navigate to Home Shell after animation
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _particleCtrl.dispose();
    _textCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Stack(
        children: [
          // Animated background particles
          AnimatedBuilder(
            animation: _particleCtrl,
            builder: (_, __) => CustomPaint(
              painter: _ParticlePainter(_particleCtrl.value),
              size: MediaQuery.of(context).size,
            ),
          ),
          // Gradient overlay
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.9,
                colors: [
                  Color(0x336554C0),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                AnimatedBuilder(
                  animation: _logoCtrl,
                  builder: (_, __) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8A76D6), Color(0xFF6554C0)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6554C0).withValues(alpha: 0.6),
                              blurRadius: 40,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text('🏃', style: TextStyle(fontSize: 52)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // App name
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              const LinearGradient(
                                colors: [Color(0xFF8A76D6), Color(0xFFFF8E9E)],
                              ).createShader(b),
                          child: const Text(
                            'FITPRO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'GAMIFIED FITNESS TRACKER',
                          style: TextStyle(
                            color: Color(0xFF7B7BA8),
                            fontSize: 11,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                // Loading bar
                FadeTransition(
                  opacity: _textOpacity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 60),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _progressValue,
                          builder: (_, __) => Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: LinearProgressIndicator(
                                  value: _progressValue.value,
                                  minHeight: 4,
                                  backgroundColor: const Color(0xFF2D2D50),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          Color(0xFF8A76D6)),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _progressValue.value < 0.4
                                    ? 'Initializing sensors...'
                                    : _progressValue.value < 0.8
                                        ? 'Loading your data...'
                                        : 'Almost ready...',
                                style: const TextStyle(
                                  color: Color(0xFF7B7BA8),
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double t;
  final _rng = math.Random(42);

  _ParticlePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 28; i++) {
      final seedX = _rng.nextDouble();
      final seedY = _rng.nextDouble();
      final speed = 0.3 + _rng.nextDouble() * 0.7;
      final phase = _rng.nextDouble();
      final radius = 1.0 + _rng.nextDouble() * 2.5;

      final x = (seedX * size.width +
              math.sin((t + phase) * 2 * math.pi * speed) * 30) %
          size.width;
      final y = (seedY * size.height -
              t * speed * size.height * 0.4 +
              size.height) %
          size.height;

      paint.color = const Color(0xFF8A76D6)
          .withValues(alpha: 0.08 + _rng.nextDouble() * 0.12);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.t != t;
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME SCREEN — shell with nav bar + theme toggle
// ─────────────────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _bgCtrl;

  final _screens = const [
    DashboardScreen(),
    CoachScreen(),
    WorkoutsScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _requestPermissions();
      if (!mounted) return;

      final weather = context.read<WeatherService>();
      final ai = context.read<AiService>();
      final sensor = context.read<SensorService>();
      final storage = context.read<StorageService>();

      // Only fetch if not already loaded (Rate limiting)
      if (weather.weather == null) {
        await weather.fetchWeather();
      }

      // Auto-start tracking
      if (!sensor.isTracking) {
        sensor.startTracking();
      }

      // Quest generation - only if quest is empty for today
      if (weather.weather != null && ai.quest.isEmpty) {
        ai.generateDailyQuest(
          weatherCondition: weather.weather!.condition,
          tempC: weather.weather!.temp,
        );
      }

      // Level-up Listener
      int lastLevel = storage.level;
      storage.addListener(() {
        if (storage.level > lastLevel) {
          _showLevelUpDialog(storage.level);
          lastLevel = storage.level;
        }
      });
    });
  }

  void _showLevelUpDialog(int newLevel) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('✨ LEVEL UP! ✨', 
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
              Text('You reached Level $newLevel!', 
                style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        backgroundColor: const Color(0xFF8A76D6),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.location,
      Permission.locationWhenInUse,
      Permission.activityRecognition,
      Permission.sensors,
    ].request();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final theme = AppTheme(isDark: storage.isDarkMode);

    // Update system UI per theme
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          storage.isDarkMode ? Brightness.light : Brightness.dark,
    ));

    return Scaffold(
      backgroundColor: theme.bg,
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (_, child) => Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                -0.6 + _bgCtrl.value * 0.4,
                -0.8 + _bgCtrl.value * 0.3,
              ),
              radius: 1.5,
              colors: [
                theme.violet.withValues(alpha: storage.isDarkMode ? 0.18 : 0.10),
                theme.bg,
              ],
            ),
          ),
          child: child,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_currentIndex),
            child: _screens[_currentIndex],
          ),
        ),
      ),
      bottomNavigationBar: _buildNavBar(theme, storage),
    );
  }

  Widget _buildNavBar(AppTheme theme, StorageService storage) {
    const items = [
      (Icons.dashboard_rounded, Icons.dashboard_outlined, 'Home'),
      (Icons.psychology_rounded, Icons.psychology_outlined, 'Coach'),
      (Icons.fitness_center_rounded, Icons.fitness_center_outlined, 'Workout'),
      (Icons.bar_chart_rounded, Icons.bar_chart_outlined, 'History'),
      (Icons.person_rounded, Icons.person_outlined, 'Profile'),
    ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: theme.navBg,
        border: Border(top: BorderSide(color: theme.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: storage.isDarkMode ? 0.5 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == _currentIndex;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentIndex = i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (active)
                          ShaderMask(
                            shaderCallback: (b) =>
                                theme.gradient.createShader(b),
                            child: Icon(item.$1,
                                color: Colors.white, size: 24),
                          )
                        else
                          Icon(item.$2,
                              color: theme.textSecondary, size: 22),
                        const SizedBox(height: 3),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: TextStyle(
                            color: active
                                ? theme.violet
                                : theme.textSecondary,
                            fontSize: 10,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                          child: Text(item.$3),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
