import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/pokemon_type_style.dart';
import '../../../../../features/pokemon/domain/entities/pokemon_game_sprite.dart';

class GameSpritesDialog extends StatefulWidget {
  final String title;
  final List<PokemonGameSprite> sprites;

  const GameSpritesDialog({
    super.key,
    required this.title,
    required this.sprites,
  });

  @override
  State<GameSpritesDialog> createState() => _GameSpritesDialogState();
}

class _GameSpritesDialogState extends State<GameSpritesDialog> {
  bool _shiny = false;
  bool _back = false;

  String? _spriteUrl(PokemonGameSprite sprite) {
    if (_shiny && _back) return sprite.backShiny;
    if (_shiny) return sprite.frontShiny;
    if (_back) return sprite.backDefault;
    return sprite.frontDefault;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      backgroundColor: const Color(0xFF1B2723),
      title: Text(
        PokemonTypeStyle.capitalize(widget.title),
        style: const TextStyle(
          color: Color(0xFFEEF3F0),
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 430,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                _SpriteOption(
                  label: 'Normal',
                  selected: !_shiny,
                  onTap: () => setState(() => _shiny = false),
                ),
                _SpriteOption(
                  label: 'Shiny',
                  selected: _shiny,
                  onTap: () => setState(() => _shiny = true),
                ),
                _SpriteOption(
                  label: 'Frontal',
                  selected: !_back,
                  onTap: () => setState(() => _back = false),
                ),
                _SpriteOption(
                  label: 'Trasero',
                  selected: _back,
                  onTap: () => setState(() => _back = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final sprite in widget.sprites)
                  _GameSpriteTile(
                    name: sprite.gameName,
                    url: _spriteUrl(sprite),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cerrar',
            style: TextStyle(color: Color(0xFFFF7043)),
          ),
        ),
      ],
    );
  }
}

class _SpriteOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SpriteOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 10)),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFF5A211D),
      backgroundColor: const Color(0xFF222E2A),
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70),
      side: BorderSide(
        color: selected ? const Color(0xFFFF7043) : const Color(0xFF3E4A45),
      ),
    );
  }
}

class _GameSpriteTile extends StatelessWidget {
  final String name;
  final String? url;

  const _GameSpriteTile({required this.name, required this.url});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 105,
      child: Column(
        children: [
          Container(
            width: 94,
            height: 94,
            decoration: BoxDecoration(
              color: const Color(0xFF222E2A),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFF3E4A45)),
            ),
            child: url == null || url!.isEmpty
                ? const Icon(
                    Icons.hide_image_outlined,
                    color: Colors.white38,
                    size: 27,
                  )
                : Image.network(
                    url!,
                    fit: BoxFit.contain,
                    semanticLabel:
                        'Sprite de ${PokemonTypeStyle.capitalize(name.replaceAll('-', ' '))}',
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white38,
                    ),
                  ),
          ),
          const SizedBox(height: 5),
          Text(
            PokemonTypeStyle.capitalize(name.replaceAll('-', ' ')),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFEEF3F0), fontSize: 9),
          ),
        ],
      ),
    );
  }
}
