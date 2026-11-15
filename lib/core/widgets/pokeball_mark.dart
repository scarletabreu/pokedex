import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Pokébola dibujada con CustomPainter (sin assets).
class PokeballMark extends StatelessWidget {
  final double size;
  final Color top;
  final Color bottom;
  final Color line;

  const PokeballMark({
    super.key,
    this.size = 64,
    this.top = const Color(0xFFE53935),
    this.bottom = Colors.white,
    this.line = const Color(0xFF15161A),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PokeballPainter(top, bottom, line)),
    );
  }
}

class _PokeballPainter extends CustomPainter {
  final Color top;
  final Color bottom;
  final Color line;

  const _PokeballPainter(this.top, this.bottom, this.line);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final stroke = r * 0.12;
    final rect = Rect.fromCircle(center: c, radius: r - stroke / 2);

    canvas.drawArc(rect, math.pi, math.pi, true, Paint()..color = top);
    canvas.drawArc(rect, 0, math.pi, true, Paint()..color = bottom);

    final linePaint = Paint()
      ..color = line
      ..strokeWidth = stroke * 0.9;
    canvas.drawLine(
      Offset(c.dx - r + stroke / 2, c.dy),
      Offset(c.dx + r - stroke / 2, c.dy),
      linePaint,
    );

    canvas.drawCircle(
      c,
      r - stroke / 2,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    canvas.drawCircle(c, r * 0.28, Paint()..color = line);
    canvas.drawCircle(c, r * 0.17, Paint()..color = bottom);
  }

  @override
  bool shouldRepaint(_PokeballPainter old) =>
      old.top != top || old.bottom != bottom || old.line != line;
}
