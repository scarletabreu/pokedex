
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_stat.dart';

class PokemonStatsChart extends StatelessWidget {
  final List<PokemonStat> stats;

  const PokemonStatsChart({
    super.key,
    required this.stats,
  });

  static const int _maxStatValue = 255;

  String _statName(String name) {
    switch (name.toLowerCase()) {
      case 'hp':
        return 'PS';
      case 'attack':
        return 'Ataque';
      case 'defense':
        return 'Defensa';
      case 'special-attack':
        return 'At. Especial';
      case 'special-defense':
        return 'Def. Especial';
      case 'speed':
        return 'Velocidad';
      default:
        return name;
    }
  }

  Color _statColor(String name) {
    switch (name.toLowerCase()) {
      case 'hp':
        return Colors.green;
      case 'attack':
        return Colors.red;
      case 'defense':
        return Colors.orange;
      case 'special-attack':
        return Colors.blue;
      case 'special-defense':
        return Colors.purple;
      case 'speed':
        return Colors.pink;
      default:
        return Colors.blueGrey;
    }
  }

  Widget _buildStat(PokemonStat stat) {
    final color = _statColor(stat.name);

    final progress = (stat.baseValue / _maxStatValue)
        .clamp(0.0, 1.0)
        .toDouble();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              _statName(stat.name),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: color.withValues(alpha:0.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 30,
            child: Text(
              stat.baseValue.toString(),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) {
      return const Text('No hay estadísticas disponibles.');
    }

    final total = stats.fold<int>(
      0,
          (sum, stat) => sum + stat.baseValue,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...stats.map(_buildStat),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total de estadísticas',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              total.toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

