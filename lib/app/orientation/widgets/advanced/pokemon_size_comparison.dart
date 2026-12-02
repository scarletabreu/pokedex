import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/pokemon_image.dart';

class PokemonSizeComparison extends StatefulWidget {
  final int? height;
  final String? imageUrl;

  const PokemonSizeComparison({super.key, required this.height, this.imageUrl});

  @override
  State<PokemonSizeComparison> createState() => _PokemonSizeComparisonState();
}

class _PokemonSizeComparisonState extends State<PokemonSizeComparison> {
  double _trainerHeight = 1.70;

  @override
  Widget build(BuildContext context) {
    final pokemonHeight = widget.height == null ? null : widget.height! / 10;
    final maxHeight = math.max(_trainerHeight, pokemonHeight ?? 0.0);
    final scaleHeight = maxHeight <= 0 ? 1.0 : maxHeight * 1.15;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SizeFigure(
                label: 'ENTRENADOR',
                height: _trainerHeight,
                maxHeight: scaleHeight,
                icon: Icons.accessibility_new,
                color: const Color(0xFF64B5F6),
              ),
              if (pokemonHeight != null)
                _SizeFigure(
                  label: 'POKÉMON',
                  height: pokemonHeight,
                  maxHeight: scaleHeight,
                  icon: Icons.catching_pokemon,
                  imageUrl: widget.imageUrl,
                  color: const Color(0xFFFF7043),
                )
              else
                const Expanded(
                  child: Center(
                    child: Text(
                      'Altura no disponible',
                      style: TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(color: Color(0xFF3E4A45), height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Altura del entrenador',
                  style: TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ),
              Text(
                '${_trainerHeight.toStringAsFixed(2)} m',
                style: const TextStyle(
                  color: Color(0xFFEEF3F0),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Reducir altura del entrenador',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: _trainerHeight <= 1.30
                    ? null
                    : () => setState(() {
                        _trainerHeight = (_trainerHeight - 0.05).clamp(
                          1.30,
                          2.10,
                        );
                      }),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Color(0xFFFF7043),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${_trainerHeight.toStringAsFixed(2)} m',
                    style: const TextStyle(
                      color: Color(0xFFEEF3F0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Aumentar altura del entrenador',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: _trainerHeight >= 2.10
                    ? null
                    : () => setState(() {
                        _trainerHeight = (_trainerHeight + 0.05).clamp(
                          1.30,
                          2.10,
                        );
                      }),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFFFF7043),
                ),
              ),
            ],
          ),
          const Text(
            'La altura del entrenador es una referencia ajustable, no un dato oficial.',
            style: TextStyle(color: Colors.white38, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _SizeFigure extends StatelessWidget {
  final String label;
  final double height;
  final double maxHeight;
  final IconData icon;
  final String? imageUrl;
  final Color color;

  const _SizeFigure({
    required this.label,
    required this.height,
    required this.maxHeight,
    required this.icon,
    required this.color,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final figureHeight = (height / maxHeight * 135).clamp(12.0, 135.0);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 135,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: imageUrl == null || imageUrl!.trim().isEmpty
                  ? Icon(icon, size: figureHeight, color: color)
                  : PokemonImage(
                      imageUrl: imageUrl,
                      width: figureHeight,
                      height: figureHeight,
                      borderRadius: 0,
                    ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 8,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            '${height.toStringAsFixed(2)} m',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
