import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Faixa infinita (marquee) de skills, rolando continuamente.
/// Duplica o conteúdo e translada metade da largura em loop.
class SkillsMarquee extends StatefulWidget {
  const SkillsMarquee({required this.items, super.key});

  final List<String> items;

  @override
  State<SkillsMarquee> createState() => _SkillsMarqueeState();
}

class _SkillsMarqueeState extends State<SkillsMarquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final GlobalKey _rowKey = GlobalKey();
  double _rowWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final RenderBox? box =
        _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && mounted && box.size.width != _rowWidth) {
      setState(() => _rowWidth = box.size.width);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _item(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.bolt, size: 15, color: AppTheme.accent),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = <Widget>[
      for (final String item in widget.items) _item(item),
      for (final String item in widget.items) _item(item),
    ];
    return ClipRect(
      child: SizedBox(
        height: 44,
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              final double dx = _rowWidth == 0
                  ? 0
                  : -_controller.value * (_rowWidth / 2);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Row(
              key: _rowKey,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
