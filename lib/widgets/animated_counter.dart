import 'package:flutter/material.dart';

/// Contador animado que sobe de 0 até [value] quando [start] vira true.
class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    required this.value,
    required this.start,
    this.suffix = '',
    super.key,
  });

  final int value;
  final bool start;
  final String suffix;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    if (widget.start) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.start && !oldWidget.start) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        final int current = (widget.value * _animation.value).round();
        return Text(
          '$current${widget.suffix}',
          style: const TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: Colors.white,
          ),
        );
      },
    );
  }
}
