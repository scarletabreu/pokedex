import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class LandscapeLights extends StatelessWidget {
  const LandscapeLights({super.key});

  @override
  Widget build(BuildContext context) {
    const leds = [Color(0xFFFF5252), Color(0xFFFFD740), Color(0xFF69F0AE)];

    return Row(
      children: [
        Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PokedexColors.lensBlue,
                border: Border.all(color: Colors.white, width: 2.5),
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
        const SizedBox(width: 14),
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
