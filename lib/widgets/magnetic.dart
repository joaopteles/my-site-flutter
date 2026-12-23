import 'package:flutter/material.dart';

/// Botão magnético: o conteúdo é atraído levemente pelo cursor
/// no hover (web/desktop) e volta ao lugar ao sair. No mobile,
/// sem hover, comporta-se como um widget comum.
class Magnetic extends StatefulWidget {
  const Magnetic({required this.child, this.strength = 0.22, super.key});

  final Widget child;
  final double strength;

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic> {
  Offset _offset = Offset.zero;
  final GlobalKey _key = GlobalKey();

  void _onHover(PointerEvent event) {
    final RenderBox? box =
        _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) {
      return;
    }
    final Offset local = box.globalToLocal(event.position);
    final Offset center = Offset(box.size.width / 2, box.size.height / 2);
    setState(() {
      _offset = (local - center) * widget.strength;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => setState(() => _offset = Offset.zero),
      child: AnimatedContainer(
        key: _key,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(_offset.dx, _offset.dy, 0),
        child: widget.child,
      ),
    );
  }
}
