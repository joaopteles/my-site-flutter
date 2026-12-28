import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Marca JT dentro da moldura de um celular, em degradê azul sobre
/// fundo escuro arredondado. Mesmo desenho do favicon.svg, desenhado
/// com [CustomPainter] para não depender de asset nem pacote.
class LogoMark extends StatelessWidget {
  const LogoMark({this.size = 36, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _LogoMarkPainter()),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Geometria desenhada numa grade 512x512, igual à do favicon.svg.
    final double s = size.width / 512;
    Offset p(double x, double y) => Offset(x * s, y * s);

    final Paint background = Paint()..color = const Color(0xFF101736);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(112 * s),
      ),
      background,
    );

    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54 * s
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        const <Color>[Color(0xFF38BDF8), Color(0xFF4F46E5)],
      );

    // Topo + lateral esquerda superior da moldura.
    final Path frameTop = Path()
      ..moveTo(p(118, 272).dx, p(118, 272).dy)
      ..lineTo(p(118, 140).dx, p(118, 140).dy)
      ..quadraticBezierTo(
        p(118, 74).dx,
        p(118, 74).dy,
        p(184, 74).dx,
        p(184, 74).dy,
      )
      ..lineTo(p(328, 74).dx, p(328, 74).dy)
      ..quadraticBezierTo(
        p(394, 74).dx,
        p(394, 74).dy,
        p(394, 140).dx,
        p(394, 140).dy,
      )
      ..lineTo(p(394, 198).dx, p(394, 198).dy);
    canvas.drawPath(frameTop, stroke);

    // Barra e haste do T (a barra encosta na moldura).
    canvas.drawLine(p(246, 170), p(394, 170), stroke);
    canvas.drawLine(p(320, 170), p(320, 356), stroke);

    // Lateral direita inferior + base da moldura.
    final Path frameBottom = Path()
      ..moveTo(p(394, 246).dx, p(394, 246).dy)
      ..lineTo(p(394, 372).dx, p(394, 372).dy)
      ..quadraticBezierTo(
        p(394, 438).dx,
        p(394, 438).dy,
        p(328, 438).dx,
        p(328, 438).dy,
      )
      ..lineTo(p(184, 438).dx, p(184, 438).dy)
      ..quadraticBezierTo(
        p(118, 438).dx,
        p(118, 438).dy,
        p(118, 372).dx,
        p(118, 372).dy,
      )
      ..lineTo(p(118, 318).dx, p(118, 318).dy);
    canvas.drawPath(frameBottom, stroke);

    // J: haste, curva e gancho fundindo com a moldura.
    final Path letterJ = Path()
      ..moveTo(p(222, 164).dx, p(222, 164).dy)
      ..lineTo(p(222, 302).dx, p(222, 302).dy)
      ..quadraticBezierTo(
        p(222, 356).dx,
        p(222, 356).dy,
        p(168, 356).dx,
        p(168, 356).dy,
      )
      ..lineTo(p(118, 356).dx, p(118, 356).dy);
    canvas.drawPath(letterJ, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
