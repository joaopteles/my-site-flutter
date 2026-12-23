import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Card com tilt 3D e spotlight glow seguindo o cursor (web/desktop).
/// No mobile, sem hover, funciona como card comum com InkWell.
class HoverCard extends StatefulWidget {
  const HoverCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovering = false;
  Offset _cursor = const Offset(0.5, 0.5); // posição relativa 0..1
  final GlobalKey _key = GlobalKey();

  void _onHover(PointerEvent event) {
    final RenderBox? box =
        _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || box.size.isEmpty) {
      return;
    }
    final Offset local = box.globalToLocal(event.position);
    setState(() {
      _hovering = true;
      _cursor = Offset(
        (local.dx / box.size.width).clamp(0.0, 1.0),
        (local.dy / box.size.height).clamp(0.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final double rotateY = _hovering ? (_cursor.dx - 0.5) * 0.14 : 0;
    final double rotateX = _hovering ? (0.5 - _cursor.dy) * 0.14 : 0;

    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => setState(() {
        _hovering = false;
        _cursor = const Offset(0.5, 0.5);
      }),
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      child: AnimatedContainer(
        key: _key,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0012) // perspectiva
          ..rotateX(rotateX)
          ..rotateY(rotateY)
          ..translateByDouble(0, _hovering ? -5 : 0, 0, 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _hovering
                ? const <Color>[Color(0xFF182638), Color(0xFF131E2E)]
                : const <Color>[AppTheme.surface, Color(0xFF101825)],
          ),
          border: Border.all(
            color: _hovering
                ? AppTheme.accent.withValues(alpha: 0.55)
                : AppTheme.border,
          ),
          boxShadow: _hovering
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppTheme.accent.withValues(alpha: 0.18),
                    blurRadius: 34,
                    offset: const Offset(0, 16),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: <Widget>[
              // Spotlight: brilho radial que segue o cursor.
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: _hovering ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(
                          _cursor.dx * 2 - 1,
                          _cursor.dy * 2 - 1,
                        ),
                        radius: 0.85,
                        colors: <Color>[
                          AppTheme.accent.withValues(alpha: 0.16),
                          AppTheme.accent.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(padding: widget.padding, child: widget.child),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
