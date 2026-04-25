import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/common_widgets.dart';
import '../services/storage_service.dart';
import '../services/sensor_service.dart';
import '../services/ai_service.dart';

class CoachScreen extends StatelessWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final sensor = context.watch<SensorService>();
    final ai = context.watch<AiService>();
    final theme = AppTheme(isDark: storage.isDarkMode);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          FadeSlideIn(
            child: _buildScreenHeader(theme),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: _buildInsightCard(sensor, ai, theme),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _buildProgressSummary(sensor, theme),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: _buildTipCards(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenHeader(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => theme.gradient.createShader(b),
              child: const Icon(Icons.psychology_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 10),
            Text(
              'AI Coach',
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
          'Personalized advice powered by Gemini AI',
          style: TextStyle(color: theme.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildInsightCard(SensorService sensor, AiService ai, AppTheme theme) {
    return GlassCard(
      theme: theme,
      borderColor: theme.violet.withValues(alpha: storageAlpha(theme, 0.4)),
      gradientColors: [
        theme.violet.withValues(alpha: storageAlpha(theme, 0.1)),
        theme.card,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '🤖  Coach Insight',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Builder(builder: (ctx) {
                return GestureDetector(
                  onTap: () => ai.generateCoachAdvice(
                    steps: sensor.steps,
                    stepGoal: sensor.stepGoal,
                    calories: sensor.calories,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: theme.gradient,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Text(
                      'Refresh',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 16),
          if (ai.isLoadingAdvice)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  color: theme.violet,
                  strokeWidth: 2.5,
                ),
              ),
            )
          else if (ai.coachAdvice.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ai.coachAdvice,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 14,
                    height: 1.7,
                  ),
                ),
                if (ai.lastError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'COACH ERROR: ${ai.lastError}',
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 10,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ],
            )
          else
            Column(
              children: [
                Text(
                  'Tap Refresh to get personalized coaching based on your current stats.',
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                GradientButton(
                  label: 'Get My Insight',
                  icon: Icons.auto_awesome_rounded,
                  gradient: theme.gradient,
                  onPressed: () => ai.generateCoachAdvice(
                    steps: sensor.steps,
                    stepGoal: sensor.stepGoal,
                    calories: sensor.calories,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProgressSummary(SensorService sensor, AppTheme theme) {
    final pct = (sensor.progress * 100).clamp(0, 100).toStringAsFixed(0);
    return GlassCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TODAY\'S PROGRESS',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          _statRow(Icons.directions_walk_rounded, 'Steps',
              '${sensor.steps} / ${sensor.stepGoal}', theme.violet, theme),
          const SizedBox(height: 12),
          _statRow(Icons.local_fire_department_rounded, 'Calories',
              '${sensor.calories.toStringAsFixed(0)} kcal', theme.pink, theme),
          const SizedBox(height: 12),
          _statRow(Icons.route_rounded, 'Distance',
              '${sensor.distanceKm.toStringAsFixed(2)} km', theme.cyan, theme),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: LinearProgressIndicator(
              value: sensor.progress,
              minHeight: 8,
              backgroundColor: theme.border,
              valueColor: AlwaysStoppedAnimation<Color>(theme.violet),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$pct% of daily goal completed',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String value, Color color, AppTheme theme) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Text(label,
            style: TextStyle(color: theme.textSecondary, fontSize: 13)),
        const Spacer(),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildTipCards(AppTheme theme) {
    final tips = [
      (
        '💧',
        'Hydration',
        'Drink at least 8 glasses of water daily. Staying hydrated boosts performance and recovery.'
      ),
      (
        '😴',
        'Recovery',
        'Quality sleep (7-9 hrs) is when your muscles repair. Prioritize rest as much as training.'
      ),
      (
        '🥗',
        'Nutrition',
        'Fuel your workouts with whole foods. Protein after exercise accelerates muscle repair.'
      ),
      (
        '🧘',
        'Mindfulness',
        'Stress raises cortisol, hindering fat loss. 5 minutes of daily breathing makes a difference.'
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FITNESS TIPS',
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...tips.map((tip) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                theme: theme,
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.$1, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.$2,
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip.$3,
                            style: TextStyle(
                              color: theme.textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  double storageAlpha(AppTheme theme, double lightAlpha) {
    return theme.isDark ? (lightAlpha * 1.5).clamp(0.0, 1.0) : lightAlpha;
  }
}
