import 'dart:math' as math;
import 'package:flutter/material.dart';

// ──────────────────────────────────────────────────────────────────────────────
// App-wide theme tokens — light & dark
// ──────────────────────────────────────────────────────────────────────────────
class AppTheme {
  final bool isDark;
  const AppTheme({required this.isDark});

  Color get bg        => isDark ? const Color(0xFF0F0F1A) : const Color(0xFFF4F6FA);
  Color get surface   => isDark ? const Color(0xFF1A1A2E) : Colors.white;
  Color get card      => isDark ? const Color(0xFF1E1E34) : Colors.white;
  Color get border    => isDark ? const Color(0xFF2D2D50) : const Color(0xFFEBF0F5);
  Color get textPrimary   => isDark ? const Color(0xFFE8E8FF) : const Color(0xFF1A1D2E);
  Color get textSecondary => isDark ? const Color(0xFF7B7BA8) : const Color(0xFF5E6278);
  Color get violet    => const Color(0xFF8A76D6);
  Color get pink      => const Color(0xFFFF8E9E);
  Color get cyan      => const Color(0xFF4ACCEA);
  Color get amber     => const Color(0xFFFFB259);
  Color get green     => const Color(0xFF69D9A5);
  Color get navBg     => isDark ? const Color(0xFF13131F) : Colors.white;
  Color get shimmerBase   => isDark ? const Color(0xFF1E1E34) : const Color(0xFFE8EBF0);
  Color get shimmerHighlight => isDark ? const Color(0xFF2D2D50) : const Color(0xFFF4F6FA);

  LinearGradient get gradient => const LinearGradient(
    colors: [Color(0xFF8A76D6), Color(0xFF6554C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get pinkGradient => const LinearGradient(
    colors: [Color(0xFFFF8E9E), Color(0xFFFF6B8A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  BoxShadow get cardShadow => BoxShadow(
    color: isDark
        ? Colors.black.withValues(alpha: 0.4)
        : const Color(0xFF9098B1).withValues(alpha: 0.10),
    blurRadius: 24,
    offset: const Offset(0, 8),
  );

  BoxShadow get glowShadow => BoxShadow(
    color: const Color(0xFF6554C0).withValues(alpha: isDark ? 0.5 : 0.3),
    blurRadius: 20,
    offset: const Offset(0, 6),
  );

  ThemeData get materialTheme => ThemeData(
    brightness: isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: bg,
    colorScheme: isDark
        ? ColorScheme.dark(
            primary: violet,
            secondary: pink,
            surface: surface,
          )
        : ColorScheme.light(
            primary: violet,
            secondary: pink,
            surface: surface,
          ),
    fontFamily: 'Inter',
    useMaterial3: true,
  );
}

// Legacy static class for backward compat
class AppColors {
  static const bg             = Color(0xFFF4F6FA);
  static const surface        = Colors.white;
  static const card           = Colors.white;
  static const violet         = Color(0xFF8A76D6);
  static const pink           = Color(0xFFFF8E9E);
  static const cyan           = Color(0xFF4ACCEA);
  static const amber          = Color(0xFFFFB259);
  static const green          = Color(0xFF69D9A5);
  static const textPrimary    = Color(0xFF2D3142);
  static const textSecondary  = Color(0xFF9098B1);
  static const border         = Color(0xFFEBF0F5);

  static const gradient = LinearGradient(
    colors: [Color(0xFF8A76D6), Color(0xFF6554C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const cardGradient = LinearGradient(
    colors: [Colors.white, Colors.white],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ──────────────────────────────────────────────────────────────────────────────
// Theme-aware Glassmorphism card
// ──────────────────────────────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? borderRadius;
  final Color? borderColor;
  final List<Color>? gradientColors;
  final AppTheme? theme;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.gradientColors,
    this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final cardColor = t != null ? t.card : AppColors.card;
    final bColor = borderColor ?? (t != null ? t.border : Colors.transparent);
    final shadow = t != null ? t.cardShadow : BoxShadow(
      color: const Color(0xFF9098B1).withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    );

    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gradientColors != null ? null : cardColor,
        gradient: gradientColors != null
            ? LinearGradient(
                colors: gradientColors!,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(borderRadius ?? 24),
        border: Border.all(color: bColor, width: t?.isDark == false ? 1.5 : 1),
        boxShadow: [shadow],
      ),
      child: child,
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Animated Circular Progress Ring
// ──────────────────────────────────────────────────────────────────────────────
class ProgressRing extends StatefulWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final String centerLabel;
  final String subLabel;
  final AppTheme? theme;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 200,
    this.strokeWidth = 14,
    required this.centerLabel,
    required this.subLabel,
    this.theme,
  });

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _anim = Tween(begin: 0.0, end: widget.progress)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(ProgressRing old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      _anim = Tween(begin: _anim.value, end: widget.progress)
          .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
      _ctrl..reset()..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => CustomPaint(
          painter: _RingPainter(
            progress: _anim.value,
            strokeWidth: widget.strokeWidth,
            trackColor: t != null ? t.border : AppColors.border,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: Text(
                    widget.centerLabel,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subLabel,
                  style: TextStyle(
                    color: t != null ? t.textSecondary : AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;
    const startAngle = -math.pi / 2;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0) return;

    // Progress arc
    final sweep = 2 * math.pi * progress;
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.violet, AppColors.pink],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep,
      false,
      paint,
    );

    // Glow dot at tip
    if (progress > 0.02) {
      final tipAngle = startAngle + sweep;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);
      canvas.drawCircle(
        Offset(tipX, tipY),
        strokeWidth / 2 + 2,
        Paint()
          ..color = AppColors.pink.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(
        Offset(tipX, tipY),
        strokeWidth / 2,
        Paint()..color = AppColors.pink,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}

// ──────────────────────────────────────────────────────────────────────────────
// Stat card
// ──────────────────────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;
  final AppTheme? theme;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return GlassCard(
      theme: t,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: t != null ? t.textPrimary : AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: t != null ? t.textSecondary : AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Gradient Button — with press animation
// ──────────────────────────────────────────────────────────────────────────────
class GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final double? width;
  final LinearGradient? gradient;

  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.width,
    this.gradient,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween(begin: 1.0, end: 0.94)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grad = widget.gradient ?? AppColors.gradient;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) async {
        await _ctrl.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            gradient: grad,
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6554C0).withValues(alpha: 0.45),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Pulse animation (for live indicator)
// ──────────────────────────────────────────────────────────────────────────────
class PulseDot extends StatefulWidget {
  final Color color;
  final double size;
  const PulseDot({super.key, required this.color, this.size = 8});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _scale = Tween(begin: 1.0, end: 2.2)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = Tween(begin: 0.8, end: 0.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2.5,
      height: widget.size * 2.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Transform.scale(
              scale: _scale.value,
              child: Opacity(
                opacity: _opacity.value,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Shimmer loading widget
// ──────────────────────────────────────────────────────────────────────────────
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final AppTheme? theme;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 12,
    this.theme,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat();
    _anim = Tween(begin: -1.0, end: 2.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final base = t != null ? t.shimmerBase : const Color(0xFFE8EBF0);
    final highlight = t != null ? t.shimmerHighlight : const Color(0xFFF4F6FA);
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            stops: [
              (_anim.value - 0.5).clamp(0.0, 1.0),
              _anim.value.clamp(0.0, 1.0),
              (_anim.value + 0.5).clamp(0.0, 1.0),
            ],
            colors: [base, highlight, base],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Fade-in + slide-up entrance animation wrapper
// ──────────────────────────────────────────────────────────────────────────────
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const FadeSlideIn(
      {super.key, required this.child, this.delay = Duration.zero});

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
    _opacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Theme Toggle Button
// ──────────────────────────────────────────────────────────────────────────────
class ThemeToggleButton extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggle;
  const ThemeToggleButton(
      {super.key, required this.isDark, required this.onToggle});

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _rotate;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _rotate = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.isDark) {
          _ctrl.reverse();
        } else {
          _ctrl.forward();
        }
        widget.onToggle();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: widget.isDark
              ? const Color(0xFF8A76D6).withValues(alpha: 0.2)
              : const Color(0xFFEBF0F5),
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.isDark
                ? const Color(0xFF8A76D6).withValues(alpha: 0.5)
                : const Color(0xFFEBF0F5),
          ),
        ),
        child: AnimatedBuilder(
          animation: _rotate,
          builder: (_, child) => Transform.rotate(
            angle: _rotate.value * math.pi,
            child: child,
          ),
          child: Icon(
            widget.isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
            color: widget.isDark
                ? const Color(0xFFFFB259)
                : const Color(0xFF6554C0),
            size: 20,
          ),
        ),
      ),
    );
  }
}
