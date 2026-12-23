import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fundo animado do hero: grade sutil, orbes de gradiente que respiram
/// e partículas ascendentes. Tudo com CustomPaint, sem dependências.
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({this.parallax = Offset.zero, super.key});

  /// Deslocamento normalizado (-1..1) vindo do mouse, para parallax.
  final Offset parallax;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return CustomPaint(
            painter: _BackgroundPainter(_controller.value, widget.parallax),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.t, this.parallax);

  /// Progresso do loop, de 0 a 1.
  final double t;
  final Offset parallax;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // Base em gradiente diagonal.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF0B0F14),
            Color(0xFF0D1622),
            Color(0xFF101827),
          ],
        ).createShader(rect),
    );

    _orb(
      canvas,
      size,
      center: Offset(
        size.width * (0.82 + 0.05 * math.sin(t * math.pi * 2)) -
            parallax.dx * 26,
        size.height * (0.12 + 0.06 * math.cos(t * math.pi * 2)) -
            parallax.dy * 20,
      ),
      radius: size.shortestSide * 0.55,
      color: AppTheme.accent,
      opacity: 0.20,
    );
    _orb(
      canvas,
      size,
      center: Offset(
        size.width * (0.08 + 0.04 * math.cos(t * math.pi * 2)) +
            parallax.dx * 18,
        size.height * (0.85 + 0.05 * math.sin(t * math.pi * 2)) +
            parallax.dy * 14,
      ),
      radius: size.shortestSide * 0.48,
      color: AppTheme.accentSecondary,
      opacity: 0.16,
    );

    _grid(canvas, size);
    _particles(canvas, size);
  }

  void _orb(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
    required double opacity,
  }) {
    final Rect orbRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ).createShader(orbRect),
    );
  }

  void _grid(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    const double step = 56;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _particles(Canvas canvas, Size size) {
    final math.Random random = math.Random(42);
    for (int i = 0; i < 42; i++) {
      final double seedX = random.nextDouble();
      final double seedY = random.nextDouble();
      final double speed = 0.25 + random.nextDouble() * 0.75;
      final double radius = 1 + random.nextDouble() * 2.2;
      final double y = ((seedY - t * speed) % 1.0) * size.height;
      final double x =
          seedX * size.width +
          math.sin((t * 2 + seedY) * math.pi * 2) * 14 +
          parallax.dx * (6 + radius * 5);
      final double alpha =
          0.10 + 0.22 * (0.5 + 0.5 * math.sin(t * math.pi * 2 + i));
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = (i.isEven ? AppTheme.accent : AppTheme.accentSecondary)
              .withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.parallax != parallax;
}
