import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Encabezado estilo Pokédex: lente azul que pulsa, LEDs y título pixelado.
class PokedexAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const _titleStyle = TextStyle(
    inherit: false,
    fontFamily: AppFonts.display,
    fontSize: 13,
    color: Colors.white,
    shadows: [Shadow(color: Colors.black87, offset: Offset(2, 2))],
  );

  final String title;
  final List<Widget> actions;
  final bool _stacked;
  final bool _canPop;
  final double _height;

  const PokedexAppBar._(
    this.title,
    this.actions,
    this._stacked,
    this._canPop,
    this._height,
  );

  factory PokedexAppBar(
    BuildContext context, {
    required String title,
    List<Widget> actions = const [],
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = MediaQuery.paddingOf(context).horizontal + 24;
    final contentWidth = (width - horizontalPadding).clamp(1.0, width);
    final canPop = Navigator.of(context).canPop();
    final actionsWidth = actions.fold<double>(
      0,
      (width, action) => width + (action is SizedBox ? action.width ?? 0 : 48),
    );
    final decorationWidth = width >= 400 ? 115 : 60;
    final controlsWidth = decorationWidth + actionsWidth + (canPop ? 58 : 0);
    final painter = TextPainter(
      text: TextSpan(text: title.toUpperCase(), style: _titleStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final stacked = painter.width > contentWidth - controlsWidth;
    painter.layout(
      maxWidth: stacked ? contentWidth : contentWidth - controlsWidth,
    );
    final height = stacked ? 64 + painter.height : 76.0;
    painter.dispose();
    return PokedexAppBar._(title, actions, stacked, canPop, height);
  }

  @override
  Size get preferredSize => Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      header: true,
      child: Text(
        title.toUpperCase(),
        semanticsLabel: title,
        style: _titleStyle,
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1);
    final back = _canPop
        ? PokedexIconButton(
            icon: Icons.arrow_back,
            tooltip: 'Volver',
            onPressed: () => Navigator.of(context).maybePop(),
          )
        : null;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [PokedexColors.redHeader, PokedexColors.redDark],
        ),
        border: Border(bottom: BorderSide(color: PokedexColors.ink, width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _stacked
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    Row(children: [?back, const Spacer(), ...actions]),
                  ],
                )
              : Row(
                  children: [
                    if (back != null) ...[back, const SizedBox(width: 10)],
                    const _Lens(),
                    const SizedBox(width: 10),
                    if (MediaQuery.sizeOf(context).width >= 400) ...[
                      const _Leds(),
                      const SizedBox(width: 14),
                    ] else
                      const SizedBox(width: 4),
                    Expanded(child: heading),
                    ...actions,
                  ],
                ),
        ),
      ),
    );
  }
}

class PokedexIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool? selected;

  const PokedexIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      isSelected: selected,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
        foregroundColor: selected == true
            ? const Color(0xFFFFE082)
            : Colors.white,
        backgroundColor: Colors.black.withValues(alpha: 0.22),
        shape: const CircleBorder(
          side: BorderSide(color: PokedexColors.ink, width: 2),
        ),
      ),
    );
  }
}

class _Lens extends StatelessWidget {
  const _Lens();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: PokedexColors.ink, width: 3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(5),
            child:
                Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment(-0.3, -0.3),
                          colors: [
                            Color(0xFFB3E5FC),
                            PokedexColors.lensBlue,
                            Color(0xFF0277BD),
                          ],
                          stops: [0, 0.45, 1],
                        ),
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .custom(
                      duration: 1600.ms,
                      curve: Curves.easeInOut,
                      builder: (context, value, child) => DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: PokedexColors.lensBlue.withValues(
                                alpha: 0.25 + 0.5 * value,
                              ),
                              blurRadius: 4 + 10 * value,
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    ),
          ),
          Positioned(
            top: 10,
            left: 11,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Leds extends StatelessWidget {
  const _Leds();

  @override
  Widget build(BuildContext context) {
    const colors = [Color(0xFFFF5252), Color(0xFFFFD740), Color(0xFF69F0AE)];

    return Row(
      children: [
        for (var i = 0; i < colors.length; i++)
          Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors[i],
                  border: Border.all(color: PokedexColors.ink, width: 1.5),
                  boxShadow: [BoxShadow(color: colors[i], blurRadius: 5)],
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
