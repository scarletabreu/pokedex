import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Encabezado estilo Pokédex: lente azul que pulsa, LEDs y título pixelado.
class PokedexAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;

  const PokedexAppBar({
    super.key,
    required this.title,
    this.actions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEF5350), PokedexColors.red, PokedexColors.redDark],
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
          child: Row(
            children: [
              if (canPop) ...[
                PokedexIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Volver',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 10),
              ],
              const _Lens(),
              const SizedBox(width: 10),
              if (MediaQuery.sizeOf(context).width >= 400) ...[
                const _Leds(),
                const SizedBox(width: 14),
              ] else
                const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 13,
                    color: Colors.white,
                    shadows: [
                      Shadow(color: Colors.black87, offset: Offset(2, 2)),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
              ),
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
        minimumSize: const Size(40, 40),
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
