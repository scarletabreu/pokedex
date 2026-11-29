import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/connectivity_banner.dart';
import '../../core/widgets/pokeball_mark.dart';
import '../theme/app_theme.dart';

/// Modo avanzado (landscape): marco naranja-rojizo tecnológico y pantalla.
/// Por ahora solo muestra un aviso; la vista unificada llega en la entrega final.
class LandscapePokedexScreen extends StatelessWidget {
  const LandscapePokedexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0E0E10),
      child: CustomPaint(
        painter: const _FramePainter(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(34, 8, 34, 8),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      const _Lights(),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: const ConnectivityBanner(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Expanded(child: _Screen()),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Lights extends StatelessWidget {
  const _Lights();

  @override
  Widget build(BuildContext context) {
    const leds = [Color(0xFFFF5252), Color(0xFFFFD740), Color(0xFF69F0AE)];

    return Row(
      children: [
        Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PokedexColors.lensBlue,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(color: PokedexColors.ink, spreadRadius: 2),
                ],
              ),
            )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .custom(
              duration: 1500.ms,
              builder: (context, v, child) => DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: PokedexColors.lensBlue.withValues(
                        alpha: 0.3 + 0.5 * v,
                      ),
                      blurRadius: 6 + 12 * v,
                    ),
                  ],
                ),
                child: child,
              ),
            ),
        const SizedBox(width: 16),
        for (var i = 0; i < leds.length; i++)
          Container(
                width: 11,
                height: 11,
                margin: const EdgeInsets.only(right: 7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: leds[i],
                  border: Border.all(color: PokedexColors.ink, width: 1.5),
                  boxShadow: [BoxShadow(color: leds[i], blurRadius: 6)],
                ),
              )
              .animate(
                onPlay: (c) => c.repeat(reverse: true),
                delay: (i * 250).ms,
              )
              .fade(begin: 0.35, end: 1, duration: 800.ms),
      ],
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PokedexColors.ink, width: 5),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F2B26), Color(0xFF071512)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF69F0AE).withValues(alpha: 0.25),
            blurRadius: 14,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: CustomPaint(
          painter: const _ScanlinePainter(),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PokeballMark(size: 56)
                          .animate(onPlay: (c) => c.repeat())
                          .rotate(duration: 3.seconds),
                      const SizedBox(height: 22),
                      const Text(
                            'Modo Avanzado Viene Para La Entrega Final!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 14,
                              height: 1.9,
                              color: Color(0xFFB9F6CA),
                              shadows: [
                                Shadow(
                                  color: Color(0xFF00E676),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 300.ms)
                          .slideY(begin: 0.2, curve: Curves.easeOutCubic)
                          .then(delay: 400.ms)
                          .shimmer(duration: 1800.ms, color: Colors.white24),
                      const SizedBox(height: 18),
                      Container(
                            width: 12,
                            height: 18,
                            color: const Color(0xFFB9F6CA),
                          )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .fade(begin: 0, end: 1, duration: 600.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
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
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF7A33), Color(0xFFE5391F), Color(0xFF8E1B1B)],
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
        ..color = const Color(0xFFFFB27A).withValues(alpha: 0.8),
    );

    // Esquinas técnicas en "L".
    final bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.square
      ..color = const Color(0xFF15161A);
    const m = 20.0;
    const l = 42.0;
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
      ..color = const Color(0xFF7A1A12).withValues(alpha: 0.85);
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

    trace(w * 0.52, 26, 1);
    trace(w * 0.66, 26, 1);
    trace(w * 0.48, h - 42, -1);

    // Remaches.
    for (final o in [
      Offset(30, 30),
      Offset(w - 30, 30),
      Offset(30, h - 30),
      Offset(w - 30, h - 30),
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
