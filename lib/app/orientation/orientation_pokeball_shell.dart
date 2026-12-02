import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Muestra [portrait] en vertical y [landscape] en horizontal.
///
/// Al cambiar de orientación reproduce una transición de Pokébola:
/// 1. una mitad roja baja desde arriba y una blanca sube desde abajo
///    (compensando el giro del sistema para alinearse con la orientación anterior),
/// 2. la Pokébola completa gira 90° hacia la nueva orientación,
/// 3. las mitades se separan arriba y abajo revelando el nuevo modo.
///
/// El contenido se intercambia a mitad de la animación, cuando la pantalla
/// está totalmente cubierta. El modo vertical se conserva en el árbol
/// (Offstage) para no perder navegación ni estado.
class OrientationPokeballShell extends StatefulWidget {
  final Widget portrait;
  final Widget landscape;

  const OrientationPokeballShell({
    super.key,
    required this.portrait,
    required this.landscape,
  });

  @override
  State<OrientationPokeballShell> createState() =>
      _OrientationPokeballShellState();
}

class _OrientationPokeballShellState extends State<OrientationPokeballShell>
    with SingleTickerProviderStateMixin {
  static const _swapPoint = 0.5;

  late final AnimationController _controller;

  Size? _lastLandscapeSize;
  bool? _deviceLandscape; // lo que dicta el dispositivo
  bool _showLandscape = false; // lo que se está mostrando
  bool _targetLandscape = false; // hacia qué orientación va la transición
  bool _swapped = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 2600),
          )
          ..addListener(_onTick)
          ..addStatusListener(_onStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height;
    if (landscape) _lastLandscapeSize = size;

    if (_deviceLandscape == null || MediaQuery.disableAnimationsOf(context)) {
      if (_controller.isAnimating) _controller.reset();
      _deviceLandscape = landscape;
      _showLandscape = landscape;
      return;
    }

    if (landscape != _deviceLandscape) {
      _deviceLandscape = landscape;

      if (!_controller.isAnimating) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _start();
        });
      }
    }
  }

  void _start() {
    if (_showLandscape == _deviceLandscape || _controller.isAnimating) return;
    _targetLandscape = _deviceLandscape!;
    _swapped = false;
    _controller.forward(from: 0);
  }

  void _onTick() {
    if (!_swapped && _controller.value >= _swapPoint) {
      _swapped = true;
      setState(() => _showLandscape = _deviceLandscape!);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (!mounted) return;

    if (status == AnimationStatus.completed) {
      _controller.reset();

      // Si el usuario volvió a rotar durante la animación, reproducir otra vez.
      if (_showLandscape != _deviceLandscape) _start();
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animating = _controller.isAnimating;
    // Durante el cierre de la Pokébola, la vista horizontal saliente sigue
    // visible un instante y conserva las dimensiones de sus dos paneles.
    final outgoingSize = _deviceLandscape == false ? _lastLandscapeSize : null;

    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: animating,
          child: AbsorbPointer(
            absorbing: animating,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Offstage(
                  offstage: _showLandscape,
                  child: TickerMode(
                    enabled: !_showLandscape,
                    child: ExcludeFocus(
                      excluding: animating || _showLandscape,
                      child: widget.portrait,
                    ),
                  ),
                ),
                if (_showLandscape)
                  ExcludeFocus(
                    excluding: animating,
                    child: ClipRect(
                      child: OverflowBox(
                        minWidth: outgoingSize?.width,
                        maxWidth: outgoingSize?.width,
                        minHeight: outgoingSize?.height,
                        maxHeight: outgoingSize?.height,
                        child: MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(size: outgoingSize),
                          child: widget.landscape,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (animating)
          Positioned.fill(
            child: _PokeballCover(
              animation: _controller,
              toLandscape: _targetLandscape,
            ),
          ),
      ],
    );
  }
}

class _PokeballCover extends StatelessWidget {
  final Animation<double> animation;
  final bool toLandscape;

  const _PokeballCover({required this.animation, required this.toLandscape});

  static const _close = Interval(0.0, 0.30);
  static const _rotate = Interval(0.34, 0.66);
  static const _open = Interval(0.70, 1.0);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        // Cuadrado que circunscribe la pantalla: sigue cubriéndola al rotar.
        final s = math.sqrt(w * w + h * h);
        final buttonSize = (math.min(w, h) * 0.22)
            .clamp(72.0, 120.0)
            .toDouble();

        // Empezamos rotados ±90° para alinearnos con la orientación previa
        // y terminamos en 0° (arriba/abajo en la orientación actual).
        final startAngle = toLandscape ? -math.pi / 2 : math.pi / 2;

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final v = animation.value;
            final close = Curves.easeOutCubic.transform(_close.transform(v));
            final rotate = Curves.easeInOutCubic.transform(
              _rotate.transform(v),
            );
            final open = Curves.easeInCubic.transform(_open.transform(v));

            final shift = (s / 2) * ((1 - close) + open);
            final pulse = math.sin(rotate * math.pi);
            final buttonScale =
                Curves.easeOutBack.transform(close) * (1 - open);
            final currentAngle = startAngle * (1 - rotate);

            return OverflowBox(
              minWidth: s,
              maxWidth: s,
              minHeight: s,
              maxHeight: s,
              child: Transform.rotate(
                angle: currentAngle,
                child: SizedBox(
                  width: s,
                  height: s,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: s / 2,
                        child: Transform.translate(
                          offset: Offset(0, -shift),
                          child: const _Half(isTop: true),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: s / 2,
                        child: Transform.translate(
                          offset: Offset(0, shift),
                          child: const _Half(isTop: false),
                        ),
                      ),
                      Center(
                        child: Transform.scale(
                          scale: buttonScale.clamp(0.0, 1.4).toDouble(),
                          child: _CenterButton(size: buttonSize, glow: pulse),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Half extends StatelessWidget {
  final bool isTop;

  const _Half({required this.isTop});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isTop
              ? const [Color(0xFFEF5350), Color(0xFFB71C1C)]
              : const [Color(0xFFF7F7F7), Color(0xFFCFCFCF)],
        ),
      ),
      child: Align(
        alignment: isTop ? Alignment.bottomCenter : Alignment.topCenter,
        child: Container(height: 16, color: const Color(0xFF111111)),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  final double size;
  final double glow;

  const _CenterButton({required this.size, required this.glow});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: const Color(0xFF111111), width: size * 0.12),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.35 + 0.5 * glow),
            blurRadius: 8 + 28 * glow,
            spreadRadius: 2 + 6 * glow,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.4,
          height: size * 0.4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFBDBDBD), width: 3),
          ),
        ),
      ),
    );
  }
}
