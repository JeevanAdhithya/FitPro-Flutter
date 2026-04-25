import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/common_widgets.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final theme = AppTheme(isDark: storage.isDarkMode);
    final history = storage.weekHistory;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          FadeSlideIn(child: _buildHeader(theme)),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: _buildWeekChart(storage, history, theme),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _buildHistoryList(storage, history, theme),
          ),
          if (storage.workoutHistory.isNotEmpty) ...[
            const SizedBox(height: 20),
            FadeSlideIn(
              delay: const Duration(milliseconds: 300),
              child: _buildWorkoutLog(storage, theme),
            ),
          ],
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
              child: const Icon(Icons.bar_chart_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 10),
            Text(
              'History',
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
          'Your weekly activity overview',
          style: TextStyle(color: theme.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildWeekChart(StorageService storage, List<Map<String, dynamic>> history, AppTheme theme) {
    final goal = storage.stepGoal;
    final days = history.reversed.toList();
    
    return GlassCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '7-DAY STEP CHART',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((d) {
                final steps = d['steps'] as int;
                final frac = (steps / goal).clamp(0.0, 1.0);
                final isToday = (d['date'] as DateTime)
                        .toIso8601String()
                        .substring(0, 10) ==
                    DateTime.now().toIso8601String().substring(0, 10);
                
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Container(
                            height: 110 * frac,
                            decoration: BoxDecoration(
                              gradient: isToday
                                  ? theme.gradient
                                  : LinearGradient(
                                      colors: [
                                        theme.border,
                                        theme.card,
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _dayLabel(d['date'] as DateTime),
                          style: TextStyle(
                            color: isToday
                                ? theme.violet
                                : theme.textSecondary,
                            fontSize: 10,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(DateTime d) {
    const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return labels[d.weekday % 7];
  }

  Widget _buildHistoryList(StorageService storage, List<Map<String, dynamic>> history, AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DAILY LOG',
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...history.map((d) {
          final steps = d['steps'] as int;
          final goalPct = ((steps / storage.stepGoal) * 100).clamp(0, 100).round();
          final date = d['date'] as DateTime;
          final isToday = date.toIso8601String().substring(0, 10) ==
              DateTime.now().toIso8601String().substring(0, 10);
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              theme: theme,
              padding: const EdgeInsets.all(14),
              borderColor: isToday
                  ? theme.violet.withValues(alpha: storageAlpha(theme, 0.5))
                  : theme.border,
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: isToday
                          ? theme.violet.withValues(alpha: storageAlpha(theme, 0.15))
                          : theme.border.withValues(alpha: storageAlpha(theme, 0.5)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isToday
                                ? theme.violet
                                : theme.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _monthLabel(date.month),
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '$steps steps',
                              style: TextStyle(
                                color: theme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: theme.gradient,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: const Text(
                                  'TODAY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d['calories']} kcal  •  ${d['km']} km',
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: LinearProgressIndicator(
                            value: goalPct / 100,
                            minHeight: 4,
                            backgroundColor: theme.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              goalPct >= 100
                                  ? theme.green
                                  : theme.violet,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$goalPct%',
                    style: TextStyle(
                      color: goalPct >= 100
                          ? theme.green
                          : theme.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWorkoutLog(StorageService storage, AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'COMPLETED WORKOUTS',
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...storage.workoutHistory.take(5).map((w) {
          final date = DateTime.tryParse(w['date'] ?? '') ?? DateTime.now();
          final formatted = DateFormat('MMM d, h:mm a').format(date);
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              theme: theme,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: theme.green, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w['name'],
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          formatted,
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '+25 XP',
                    style: TextStyle(
                      color: theme.violet,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  String _monthLabel(int month) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return m[month - 1];
  }

  double storageAlpha(AppTheme theme, double lightAlpha) {
    return theme.isDark ? (lightAlpha * 1.5).clamp(0.0, 1.0) : lightAlpha;
  }
}
