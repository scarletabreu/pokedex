import 'package:material_ui/material_ui.dart';

import '../../../../features/pokemon/domain/entities/pokemon_species_info.dart';
import 'empty_advanced_info.dart';

class SpeciesInfoPanel extends StatelessWidget {
  final PokemonSpeciesInfo? info;

  const SpeciesInfoPanel({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    if (info == null) {
      return const EmptyAdvancedInfo(
        message: 'Todavía no hay información de especie disponible.',
      );
    }

    final generation = info!.generationId == null
        ? 'No disponible'
        : 'Generación ${info!.generationId}';

    final gender = info!.isGenderless
        ? 'Sin género'
        : info!.femalePercentage == null
        ? 'No disponible'
        : '♀ ${info!.femalePercentage!.toStringAsFixed(1)}%'
              '   ♂ ${info!.malePercentage!.toStringAsFixed(1)}%';

    return Column(
      children: [
        _AdvancedInfoRow(
          icon: Icons.auto_awesome,
          label: 'GENERACIÓN',
          value: generation,
        ),
        _AdvancedInfoRow(
          icon: Icons.terrain,
          label: 'HÁBITAT',
          value: info!.habitatName ?? 'No disponible',
        ),
        _AdvancedInfoRow(
          icon: Icons.transgender,
          label: 'PROPORCIÓN DE GÉNERO',
          value: gender,
        ),
        _AdvancedInfoRow(
          icon: Icons.visibility_outlined,
          label: 'DIFERENCIAS VISUALES',
          value: info!.hasGenderDifferences == null
              ? 'No disponible'
              : info!.hasGenderDifferences!
              ? 'Sí'
              : 'No',
        ),
        _AdvancedInfoRow(
          icon: Icons.egg_outlined,
          label: 'GRUPOS HUEVO',
          value: info!.eggGroups.isEmpty
              ? 'No disponible'
              : info!.eggGroups.join(' · '),
        ),
        if (info!.isLegendary || info!.isMythical)
          _AdvancedInfoRow(
            icon: Icons.stars_outlined,
            label: 'CLASIFICACIÓN ESPECIAL',
            value: [
              if (info!.isLegendary) 'Legendario',
              if (info!.isMythical) 'Mítico',
            ].join(' · '),
          ),
      ],
    );
  }
}

class _AdvancedInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AdvancedInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2F3A36)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFFF7043), size: 16),
          const SizedBox(width: 10),
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFFEEF3F0),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
