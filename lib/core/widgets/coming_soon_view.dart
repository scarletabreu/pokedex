import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'pokeball_mark.dart';

/// Vista de "próximamente" con Pokébola giratoria, reutilizada por las
/// secciones que se completan en la entrega final.
class ComingSoonView extends StatelessWidget {
  final String title;
  final String message;

  const ComingSoonView({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PokeballMark(size: 84)
                .animate(onPlay: (c) => c.repeat())
                .rotate(duration: 4.seconds)
                .animate()
                .fadeIn(duration: 400.ms)
                .scale(
                  begin: const Offset(0.6, 0.6),
                  curve: Curves.easeOutBack,
                ),
            const SizedBox(height: 24),
            Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 13,
                height: 1.6,
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ).animate().fadeIn(delay: 350.ms),
            const SizedBox(height: 20),
            Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: PokedexColors.red,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PokedexColors.ink, width: 2),
                  ),
                  child: const Text(
                    'PRÓXIMAMENTE',
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 9,
                      color: Colors.white,
                    ),
                  ),
                )
                .animate(delay: 500.ms)
                .fadeIn()
                .then()
                .shimmer(duration: 1600.ms, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
