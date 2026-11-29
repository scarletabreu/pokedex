import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokeball_mark.dart';
import '../../../../core/widgets/pokemon_image.dart';
import '../../../../core/widgets/pokemon_type_style.dart';
import '../../domain/entities/pokemon.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';

class PokemonCard extends StatelessWidget {
  final Pokemon pokemon;
  final VoidCallback? onTap;

  const PokemonCard({super.key, required this.pokemon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final primary = pokemon.types.isNotEmpty
        ? PokemonTypeStyle.colorOf(pokemon.types.first.name)
        : Colors.blueGrey;

    final number = '#${pokemon.id.toString().padLeft(3, '0')}';

    return _Pressable(
      onTap: onTap,
      semanticsLabel:
          '${PokemonTypeStyle.capitalize(pokemon.name)}, número ${pokemon.id}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: PokedexColors.ink, width: 2.5),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primary.withValues(alpha: dark ? 0.45 : 0.55),
              scheme.surface,
            ],
            stops: const [0, 0.65],
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            children: [
              Positioned(
                right: -22,
                bottom: 34,
                child: PokeballMark(
                  size: 120,
                  top: primary.withValues(alpha: 0.22),
                  bottom: primary.withValues(alpha: 0.10),
                  line: primary.withValues(alpha: 0.28),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 9,
                        color: dark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Center(
                        child: Hero(
                          tag: 'pokemon-${pokemon.id}',
                          child: PokemonImage(
                            imageUrl: pokemon.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      PokemonTypeStyle.capitalize(pokemon.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: pokemon.types.isEmpty
                          ? const [
                              TypeChip(
                                type: 'unknown',
                                label: 'Sin tipos',
                                fontSize: 9,
                              ),
                            ]
                          : [
                              for (final type in pokemon.types)
                                TypeChip(type: type.name, fontSize: 9),
                            ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 3,
                right: 3,
                child: FavoriteButton(pokemonId: pokemon.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Efecto de "presionar" (escala) sin depender de ripples.
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String semanticsLabel;

  const _Pressable({
    required this.child,
    required this.onTap,
    required this.semanticsLabel,
  });

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
