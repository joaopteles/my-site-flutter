import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Reveal disparado pelo scroll: quando o widget entra na viewport,
/// anima blur + fade + slide uma única vez. Sem dependências —
/// escuta o [ScrollController] e mede a posição global.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    required this.controller,
    required this.child,
    this.delay = Duration.zero,
    this.onVisible,
    super.key,
  });

  final ScrollController controller;
  final Widget child;
  final Duration delay;
  final VoidCallback? onVisible;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  Timer? _pollTimer;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    widget.controller.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    // Rede de segurança: se o salto de scroll (ex.: clique em "Sobre")
    // passar direto pela seção sem disparar o listener a tempo, a
    // checagem periódica garante que o conteúdo não fique invisível.
    _pollTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _check(),
    );
  }

  void _check() {
    if (_triggered || !mounted) {
      return;
    }
    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }
    final double top = renderObject.localToGlobal(Offset.zero).dy;
    final double viewportHeight = MediaQuery.sizeOf(context).height;
    if (top < viewportHeight * 0.95) {
      _triggered = true;
      _pollTimer?.cancel();
      widget.onVisible?.call();
      Future<void>.delayed(widget.delay, () {
        if (mounted) {
          _animation.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    widget.controller.removeListener(_check);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutCubic.transform(_animation.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 34 * (1 - t)),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: 10 * (1 - t),
                sigmaY: 10 * (1 - t),
              ),
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
