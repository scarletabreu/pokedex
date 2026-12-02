import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'landscape_lights.dart';

class LandscapeFrame extends StatelessWidget {
  const LandscapeFrame({super.key, required this.status, required this.child});

  final Widget status;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0E0E10),
      child: CustomPaint(
        painter: const _FramePainter(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 4, 30, 6),
            child: Column(
              children: [
                SizedBox(
                  height: 34,
                  child: Row(
                    children: [
                      const LandscapeLights(),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: status,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _Screen(child: child)),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PokedexColors.ink, width: 4),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B2723), Color(0xFF15201C)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CustomPaint(painter: const _ScanlinePainter(), child: child),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter old) => false;
}

/// Marco exterior: degradado naranja-rojizo, bordes biselados, esquinas
/// técnicas, remaches y circuitos.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final full = Offset.zero & size;

    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEF5350), PokedexColors.red, PokedexColors.redDark],
        ).createShader(full),
    );

    // Bordes: negro exterior + bisel claro + sombra interior.
    final outer = RRect.fromRectAndRadius(
      full.deflate(5),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xFF15161A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(full.deflate(11), const Radius.circular(14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFCDD2).withValues(alpha: 0.55),
    );

    // Esquinas técnicas en "L".
    final bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.square
      ..color = const Color(0xFF15161A);
    const m = 16.0;
    const l = 30.0;
    for (final sx in [1.0, -1.0]) {
      for (final sy in [1.0, -1.0]) {
        final x = sx == 1 ? m : w - m;
        final y = sy == 1 ? m : h - m;
        canvas.drawPath(
          Path()
            ..moveTo(x + sx * l, y)
            ..lineTo(x, y)
            ..lineTo(x, y + sy * l),
          bracket,
        );
      }
    }

    // Circuitos finos arriba a la derecha y abajo a la izquierda.
    final circuit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF7F1414).withValues(alpha: 0.8);
    final node = Paint()..color = const Color(0xFF15161A);

    void trace(double x, double y, double dir) {
      final path = Path()
        ..moveTo(x, y)
        ..lineTo(x + dir * 40, y)
        ..lineTo(x + dir * 62, y + 16)
        ..lineTo(x + dir * 150, y + 16);
      canvas.drawPath(path, circuit);
      canvas.drawCircle(Offset(x + dir * 150, y + 16), 3.5, node);
      canvas.drawCircle(Offset(x, y), 3.5, node);
    }

    trace(w * 0.52, 18, 1);
    trace(w * 0.68, 18, 1);
    trace(w * 0.48, h - 42, -1);

    // Remaches.
    for (final o in [
      Offset(24, 24),
      Offset(w - 24, 24),
      Offset(24, h - 24),
      Offset(w - 24, h - 24),
    ]) {
      canvas.drawCircle(o, 5, node);
      canvas.drawCircle(
        o.translate(-1, -1),
        1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.6),
      );
    }

    // Rejilla de altavoz a la derecha.
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w - 66 - i * 9.0, h - 38, 4, math.min(24.0, h * 0.08)),
          const Radius.circular(2),
        ),
        node,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => false;
}
