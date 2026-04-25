import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/common_widgets.dart';
import '../services/storage_service.dart';
import '../services/sensor_service.dart';
import '../services/weather_service.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final sensor = context.watch<SensorService>();
    final weather = context.watch<WeatherService>();
    final theme = AppTheme(isDark: storage.isDarkMode);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          FadeSlideIn(child: _buildHeader(theme)),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: _buildProfileCard(storage, theme),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _buildStatsOverview(sensor, theme),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: _buildWeatherCard(weather, theme),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 400),
            child: _buildSettingsSection(context, storage, theme),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 500),
            child: _buildLogoutButton(context, theme),
          ),
          const SizedBox(height: 24),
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
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 10),
            Text(
              'Profile',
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
          'Your rank and achievements',
          style: TextStyle(color: theme.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildProfileCard(StorageService storage, AppTheme theme) {
    return GlassCard(
      theme: theme,
      gradientColors: [
        theme.violet.withValues(alpha: storageAlpha(theme, 0.15)),
        theme.card,
      ],
      borderColor: theme.violet.withValues(alpha: storageAlpha(theme, 0.4)),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: theme.gradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.violet.withValues(alpha: 0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Lv ${storage.level}',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  storage.playerName,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: theme.gradient,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        storage.rank,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
                if (storage.playerEmail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    storage.playerEmail,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Level Progress',
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '${storage.totalXp % 500} / 500 XP',
                          style: TextStyle(
                            color: theme.violet,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: LinearProgressIndicator(
                        value: storage.levelProgress,
                        minHeight: 6,
                        backgroundColor: theme.border,
                        valueColor: AlwaysStoppedAnimation<Color>(theme.violet),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(SensorService sensor, AppTheme theme) {
    return GlassCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TODAY\'S STATS',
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
              _statBox(sensor.steps.toString(), 'Steps',
                  Icons.directions_walk_rounded, theme.violet, theme),
              const SizedBox(width: 10),
              _statBox(sensor.calories.toStringAsFixed(0), 'kcal',
                  Icons.local_fire_department_rounded, theme.pink, theme),
              const SizedBox(width: 10),
              _statBox(sensor.distanceKm.toStringAsFixed(2), 'km',
                  Icons.route_rounded, theme.cyan, theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(
      String value, String unit, IconData icon, Color color, AppTheme theme) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: storageAlpha(theme, 0.08)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: storageAlpha(theme, 0.2))),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              unit,
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard(WeatherService weather, AppTheme theme) {
    if (weather.weather == null) return const SizedBox.shrink();
    final w = weather.weather!;
    return GlassCard(
      theme: theme,
      child: Row(
        children: [
          Text(w.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.cityName,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  w.description.toUpperCase(),
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${w.temp.toStringAsFixed(0)}°C',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Humidity: ${w.humidity}%',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
      BuildContext context, StorageService storage, AppTheme theme) {
    return GlassCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SETTINGS',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _settingsItem(
            icon: Icons.track_changes_rounded,
            title: 'Step Goal',
            subtitle: '${storage.stepGoal} steps',
            color: theme.violet,
            onTap: () => _showGoalDialog(context, storage, theme),
            theme: theme,
          ),
          _divider(theme),
          _settingsItem(
            icon: Icons.notifications_rounded,
            title: 'Notifications',
            subtitle: storage.notificationsEnabled ? 'Enabled' : 'Disabled',
            color: theme.pink,
            onTap: () => storage.toggleNotifications(),
            trailing: Switch(
              value: storage.notificationsEnabled,
              onChanged: (_) => storage.toggleNotifications(),
              activeThumbColor: theme.pink,
            ),
            theme: theme,
          ),
          _divider(theme),
          _settingsItem(
            icon: Icons.person_outline_rounded,
            title: 'Change Name',
            subtitle: storage.playerName,
            color: theme.cyan,
            onTap: () => _showNameDialog(context, storage, theme),
            theme: theme,
          ),
          _divider(theme),
          _settingsItem(
            icon: Icons.info_outline_rounded,
            title: 'About FitPro',
            subtitle: 'Version 1.0.0',
            color: theme.amber,
            onTap: () {},
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _settingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required AppTheme theme,
    Widget? trailing,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: storageAlpha(theme, 0.1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded,
                color: theme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _divider(AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(color: theme.border, height: 1, thickness: 1),
    );
  }

  void _showGoalDialog(BuildContext context, StorageService storage, AppTheme theme) {
    final controller = TextEditingController(text: storage.stepGoal.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.surface,
        title: Text('Daily Step Goal', style: TextStyle(color: theme.textPrimary)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: theme.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter goal (e.g. 10000)',
            hintStyle: TextStyle(color: theme.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: theme.border)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: theme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              final goal = int.tryParse(controller.text);
              if (goal != null && goal > 0) {
                storage.setStepGoal(goal);
              }
              Navigator.pop(ctx);
            },
            child: Text('Save', style: TextStyle(color: theme.violet, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showNameDialog(BuildContext context, StorageService storage, AppTheme theme) {
    final controller = TextEditingController(text: storage.playerName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.surface,
        title: Text('Change Player Name', style: TextStyle(color: theme.textPrimary)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: theme.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: TextStyle(color: theme.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: theme.border)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: theme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                storage.setPlayerName(controller.text);
              }
              Navigator.pop(ctx);
            },
            child: Text('Save', style: TextStyle(color: theme.violet, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AppTheme theme) {
    return GlassCard(
      theme: theme,
      borderColor: theme.pink.withValues(alpha: 0.3),
      child: InkWell(
        onTap: () => _showLogoutConfirm(context, theme),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: theme.pink, size: 20),
            const SizedBox(width: 10),
            Text(
              'LOGOUT FROM SYSTEM',
              style: TextStyle(
                color: theme.pink,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirm(BuildContext context, AppTheme theme) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.surface,
        title: Text('Logout', style: TextStyle(color: theme.textPrimary)),
        content: Text('Are you sure you want to disconnect from the System?', 
          style: TextStyle(color: theme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: theme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final auth = context.read<AuthService>();
              final storage = context.read<StorageService>();
              await storage.clearLocalData();
              await auth.logout();
              if (context.mounted) Navigator.pop(ctx);
            },
            child: Text('Logout', style: TextStyle(color: theme.pink, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  double storageAlpha(AppTheme theme, double lightAlpha) {
    return theme.isDark ? (lightAlpha * 1.5).clamp(0.0, 1.0) : lightAlpha;
  }
}
