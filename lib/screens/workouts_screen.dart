import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/common_widgets.dart';
import '../services/storage_service.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final theme = AppTheme(isDark: storage.isDarkMode);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          FadeSlideIn(child: _buildHeader(theme)),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: _buildQuickStart(context, theme),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _buildWorkoutGrid(context, theme, storage),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => theme.gradient.createShader(b),
              child: const Icon(Icons.fitness_center_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 10),
            Text(
              'Workouts',
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Choose your training for today',
          style: TextStyle(color: theme.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildQuickStart(BuildContext context, AppTheme theme) {
    return GlassCard(
      theme: theme,
      borderColor: theme.violet.withValues(alpha: storageAlpha(theme, 0.4)),
      gradientColors: [
        theme.violet.withValues(alpha: storageAlpha(theme, 0.12)),
        theme.card,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '⚡  QUICK START',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _quickBtn(context, '🔥', 'HIIT', theme.pink, theme),
              const SizedBox(width: 10),
              _quickBtn(context, '🏃', 'Run', theme.cyan, theme),
              const SizedBox(width: 10),
              _quickBtn(context, '🧘', 'Yoga', theme.green, theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickBtn(
      BuildContext context, String emoji, String label, Color color, AppTheme theme) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _showWorkoutSnack(context, label, theme, context.read<StorageService>()),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: storageAlpha(theme, 0.1)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: storageAlpha(theme, 0.3))),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWorkoutSnack(BuildContext context, String name, AppTheme theme, StorageService storage) {
    // Record it to history
    storage.addWorkoutToHistory({
      'name': name,
      'date': DateTime.now().toIso8601String(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Completed $name workout! 💪 (+25 XP)', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: theme.violet,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildWorkoutGrid(BuildContext context, AppTheme theme, StorageService storage) {
    final workouts = [
      _WorkoutData('Full Body HIIT', '30 min', '340 kcal', '🔥',
          'High Intensity', theme.pink),
      _WorkoutData('Morning Run', '45 min', '420 kcal', '🏃',
          'Cardio', theme.cyan),
      _WorkoutData('Power Yoga', '60 min', '200 kcal', '🧘',
          'Flexibility', theme.green),
      _WorkoutData('Strength Training', '50 min', '380 kcal', '💪',
          'Muscle Build', theme.amber),
      _WorkoutData('Core Crusher', '25 min', '220 kcal', '⚡',
          'Core', theme.violet),
      _WorkoutData('Cycling', '40 min', '360 kcal', '🚴',
          'Cardio', theme.pink),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ALL WORKOUTS',
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...workouts.map((w) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => _showWorkoutSnack(context, w.name, theme, storage),
                child: GlassCard(
                  theme: theme,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: w.color.withValues(alpha: storageAlpha(theme, 0.12)),
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: w.color.withValues(alpha: storageAlpha(theme, 0.3))),
                        ),
                        child: Center(
                          child: Text(w.emoji,
                              style: const TextStyle(fontSize: 24)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.name,
                              style: TextStyle(
                                color: theme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _chip(w.category, w.color, theme),
                                const SizedBox(width: 6),
                                _chip(w.duration,
                                    theme.textSecondary, theme),
                                const SizedBox(width: 6),
                                _chip(w.calories, theme.pink, theme),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.play_circle_fill_rounded,
                          color: w.color, size: 32),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _chip(String label, Color color, AppTheme theme) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: storageAlpha(theme, 0.1)),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  double storageAlpha(AppTheme theme, double lightAlpha) {
    return theme.isDark ? (lightAlpha * 1.5).clamp(0.0, 1.0) : lightAlpha;
  }
}

class _WorkoutData {
  final String name;
  final String duration;
  final String calories;
  final String emoji;
  final String category;
  final Color color;
  const _WorkoutData(this.name, this.duration, this.calories, this.emoji,
      this.category, this.color);
}
