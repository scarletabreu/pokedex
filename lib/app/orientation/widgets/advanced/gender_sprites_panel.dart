import 'package:material_ui/material_ui.dart';

import 'empty_advanced_info.dart';

class GenderSpritesPanel extends StatefulWidget {
  final bool? hasDifferences;
  final String? maleSprite;
  final String? femaleSprite;
  final String? maleShinySprite;
  final String? femaleShinySprite;

  const GenderSpritesPanel({
    super.key,
    required this.hasDifferences,
    required this.maleSprite,
    required this.femaleSprite,
    required this.maleShinySprite,
    required this.femaleShinySprite,
  });

  @override
  State<GenderSpritesPanel> createState() => _GenderSpritesPanelState();
}

class _GenderSpritesPanelState extends State<GenderSpritesPanel> {
  bool _shiny = false;

  @override
  Widget build(BuildContext context) {
    if (widget.hasDifferences == false) {
      return const EmptyAdvancedInfo(
        message: 'Esta especie no presenta diferencias visuales conocidas entre géneros.',
      );
    }

    final hasNormal = widget.maleSprite != null || widget.femaleSprite != null;
    final hasShiny =
        widget.maleShinySprite != null || widget.femaleShinySprite != null;
    if (!hasNormal && !hasShiny) {
      return const EmptyAdvancedInfo(
        message: 'No hay sprites de género disponibles para este Pokémon.',
      );
    }

    final shiny = hasShiny && (_shiny || !hasNormal);
    final male = shiny ? widget.maleShinySprite : widget.maleSprite;
    final female = shiny ? widget.femaleShinySprite : widget.femaleSprite;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'VARIANTE DE SPRITE',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ChoiceChip(
                label: const Text('Normal', style: TextStyle(fontSize: 9)),
                selected: !shiny,
                onSelected: hasNormal
                    ? (_) => setState(() => _shiny = false)
                    : null,
                selectedColor: const Color(0xFF5A211D),
                backgroundColor: const Color(0xFF1B2723),
                labelStyle: const TextStyle(color: Colors.white),
              ),
              ChoiceChip(
                label: const Text('Shiny', style: TextStyle(fontSize: 9)),
                selected: shiny,
                onSelected: hasShiny
                    ? (_) => setState(() => _shiny = true)
                    : null,
                selectedColor: const Color(0xFF5A211D),
                backgroundColor: const Color(0xFF1B2723),
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _GenderSprite(
                  label: 'MASCULINO',
                  url: male,
                  color: const Color(0xFF64B5F6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GenderSprite(
                  label: 'FEMENINO',
                  url: female,
                  color: const Color(0xFFF48FB1),
                ),
              ),
            ],
          ),
          if (widget.hasDifferences == null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'La existencia de diferencias visuales no está confirmada por los datos de especie.',
                style: TextStyle(color: Colors.white38, fontSize: 9),
              ),
            ),
        ],
      ),
    );
  }
}

class _GenderSprite extends StatelessWidget {
  final String label;
  final String? url;
  final Color color;

  const _GenderSprite({
    required this.label,
    required this.url,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 112,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF1B2723),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: url == null || url!.isEmpty
              ? const Center(
                  child: Text(
                    'No disponible',
                    style: TextStyle(color: Colors.white38, fontSize: 9),
                  ),
                )
              : Image.network(
                  url!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white38,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
