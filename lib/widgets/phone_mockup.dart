import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/profile_data.dart';
import '../theme/app_theme.dart';

/// Elemento memorável do hero: um celular flutuando com um mini app
/// Flutter dentro — perfil, stack e um "build" animado. Flutua suave
/// e inclina com o parallax do mouse.
class PhoneMockup extends StatefulWidget {
  const PhoneMockup({this.parallax = Offset.zero, super.key});

  final Offset parallax;

  @override
  State<PhoneMockup> createState() => _PhoneMockupState();
}

class _PhoneMockupState extends State<PhoneMockup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double floatY = math.sin(_controller.value * math.pi) * -12;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(widget.parallax.dx * 0.10)
            ..rotateX(-widget.parallax.dy * 0.07)
            ..translateByDouble(
              widget.parallax.dx * 10,
              floatY + widget.parallax.dy * 8,
              0,
              1,
            ),
          child: child,
        );
      },
      child: _phone(),
    );
  }

  Widget _phone() {
    return Container(
      width: 272,
      height: 552,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(44),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.28),
            blurRadius: 64,
            offset: const Offset(0, 28),
          ),
          const BoxShadow(
            color: Colors.black54,
            blurRadius: 36,
            offset: Offset(0, 18),
          ),
        ],
      ),
      padding: const EdgeInsets.all(11),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF0D1622), Color(0xFF0B0F14)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _statusBar(),
              const SizedBox(height: 30),
              _avatar(),
              const SizedBox(height: 18),
              const Text(
                ProfileData.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                ProfileData.role,
                style: TextStyle(color: AppTheme.accent, fontSize: 14.5),
              ),
              const SizedBox(height: 4),
              const Text(
                'dti digital · Belo Horizonte',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: <Widget>[
                  for (final String skill in ProfileData.skills.take(5))
                    _miniChip(skill),
                ],
              ),
              const Spacer(),
              _codeCard(),
              const SizedBox(height: 14),
              _buildBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        const Text(
          '9:41',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        Container(
          width: 74,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const Row(
          children: <Widget>[
            Icon(Icons.signal_cellular_alt, size: 14, color: Colors.white),
            SizedBox(width: 4),
            Icon(Icons.wifi, size: 14, color: Colors.white),
            SizedBox(width: 4),
            Icon(Icons.battery_full, size: 16, color: Colors.white),
          ],
        ),
      ],
    );
  }

  Widget _avatar() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: <Color>[AppTheme.accent, AppTheme.accentSecondary],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.45),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'JT',
        style: TextStyle(
          color: Color(0xFF082F49),
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _miniChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 11.5),
      ),
    );
  }

  Widget _codeCard() {
    const TextStyle code = TextStyle(
      fontFamily: 'monospace',
      fontSize: 11.5,
      height: 1.55,
      color: Color(0xFFCBD5E1),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: const Text.rich(
        TextSpan(
          style: code,
          children: <InlineSpan>[
            TextSpan(
              text: 'class ',
              style: TextStyle(color: Color(0xFFC084FC)),
            ),
            TextSpan(text: 'Joao extends '),
            TextSpan(
              text: 'MobileLead',
              style: TextStyle(color: AppTheme.accent),
            ),
            TextSpan(text: ' {\n  stack = ['),
            TextSpan(
              text: "'Flutter', 'Dart'",
              style: TextStyle(color: Color(0xFFFBBF24)),
            ),
            TextSpan(text: '];\n}'),
          ],
        ),
      ),
    );
  }

  Widget _buildBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Row(
          children: <Widget>[
            Icon(Icons.rocket_launch, size: 15, color: AppTheme.accent),
            SizedBox(width: 7),
            Text(
              'flutter build web · apk',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return LinearProgressIndicator(
                value: 0.25 + _controller.value * 0.75,
                minHeight: 6,
                backgroundColor: AppTheme.surfaceVariant,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppTheme.accent,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
