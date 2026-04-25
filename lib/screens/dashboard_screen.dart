import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/common_widgets.dart';
import '../services/storage_service.dart';
import '../services/sensor_service.dart';
import '../services/weather_service.dart';
import '../services/ai_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final sensor = context.watch<SensorService>();
    final weather = context.watch<WeatherService>();
    final ai = context.watch<AiService>();
    final theme = AppTheme(isDark: storage.isDarkMode);
    
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await weather.fetchWeather(forceRefresh: true);
          if (weather.weather != null) {
            await ai.generateDailyQuest(
              weatherCondition: weather.weather!.condition,
              tempC: weather.weather!.temp,
              forceRefresh: true,
            );
          }
        },
        color: theme.violet,
        backgroundColor: theme.surface,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
          // ── Header ──────────────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 0),
            child: _buildHeader(greeting, storage, weather, theme),
          ),
          const SizedBox(height: 20),

          // ── Progress Ring ────────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: _buildProgressSection(sensor, theme),
          ),
          const SizedBox(height: 20),

          // ── Stat Cards ───────────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _buildStatCards(sensor, theme),
          ),
          const SizedBox(height: 20),

          // ── System Quest Box ────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: _buildQuestBox(ai, weather, storage, theme),
          ),
          const SizedBox(height: 20),

          // ── Tracking Controls ────────────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 400),
            child: _buildTrackingControls(sensor, theme),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
    );
  }

  Widget _buildHeader(
      String greeting, StorageService storage, WeatherService weather, AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting,',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 14,
                ),
              ),
              Text(
                storage.playerName,
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        // Theme toggle
        ThemeToggleButton(
          isDark: storage.isDarkMode,
          onToggle: storage.toggleTheme,
        ),
        const SizedBox(width: 12),
        // Weather Chip
        if (weather.weather != null)
          GlassCard(
            theme: theme,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            borderRadius: 50,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(weather.weather!.emoji,
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${weather.weather!.temp.toStringAsFixed(0)}°C',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      weather.weather!.cityName,
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          GlassCard(
            theme: theme,
            padding: const EdgeInsets.all(10),
            borderRadius: 50,
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                color: theme.violet,
                strokeWidth: 2,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProgressSection(SensorService sensor, AppTheme theme) {
    return GlassCard(
      theme: theme,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      gradientColors: [
        theme.violet.withValues(alpha: storageAlpha(theme, 0.08)),
        theme.card,
      ],
      borderColor: theme.violet.withValues(alpha: storageAlpha(theme, 0.3)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DAILY STEPS',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sensor.isTracking
                      ? theme.green.withValues(alpha: storageAlpha(theme, 0.15))
                      : theme.border,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  children: [
                    PulseDot(
                      color: sensor.isTracking ? theme.green : theme.textSecondary,
                      size: 6,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      sensor.isTracking ? 'LIVE' : 'PAUSED',
                      style: TextStyle(
                        color: sensor.isTracking
                            ? theme.green
                            : theme.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ProgressRing(
            theme: theme,
            progress: sensor.progress,
            size: 200,
            strokeWidth: 14,
            centerLabel: sensor.steps.toString(),
            subLabel: 'of ${sensor.stepGoal} steps',
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.flag_rounded, color: theme.violet, size: 14),
              const SizedBox(width: 4),
              Text(
                '${(sensor.progress * 100).toStringAsFixed(0)}% of daily goal',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards(SensorService sensor, AppTheme theme) {
    final mins = sensor.activeDuration.inMinutes;
    final secs = sensor.activeDuration.inSeconds % 60;
    return Row(
      children: [
        Expanded(
          child: StatCard(
            theme: theme,
            icon: Icons.local_fire_department_rounded,
            label: 'CALORIES',
            value: sensor.calories.toStringAsFixed(0),
            unit: 'kcal',
            color: theme.pink,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            theme: theme,
            icon: Icons.timer_rounded,
            label: 'ACTIVE TIME',
            value: '${mins}m ${secs}s',
            unit: 'duration',
            color: theme.cyan,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            theme: theme,
            icon: Icons.speed_rounded,
            label: 'SPEED',
            value: sensor.speedKmh.toStringAsFixed(1),
            unit: 'km/h',
            color: theme.amber,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestBox(AiService ai, WeatherService weather, StorageService storage, AppTheme theme) {
    return GlassCard(
      theme: theme,
      borderColor: theme.border,
      gradientColors: [
        theme.violet.withValues(alpha: storageAlpha(theme, 0.05)),
        theme.card,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: theme.gradient,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Text(
                  '⚔  SYSTEM',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Daily Quest',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              if (weather.weather != null && !ai.isLoadingQuest)
                GestureDetector(
                  onTap: () => ai.generateDailyQuest(
                    weatherCondition: weather.weather!.condition,
                    tempC: weather.weather!.temp,
                    forceRefresh: true,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: theme.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.refresh_rounded,
                        color: theme.textSecondary, size: 16),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (ai.isLoadingQuest)
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: theme.violet,
                      strokeWidth: 2.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'System generating quest...',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            )
          else if (ai.quest.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.isDark 
                    ? Colors.black.withValues(alpha: storageAlpha(theme, 0.4))
                    : theme.violet.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.violet.withValues(alpha: theme.isDark ? storageAlpha(theme, 0.3) : 0.5),
                  width: theme.isDark ? 1 : 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: theme.violet, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'WARNING: FAILURE IS NOT AN OPTION',
                        style: TextStyle(
                          color: theme.violet,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ai.quest,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: theme.isDark ? theme.violet : const Color(0xFF4A3B8C),
                      fontSize: 13,
                      height: 1.5,
                      fontWeight: theme.isDark ? FontWeight.normal : FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (ai.lastError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'SYSTEM ERROR: ${ai.lastError}',
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 9,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (ai.isQuestCompleted)
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: theme.green, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'QUEST COMPLETED',
                          style: TextStyle(
                            color: theme.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    )
                  else
                    GradientButton(
                      label: 'COMPLETE QUEST',
                      icon: Icons.check_rounded,
                      onPressed: () {
                        ai.completeQuest();
                        storage.addWorkoutToHistory({
                          'name': 'System Daily Quest',
                          'date': DateTime.now().toIso8601String(),
                        });
                      },
                      width: double.infinity,
                      gradient: theme.gradient,
                    ),
                ],
              ),
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Quest pending... awaiting weather data.',
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrackingControls(SensorService sensor, AppTheme theme) {
    return GlassCard(
      theme: theme,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  label: sensor.isTracking ? 'Stop Tracking' : 'Start Tracking',
                  icon: sensor.isTracking
                      ? Icons.stop_rounded
                      : Icons.play_arrow_rounded,
                  onPressed: sensor.isTracking
                      ? sensor.stopTracking
                      : sensor.startTracking,
                  width: double.infinity,
                  gradient: sensor.isTracking ? theme.pinkGradient : theme.gradient,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: sensor.toggleDemoMode,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: sensor.isDemoMode
                    ? theme.amber.withValues(alpha: storageAlpha(theme, 0.1))
                    : theme.border.withValues(alpha: storageAlpha(theme, 0.4)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: sensor.isDemoMode
                      ? theme.amber.withValues(alpha: storageAlpha(theme, 0.5))
                      : theme.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.science_rounded,
                    color: sensor.isDemoMode
                        ? theme.amber
                        : theme.textSecondary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Demo Mode',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    sensor.isDemoMode ? 'ON' : 'OFF',
                    style: TextStyle(
                      color: sensor.isDemoMode
                          ? theme.amber
                          : theme.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38,
                    height: 22,
                    decoration: BoxDecoration(
                      color: sensor.isDemoMode
                          ? theme.amber
                          : theme.border,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      alignment: sensor.isDemoMode
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double storageAlpha(AppTheme theme, double lightAlpha) {
    return theme.isDark ? (lightAlpha * 1.5).clamp(0.0, 1.0) : lightAlpha;
  }
}
