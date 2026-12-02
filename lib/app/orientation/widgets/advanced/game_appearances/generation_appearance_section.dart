import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/pokemon_type_style.dart';
import '../../../../../features/pokemon/domain/entities/pokemon_game_appearance.dart';
import '../../../../../features/pokemon/domain/entities/pokemon_game_sprite.dart';
import 'game_sprites_dialog.dart';

class GenerationAppearanceSection extends StatelessWidget {
  final String title;
  final List<PokemonGameAppearance> appearances;
  final List<PokemonGameSprite> sprites;
  final List<PokemonGameSprite> Function(
    PokemonGameAppearance,
    List<PokemonGameSprite>,
  )
  spriteMatcher;

  const GenerationAppearanceSection({
    super.key,
    required this.title,
    required this.appearances,
    required this.sprites,
    required this.spriteMatcher,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = [...appearances]
      ..sort((a, b) => a.versionName.compareTo(b.versionName));

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2723),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: const Color(0xFFFF7043).withValues(alpha: 0.08),
          highlightColor: Colors.transparent,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            leading: const Icon(
              Icons.videogame_asset,
              color: Color(0xFFFF7043),
              size: 19,
            ),
            title: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFEEF3F0),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            subtitle: Text(
              '${appearances.length} versiones registradas',
              style: const TextStyle(color: Colors.white54, fontSize: 9),
            ),
            iconColor: const Color(0xFFFF7043),
            collapsedIconColor: const Color(0xFFFF7043),
            children: [
              for (final appearance in sorted)
                _GameAppearanceRow(
                  appearance: appearance,
                  sprites: spriteMatcher(appearance, sprites),
                ),
              if (sprites.isNotEmpty) ...[
                const SizedBox(height: 8),
                _GenerationSpriteGallery(sprites: sprites),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GameAppearanceRow extends StatelessWidget {
  final PokemonGameAppearance appearance;
  final List<PokemonGameSprite> sprites;

  const _GameAppearanceRow({required this.appearance, required this.sprites});

  @override
  Widget build(BuildContext context) {
    final description = appearance.flavorTextEs?.trim().isNotEmpty == true
        ? appearance.flavorTextEs!.trim()
        : appearance.flavorTextEn?.trim().isNotEmpty == true
        ? appearance.flavorTextEn!.trim()
        : null;

    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFF2F3A36)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PokemonTypeStyle.capitalize(
                    appearance.versionName.replaceAll('-', ' '),
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (appearance.versionGroupName != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Grupo: ${appearance.versionGroupName!.replaceAll('-', ' ')}',
                    style: const TextStyle(
                      color: Color(0xFFEEF3F0),
                      fontSize: 9,
                    ),
                  ),
                ],
                if (appearance.regionName != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Región: ${PokemonTypeStyle.capitalize(appearance.regionName!)}',
                    style: const TextStyle(color: Colors.white60, fontSize: 9),
                  ),
                ],
                if (appearance.gameIndex != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Índice en el juego: ${appearance.gameIndex}',
                    style: const TextStyle(color: Colors.white54, fontSize: 9),
                  ),
                ],
                if (description != null) ...[
                  const SizedBox(height: 7),
                  Text(
                    description.replaceAll('\n', ' '),
                    style: const TextStyle(
                      color: Color(0xFFC9D1CD),
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          _SpritePokeballButton(
            gameName: appearance.versionName.replaceAll('-', ' '),
            enabled: sprites.isNotEmpty,
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => GameSpritesDialog(
                  title: appearance.versionName.replaceAll('-', ' '),
                  sprites: sprites,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SpritePokeballButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  final String gameName;

  const _SpritePokeballButton({
    required this.enabled,
    required this.onPressed,
    required this.gameName,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: enabled
          ? 'Mostrar sprites de $gameName'
          : 'Sprites de $gameName no disponibles',
      onPressed: enabled ? onPressed : null,
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
      ),
      icon: Container(
        width: 37,
        height: 37,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? const Color(0xFF5A211D) : const Color(0xFF2A332F),
          border: Border.all(
            color: enabled ? const Color(0xFFFF7043) : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Icon(
          Icons.catching_pokemon,
          color: enabled ? const Color(0xFFEEF3F0) : Colors.white24,
          size: 23,
        ),
      ),
    );
  }
}

class _GenerationSpriteGallery extends StatelessWidget {
  final List<PokemonGameSprite> sprites;

  const _GenerationSpriteGallery({required this.sprites});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFF18221F),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.photo_library_outlined,
            color: Color(0xFFFF7043),
            size: 15,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              '${sprites.length} conjuntos de sprites disponibles en esta generación',
              style: const TextStyle(color: Colors.white60, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}
