import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/pokemon_image.dart';
import '../../../../core/widgets/pokemon_type_style.dart';
import '../../../../features/pokemon/domain/entities/pokemon.dart';
import '../../../theme/app_theme.dart';
import 'detail_availability_banner.dart';
import 'game_appearances/game_appearances_panel.dart';
import 'gender_sprites_panel.dart';
import 'pokemon_cry_player.dart';
import 'pokemon_size_comparison.dart';
import 'species_info_panel.dart';

class PokemonAdvancedDetail extends StatelessWidget {
  final Pokemon pokemon;
  final bool hasCompleteDetails;
  final bool isLoading;
  final String? readError;
  final bool isRefreshing;
  final String? loadError;
  final VoidCallback onRetry;

  const PokemonAdvancedDetail({
    super.key,
    required this.pokemon,
    required this.hasCompleteDetails,
    required this.isLoading,
    required this.readError,
    required this.isRefreshing,
    required this.loadError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = pokemon.types.isNotEmpty
        ? PokemonTypeStyle.colorOf(pokemon.types.first.name)
        : const Color(0xFFFF7043);

    return Container(
      color: const Color(0xFF1B2723).withValues(alpha: 0.85),
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: const BoxDecoration(
              color: PokedexColors.red,
              border: Border(
                bottom: BorderSide(color: PokedexColors.ink, width: 2.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.catching_pokemon,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'REGISTRO #${pokemon.id.toString().padLeft(3, '0')}',
                    semanticsLabel: 'Registro número ${pokemon.id}',
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
                if (isLoading)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Cargando registro',
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 150,
                        height: 150,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF222E2A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: primaryColor.withValues(alpha: 0.6),
                            width: 2,
                          ),
                        ),
                        child: PokemonImage(
                          imageUrl: pokemon.imageUrl,
                          width: 134,
                          height: 134,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              PokemonTypeStyle.capitalize(
                                pokemon.name.replaceAll('-', ' '),
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              pokemon.speciesName ?? 'Especie no disponible',
                              style: const TextStyle(
                                color: Color(0xFFEEF3F0),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final type in pokemon.types)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: PokemonTypeStyle.colorOf(
                                        type.name,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      PokemonTypeStyle.capitalize(type.name),
                                      style: TextStyle(
                                        color: PokemonTypeStyle.onColor(
                                          PokemonTypeStyle.colorOf(type.name),
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 18,
                              runSpacing: 8,
                              children: [
                                _PhysicalValue(
                                  label: 'ALTURA',
                                  value: pokemon.height == null
                                      ? '—'
                                      : '${(pokemon.height! / 10).toStringAsFixed(1)} m',
                                ),
                                _PhysicalValue(
                                  label: 'PESO',
                                  value: pokemon.weight == null
                                      ? '—'
                                      : '${(pokemon.weight! / 10).toStringAsFixed(1)} kg',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!hasCompleteDetails)
                    DetailAvailabilityBanner(
                      isRefreshing: isRefreshing,
                      error: loadError,
                      onRetry: onRetry,
                    ),
                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.analytics_outlined,
                    title: 'ESTADÍSTICAS BASE',
                  ),
                  const SizedBox(height: 12),
                  if (pokemon.stats.isEmpty)
                    const Text(
                      'Las estadísticas se cargarán al consultar el detalle.',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    )
                  else
                    ...pokemon.stats.map(
                      (stat) =>
                          _StatBar(name: stat.name, value: stat.baseValue),
                    ),
                  const SizedBox(height: 20),
                  const SizedBox(height: 22),

                  _SectionTitle(
                    icon: Icons.public,
                    title: 'CLASIFICACIÓN Y ORIGEN',
                  ),

                  const SizedBox(height: 12),

                  SpeciesInfoPanel(info: pokemon.speciesInfo),

                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.straighten,
                    title: 'COMPARACIÓN DE TAMAÑO',
                  ),
                  const SizedBox(height: 12),
                  PokemonSizeComparison(
                    height: pokemon.height,
                    imageUrl: pokemon.imageUrl,
                  ),

                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.transgender,
                    title: 'DIFERENCIAS DE GÉNERO',
                  ),
                  const SizedBox(height: 12),
                  GenderSpritesPanel(
                    hasDifferences: pokemon.speciesInfo?.hasGenderDifferences,
                    maleSprite: pokemon.imageUrl,
                    femaleSprite: pokemon.femaleFrontDefaultUrl,
                    maleShinySprite: pokemon.shinyUrl,
                    femaleShinySprite: pokemon.femaleFrontShinyUrl,
                  ),

                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.volume_up_outlined,
                    title: 'SONIDOS DEL POKÉMON',
                  ),
                  const SizedBox(height: 12),
                  PokemonCryPlayer(
                    pokemonName: PokemonTypeStyle.capitalize(
                      pokemon.name.replaceAll('-', ' '),
                    ),
                    cries: pokemon.cries,
                  ),

                  const SizedBox(height: 22),

                  _SectionTitle(
                    icon: Icons.videogame_asset_outlined,
                    title: 'APARICIONES EN VIDEOJUEGOS',
                  ),

                  const SizedBox(height: 12),

                  GameAppearancesPanel(
                    appearances: pokemon.gameAppearances,
                    sprites: pokemon.gameSprites,
                  ),
                  _SectionTitle(
                    icon: Icons.account_tree_outlined,
                    title: 'DATOS DE REGISTRO',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoBadge(
                        label: 'HABILIDADES',
                        value: '${pokemon.abilities.length}',
                      ),
                      _InfoBadge(
                        label: 'MOVIMIENTOS',
                        value:
                            '${pokemon.moves.map((item) => item.name).toSet().length}',
                      ),
                      _InfoBadge(
                        label: 'FORMAS',
                        value: '${pokemon.forms.length}',
                      ),
                      _InfoBadge(
                        label: 'EVOLUCIONES',
                        value: '${pokemon.evolutions.length}',
                      ),
                    ],
                  ),
                  if (readError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'No se pudo cargar toda la información: $readError',
                      style: const TextStyle(
                        color: Color(0xFFFFAB91),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhysicalValue extends StatelessWidget {
  final String label;
  final String value;

  const _PhysicalValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 9,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFEEF3F0),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFFF7043), size: 17),
        const SizedBox(width: 8),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFFEEF3F0),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  final String name;
  final int value;

  const _StatBar({required this.name, required this.value});

  @override
  Widget build(BuildContext context) {
    const labels = {
      'hp': 'PS',
      'attack': 'Ataque',
      'defense': 'Defensa',
      'special-attack': 'At. especial',
      'special-defense': 'Def. especial',
      'speed': 'Velocidad',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              labels[name] ?? name,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: (value / 255).clamp(0.0, 1.0),
                minHeight: 9,
                backgroundColor: const Color(0xFF33403B),
                color: const Color(0xFFFF7043),
              ),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final String value;

  const _InfoBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 8,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFEEF3F0),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
