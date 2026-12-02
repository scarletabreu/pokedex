import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/connectivity_banner.dart';
import '../../features/pokemon/domain/entities/pokemon_game_appearance.dart';
import '../../features/pokemon/domain/entities/pokemon_species_info.dart';
import '../theme/app_theme.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/pokemon_image.dart';
import '../../core/widgets/pokemon_type_style.dart';
import '../../features/pokemon/domain/entities/pokemon.dart';
import '../../features/pokemon/presentation/providers/pokemon_providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../core/connectivity/connection_status.dart';
import '../../core/errors/exception_mapper.dart';
import '../../core/di/core_providers.dart';
import '../../features/pokemon/di/pokemon_dependencies.dart';
import '../../features/pokemon/domain/entities/pokemon_game_sprite.dart';

import '../../features/pokemon/domain/entities/pokemon_cry.dart';

/// Modo avanzado (landscape): carcasa roja de Pokédex (igual que vertical) y pantalla.
class LandscapePokedexScreen extends StatelessWidget {
  const LandscapePokedexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0E0E10),
      child: CustomPaint(
        painter: const _FramePainter(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 4, 30, 6),
            child: Column(
              children: [
                SizedBox(
                  height: 34,
                  child: Row(
                    children: [
                      const _Lights(),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: const ConnectivityBanner(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Expanded(child: _Screen()),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Lights extends StatelessWidget {
  const _Lights();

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

class _Screen extends StatelessWidget {
  const _Screen();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PokedexColors.ink, width: 4),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B2723), Color(0xFF15201C)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CustomPaint(
          painter: const _ScanlinePainter(),
          child: const _AdvancedExplorer(),
        ),
      ),
    );
  }
}

class _AdvancedExplorer extends ConsumerStatefulWidget {
  const _AdvancedExplorer();

  @override
  ConsumerState<_AdvancedExplorer> createState() => _AdvancedExplorerState();
}

class _AdvancedExplorerState extends ConsumerState<_AdvancedExplorer> {
  final TextEditingController _searchController = TextEditingController();

  final Set<int> _attemptedDetails = {};
  final Set<int> _scheduledDetails = {};
  final Set<int> _loadingDetails = {};
  final Map<int, String> _detailErrors = {};

  String _search = '';
  int? _selectedPokemonId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _hasCompleteDetails(Pokemon? pokemon) {
    if (pokemon == null) return false;

    return pokemon.height != null &&
        pokemon.weight != null &&
        pokemon.stats.length == 6 &&
        pokemon.forms.isNotEmpty;
  }

  void _scheduleDetails(Pokemon pokemon) {
    final id = pokemon.id;

    if (_hasCompleteDetails(pokemon) ||
        _attemptedDetails.contains(id) ||
        _scheduledDetails.contains(id)) {
      return;
    }

    _scheduledDetails.add(id);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduledDetails.remove(id);

      if (mounted) {
        _loadDetails(pokemon);
      }
    });
  }

  Future<void> _loadDetails(Pokemon pokemon) async {
    final id = pokemon.id;

    if (!mounted ||
        _hasCompleteDetails(pokemon) ||
        !_attemptedDetails.add(id)) {
      return;
    }

    setState(() {
      _loadingDetails.add(id);
      _detailErrors.remove(id);
    });

    try {
      final connection = await ref.read(serviceConnectionProvider.future);

      if (!mounted) return;

      if (connection != ConnectionStatus.online) {
        _detailErrors[id] =
        'Sin conexión. Se muestran los datos disponibles '
            'guardados localmente.';
        return;
      }

      // Comprobar nuevamente por si otro componente
      // descargó el detalle mientras tanto.
      final current = ref.read(pokemonDetailProvider(id)).asData?.value;

      if (_hasCompleteDetails(current)) return;

      await ref.read(refreshPokemonDetailUseCaseProvider)(id);
    } catch (error) {
      _detailErrors[id] =
          '${ExceptionMapper.map(error).message} '
          'Se conservan los datos locales.';
    } finally {
      _loadingDetails.remove(id);

      if (mounted) {
        setState(() {});
      }
    }
  }

  void _retryDetails(Pokemon pokemon) {
    _attemptedDetails.remove(pokemon.id);
    _detailErrors.remove(pokemon.id);
    _scheduleDetails(pokemon);
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(sortedPokemonCatalogProvider);

    // Si se recupera la conexión, intentar completar
    // el Pokémon que está seleccionado actualmente.
    ref.listen(serviceConnectionProvider, (previous, next) {
      if (next.asData?.value == ConnectionStatus.online &&
          previous?.asData?.value != ConnectionStatus.online) {
        final id = _selectedPokemonId;

        if (id != null) {
          final current = ref.read(pokemonDetailProvider(id)).asData?.value;

          if (current != null) {
            _attemptedDetails.remove(id);
            _scheduleDetails(current);
          }
        }
      }
    });

    return catalogAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF7043)),
      ),
      error: (error, stack) => Center(
        child: Text(
          'ERROR AL LEER EL CATÁLOGO\n$error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 11),
        ),
      ),
      data: (catalog) {
        if (catalog.isEmpty) {
          return const Center(
            child: Text(
              'NO HAY POKÉMON DISPONIBLES',
              style: TextStyle(color: Color(0xFFEEF3F0)),
            ),
          );
        }

        final filtered = catalog.where((pokemon) {
          final query = _search.trim().toLowerCase();

          if (query.isEmpty) return true;

          return pokemon.name.toLowerCase().contains(query) ||
              pokemon.id.toString().contains(query);
        }).toList();

        final selected = catalog.firstWhere(
              (pokemon) => pokemon.id == _selectedPokemonId,
          orElse: () => catalog.first,
        );

        // Observar primero la información local.
        final selectedDetailAsync = ref.watch(
          pokemonDetailProvider(selected.id),
        );

        // Solo después de obtener la respuesta local,
        // decidir si hace falta completar el detalle.
        final localDetail = selectedDetailAsync.asData?.value;

        if (localDetail != null) {
          _scheduleDetails(localDetail);
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final listWidth = (constraints.maxWidth * 0.27)
                .clamp(190.0, 285.0)
                .toDouble();

            return Row(
              children: [
                SizedBox(
                  width: listWidth,
                  child: _PokemonExplorerList(
                    pokemons: filtered,
                    selectedId: selected.id,
                    searchController: _searchController,
                    onSearch: (value) {
                      setState(() => _search = value);
                    },
                    onSelect: (pokemon) {
                      setState(() {
                        _selectedPokemonId = pokemon.id;
                      });
                    },
                  ),
                ),
                Container(width: 2, color: const Color(0xFF3E4A45)),
                Expanded(
                  child: _PokemonAdvancedDetail(
                    pokemon: localDetail ?? selected,
                    isRefreshing: _loadingDetails.contains(selected.id),
                    loadError: _detailErrors[selected.id],
                    onRetry: () {
                      _retryDetails(localDetail ?? selected);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PokemonExplorerList extends StatelessWidget {
  final List<Pokemon> pokemons;
  final int selectedId;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final ValueChanged<Pokemon> onSelect;

  const _PokemonExplorerList({
    required this.pokemons,
    required this.selectedId,
    required this.searchController,
    required this.onSearch,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141D1A).withValues(alpha: 0.92),
      child: Column(
        children: [
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              color: PokedexColors.red,
              border: Border(
                bottom: BorderSide(color: PokedexColors.ink, width: 2.5),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.list_alt, color: Colors.white, size: 17),
                SizedBox(width: 8),
                Text(
                  'POKÉMON',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: searchController,
                onChanged: onSearch,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Buscar...',
                  hintStyle: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 17,
                    color: Color(0xFFEEF3F0),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1B2723),
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: Color(0xFF3E4A45)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: Color(0xFF3E4A45)),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: pokemons.isEmpty
                ? const Center(
              child: Text(
                'Sin resultados',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            )
                : ListView.builder(
              itemCount: pokemons.length,
              itemBuilder: (context, index) {
                final pokemon = pokemons[index];
                final selected = pokemon.id == selectedId;

                return InkWell(
                  onTap: () => onSelect(pokemon),
                  child: Container(
                    height: 39,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF5A211D)
                          : Colors.transparent,
                      border: Border(
                        left: BorderSide(
                          color: selected
                              ? const Color(0xFFFF7043)
                              : Colors.transparent,
                          width: 3,
                        ),
                        bottom: BorderSide(
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 39,
                          child: Text(
                            '#${pokemon.id.toString().padLeft(3, '0')}',
                            style: TextStyle(
                              color: selected
                                  ? const Color(0xFFFF7043)
                                  : Colors.white54,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            PokemonTypeStyle.capitalize(pokemon.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.white70,
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.chevron_right,
                            color: Color(0xFFFF7043),
                            size: 17,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            height: 27,
            alignment: Alignment.center,
            color: const Color(0xFF222E2A),
            child: Text(
              '${pokemons.length} REGISTROS',
              style: const TextStyle(
                color: Color(0xFFEEF3F0),
                fontSize: 9,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PokemonAdvancedDetail extends ConsumerWidget {
  final Pokemon pokemon;
  final bool isRefreshing;
  final String? loadError;
  final VoidCallback onRetry;

  const _PokemonAdvancedDetail({
    required this.pokemon,
    required this.isRefreshing,
    required this.loadError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(pokemonDetailProvider(pokemon.id));

    final detail = detailAsync.asData?.value ?? pokemon;

    final primaryColor = detail.types.isNotEmpty
        ? PokemonTypeStyle.colorOf(detail.types.first.name)
        : const Color(0xFFFF7043);

    return Container(
      color: const Color(0xFF1B2723).withValues(alpha: 0.85),
      child: Column(
        children: [
          Container(
            height: 42,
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
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
                if (detailAsync.isLoading)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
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
                          imageUrl: detail.imageUrl ?? pokemon.imageUrl,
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
                              PokemonTypeStyle.capitalize(detail.name),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              detail.speciesName ?? 'Especie no disponible',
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
                                for (final type in detail.types)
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
                                      style: const TextStyle(
                                        color: Colors.white,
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
                                  value: detail.height == null
                                      ? '—'
                                      : '${(detail.height! / 10).toStringAsFixed(1)} m',
                                ),
                                _PhysicalValue(
                                  label: 'PESO',
                                  value: detail.weight == null
                                      ? '—'
                                      : '${(detail.weight! / 10).toStringAsFixed(1)} kg',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!_hasCompletePokemonDetails(detail))
                    _DetailAvailabilityBanner(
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
                  if (detail.stats.isEmpty)
                    const Text(
                      'Las estadísticas se cargarán al consultar el detalle.',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    )
                  else
                    ...detail.stats.map(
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

                  _SpeciesInfoPanel(info: detail.speciesInfo),

                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.straighten,
                    title: 'COMPARACIÓN DE TAMAÑO',
                  ),
                  const SizedBox(height: 12),
                  _PokemonSizeComparison(
                    height: detail.height,
                    imageUrl: detail.imageUrl ?? pokemon.imageUrl,
                  ),

                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.transgender,
                    title: 'DIFERENCIAS DE GÉNERO',
                  ),
                  const SizedBox(height: 12),
                  _GenderSpritesPanel(
                    hasDifferences: detail.speciesInfo?.hasGenderDifferences,
                    maleSprite: detail.imageUrl,
                    femaleSprite: detail.femaleFrontDefaultUrl,
                    maleShinySprite: detail.shinyUrl,
                    femaleShinySprite: detail.femaleFrontShinyUrl,
                  ),

                  const SizedBox(height: 22),
                  _SectionTitle(
                    icon: Icons.volume_up_outlined,
                    title: 'SONIDOS DEL POKÉMON',
                  ),
                  const SizedBox(height: 12),
                  _PokemonCryPlayer(cries: detail.cries),

                  const SizedBox(height: 22),

                  _SectionTitle(
                    icon: Icons.videogame_asset_outlined,
                    title: 'APARICIONES EN VIDEOJUEGOS',
                  ),

                  const SizedBox(height: 12),

                  _GameAppearancesPanel(
                    appearances: detail.gameAppearances,
                    sprites: detail.gameSprites,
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
                        value: '${detail.abilities.length}',
                      ),
                      _InfoBadge(
                        label: 'MOVIMIENTOS',
                        value:
                        '${detail.moves.map((item) => item.name).toSet().length}',
                      ),
                      _InfoBadge(
                        label: 'FORMAS',
                        value: '${detail.forms.length}',
                      ),
                      _InfoBadge(
                        label: 'EVOLUCIONES',
                        value: '${detail.evolutions.length}',
                      ),
                    ],
                  ),
                  if (detailAsync.hasError) ...[
                    const SizedBox(height: 12),
                    Text(
                      'No se pudo cargar toda la información: ${ExceptionMapper.map(detailAsync.error!).message}',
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
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFEEF3F0),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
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

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter old) => false;
}

/// Marco exterior: degradado naranja-rojizo, bordes biselados, esquinas
/// técnicas, remaches y circuitos.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final full = Offset.zero & size;

    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEF5350), PokedexColors.red, PokedexColors.redDark],
        ).createShader(full),
    );

    // Bordes: negro exterior + bisel claro + sombra interior.
    final outer = RRect.fromRectAndRadius(
      full.deflate(5),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xFF15161A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(full.deflate(11), const Radius.circular(14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFCDD2).withValues(alpha: 0.55),
    );

    // Esquinas técnicas en "L".
    final bracket = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.square
      ..color = const Color(0xFF15161A);
    const m = 16.0;
    const l = 30.0;
    for (final sx in [1.0, -1.0]) {
      for (final sy in [1.0, -1.0]) {
        final x = sx == 1 ? m : w - m;
        final y = sy == 1 ? m : h - m;
        canvas.drawPath(
          Path()
            ..moveTo(x + sx * l, y)
            ..lineTo(x, y)
            ..lineTo(x, y + sy * l),
          bracket,
        );
      }
    }

    // Circuitos finos arriba a la derecha y abajo a la izquierda.
    final circuit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF7F1414).withValues(alpha: 0.8);
    final node = Paint()..color = const Color(0xFF15161A);

    void trace(double x, double y, double dir) {
      final path = Path()
        ..moveTo(x, y)
        ..lineTo(x + dir * 40, y)
        ..lineTo(x + dir * 62, y + 16)
        ..lineTo(x + dir * 150, y + 16);
      canvas.drawPath(path, circuit);
      canvas.drawCircle(Offset(x + dir * 150, y + 16), 3.5, node);
      canvas.drawCircle(Offset(x, y), 3.5, node);
    }

    trace(w * 0.52, 18, 1);
    trace(w * 0.68, 18, 1);
    trace(w * 0.48, h - 42, -1);

    // Remaches.
    for (final o in [
      Offset(24, 24),
      Offset(w - 24, 24),
      Offset(24, h - 24),
      Offset(w - 24, h - 24),
    ]) {
      canvas.drawCircle(o, 5, node);
      canvas.drawCircle(
        o.translate(-1, -1),
        1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.6),
      );
    }

    // Rejilla de altavoz a la derecha.
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w - 66 - i * 9.0, h - 38, 4, math.min(24.0, h * 0.08)),
          const Radius.circular(2),
        ),
        node,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => false;
}

class _DetailAvailabilityBanner extends StatelessWidget {
  final bool isRefreshing;
  final String? error;
  final VoidCallback onRetry;

  const _DetailAvailabilityBanner({
    required this.isRefreshing,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final message = isRefreshing
        ? 'Consultando PokéAPI y guardando información local...'
        : error ??
        'Información parcial. Algunos datos todavía no '
            'están disponibles localmente.';

    return Container(
      margin: const EdgeInsets.only(bottom: 18, top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF3B3420),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFFFD54F)),
      ),
      child: Row(
        children: [
          if (isRefreshing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFFFD54F),
              ),
            )
          else
            const Icon(
              Icons.cloud_download_outlined,
              color: Color(0xFFFFD54F),
              size: 21,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
          if (!isRefreshing)
            IconButton(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: Color(0xFFFFD54F)),
            ),
        ],
      ),
    );
  }
}

bool _hasCompletePokemonDetails(Pokemon? pokemon) {
  return pokemon != null &&
      pokemon.height != null &&
      pokemon.weight != null &&
      pokemon.stats.length == 6 &&
      pokemon.forms.isNotEmpty;
}

class _SpeciesInfoPanel extends StatelessWidget {
  final PokemonSpeciesInfo? info;

  const _SpeciesInfoPanel({required this.info});

  @override
  Widget build(BuildContext context) {
    if (info == null) {
      return const _EmptyAdvancedInfo(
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


class _GameAppearancesPanel extends StatelessWidget {
  final List<PokemonGameAppearance> appearances;
  final List<PokemonGameSprite> sprites;

  const _GameAppearancesPanel({
    required this.appearances,
    required this.sprites,
  });

  String _normalize(String value) {
    return value.toLowerCase().replaceAll('_', '-').trim();
  }

  String _generationKey(PokemonGameAppearance appearance) {
    if (appearance.generationName != null &&
        appearance.generationName!.isNotEmpty) {
      return _normalize(appearance.generationName!);
    }

    if (appearance.generationId != null) {
      return 'generation-${_generationRoman(appearance.generationId!)}';
    }

    return 'unknown';
  }

  String _generationRoman(int number) {
    const values = {
      1: 'i',
      2: 'ii',
      3: 'iii',
      4: 'iv',
      5: 'v',
      6: 'vi',
      7: 'vii',
      8: 'viii',
      9: 'ix',
    };

    return values[number] ?? '$number';
  }

  String _generationLabel(String key, List<PokemonGameAppearance> items) {
    final name = items.first.generationName;

    if (name != null && name.isNotEmpty) {
      return PokemonTypeStyle.capitalize(
        name.replaceAll('-', ' ').replaceAll('_', ' '),
      );
    }

    final id = items.first.generationId;
    return id == null ? 'Generación no identificada' : 'Generación $id';
  }

  List<PokemonGameSprite> _spritesForGeneration(
      String key,
      List<PokemonGameSprite> allSprites,
      ) {
    return allSprites.where((sprite) {
      return _normalize(sprite.generationKey) == key ||
          _normalize(sprite.generationName) == key;
    }).toList();
  }

  List<PokemonGameSprite> _spritesForGame(
      PokemonGameAppearance appearance,
      List<PokemonGameSprite> generationSprites,
      ) {
    final version = _normalize(appearance.versionName);
    final group = appearance.versionGroupName == null
        ? ''
        : _normalize(appearance.versionGroupName!);

    final matching = generationSprites.where((sprite) {
      final key = _normalize(sprite.gameKey);
      final name = _normalize(sprite.gameName);

      return key == version ||
          name == version ||
          (group.isNotEmpty && (key == group || name == group));
    }).toList();

    return matching.isNotEmpty ? matching : generationSprites;
  }

  @override
  Widget build(BuildContext context) {
    if (appearances.isEmpty) {
      return const _EmptyAdvancedInfo(
        message: 'No hay apariciones en videojuegos guardadas.',
      );
    }

    final grouped = <String, List<PokemonGameAppearance>>{};

    for (final appearance in appearances) {
      grouped.putIfAbsent(_generationKey(appearance), () => []);
      grouped[_generationKey(appearance)]!.add(appearance);
    }

    final keys = grouped.keys.toList()
      ..sort((a, b) {
        final aId = grouped[a]!.first.generationId ?? 999;
        final bId = grouped[b]!.first.generationId ?? 999;
        return aId.compareTo(bId);
      });

    return Column(
      children: [
        for (final key in keys)
          _GenerationAppearanceSection(
            title: _generationLabel(key, grouped[key]!),
            appearances: grouped[key]!,
            sprites: _spritesForGeneration(key, sprites),
            spriteMatcher: _spritesForGame,
          ),
      ],
    );
  }
}

class _GenerationAppearanceSection extends StatelessWidget {
  final String title;
  final List<PokemonGameAppearance> appearances;
  final List<PokemonGameSprite> sprites;
  final List<PokemonGameSprite> Function(
      PokemonGameAppearance,
      List<PokemonGameSprite>,
      ) spriteMatcher;

  const _GenerationAppearanceSection({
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
    );
  }
}

class _GameAppearanceRow extends StatelessWidget {
  final PokemonGameAppearance appearance;
  final List<PokemonGameSprite> sprites;

  const _GameAppearanceRow({
    required this.appearance,
    required this.sprites,
  });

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
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 9,
                    ),
                  ),
                ],
                if (appearance.gameIndex != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Índice en el juego: ${appearance.gameIndex}',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 9,
                    ),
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
            enabled: sprites.isNotEmpty,
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => _GameSpritesDialog(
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

  const _SpritePokeballButton({
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 37,
        height: 37,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled
              ? const Color(0xFF5A211D)
              : const Color(0xFF2A332F),
          border: Border.all(
            color: enabled
                ? const Color(0xFFFF7043)
                : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Icon(
          Icons.catching_pokemon,
          color: enabled
              ? const Color(0xFFEEF3F0)
              : Colors.white24,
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
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameSpritesDialog extends StatefulWidget {
  final String title;
  final List<PokemonGameSprite> sprites;

  const _GameSpritesDialog({
    required this.title,
    required this.sprites,
  });

  @override
  State<_GameSpritesDialog> createState() => _GameSpritesDialogState();
}

class _GameSpritesDialogState extends State<_GameSpritesDialog> {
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
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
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
              ),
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
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.white70,
      ),
      side: BorderSide(
        color: selected
            ? const Color(0xFFFF7043)
            : const Color(0xFF3E4A45),
      ),
    );
  }
}

class _GameSpriteTile extends StatelessWidget {
  final String name;
  final String? url;

  const _GameSpriteTile({
    required this.name,
    required this.url,
  });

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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFEEF3F0),
              fontSize: 9,
            ),
          ),
        ],
      ),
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

class _EmptyAdvancedInfo extends StatelessWidget {
  final String message;

  const _EmptyAdvancedInfo({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white54, fontSize: 11),
      ),
    );
  }
}


class _PokemonSizeComparison extends StatefulWidget {
  final int? height;
  final String? imageUrl;

  const _PokemonSizeComparison({required this.height, this.imageUrl});

  @override
  State<_PokemonSizeComparison> createState() =>
      _PokemonSizeComparisonState();
}

class _PokemonSizeComparisonState extends State<_PokemonSizeComparison> {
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
          SizedBox(
            height: 170,
            child: Row(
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
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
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
                onPressed: _trainerHeight <= 1.30
                    ? null
                    : () => setState(() {
                  _trainerHeight =
                      (_trainerHeight - 0.05).clamp(1.30, 2.10);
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
                onPressed: _trainerHeight >= 2.10
                    ? null
                    : () => setState(() {
                  _trainerHeight =
                      (_trainerHeight + 0.05).clamp(1.30, 2.10);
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


class _GenderSpritesPanel extends StatefulWidget {
  final bool? hasDifferences;
  final String? maleSprite;
  final String? femaleSprite;
  final String? maleShinySprite;
  final String? femaleShinySprite;

  const _GenderSpritesPanel({
    required this.hasDifferences,
    required this.maleSprite,
    required this.femaleSprite,
    required this.maleShinySprite,
    required this.femaleShinySprite,
  });

  @override
  State<_GenderSpritesPanel> createState() => _GenderSpritesPanelState();
}

class _GenderSpritesPanelState extends State<_GenderSpritesPanel> {
  bool _shiny = false;

  @override
  Widget build(BuildContext context) {
    if (widget.hasDifferences == false) {
      return const _EmptyAdvancedInfo(
        message: 'Esta especie no presenta diferencias visuales conocidas entre géneros.',
      );
    }

    final male = _shiny
        ? widget.maleShinySprite
        : widget.maleSprite;
    final female = _shiny
        ? widget.femaleShinySprite
        : widget.femaleSprite;

    if (male == null && female == null) {
      return const _EmptyAdvancedInfo(
        message: 'No hay sprites de género disponibles para este Pokémon.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'VARIANTE DE SPRITE',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ChoiceChip(
                label: const Text('Normal', style: TextStyle(fontSize: 9)),
                selected: !_shiny,
                onSelected: (_) => setState(() => _shiny = false),
                selectedColor: const Color(0xFF5A211D),
                backgroundColor: const Color(0xFF1B2723),
                labelStyle: const TextStyle(color: Colors.white),
              ),
              const SizedBox(width: 5),
              ChoiceChip(
                label: const Text('Shiny', style: TextStyle(fontSize: 9)),
                selected: _shiny,
                onSelected: (_) => setState(() => _shiny = true),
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


class _PokemonCryPlayer extends StatefulWidget {
  final PokemonCry? cries;

  const _PokemonCryPlayer({required this.cries});

  @override
  State<_PokemonCryPlayer> createState() => _PokemonCryPlayerState();
}

class _PokemonCryPlayerState extends State<_PokemonCryPlayer> {
  late final AudioPlayer _player;
  String? _activeUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
  }

  Future<void> _play(String url) async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _activeUrl = url;
    });

    try {
      await _player.stop();
      await _player.play(UrlSource(url));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo reproducir el sonido.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _stop() async {
    await _player.stop();
    if (mounted) {
      setState(() => _activeUrl = null);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Widget _cryButton({
    required String label,
    required String? url,
    required IconData icon,
  }) {
    if (url == null || url.isEmpty) {
      return Expanded(
        child: _CryControl(
          label: label,
          icon: Icons.music_off,
          enabled: false,
          onPressed: () {},
        ),
      );
    }

    return Expanded(
      child: StreamBuilder<PlayerState>(
        stream: _player.onPlayerStateChanged,
        builder: (context, snapshot) {
          final playing =
              snapshot.data == PlayerState.playing && _activeUrl == url;

          return _CryControl(
            label: label,
            icon: playing ? Icons.stop : icon,
            enabled: !_loading,
            loading: _loading && _activeUrl == url,
            onPressed: () {
              if (playing) {
                _stop();
              } else {
                _play(url);
              }
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latest = widget.cries?.latestUrl;
    final legacy = widget.cries?.legacyUrl;

    if ((latest == null || latest.isEmpty) &&
        (legacy == null || legacy.isEmpty)) {
      return const _EmptyAdvancedInfo(
        message: 'No hay sonidos disponibles para este Pokémon.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _cryButton(
                label: 'LATEST',
                url: latest,
                icon: Icons.play_arrow,
              ),
              const SizedBox(width: 9),
              _cryButton(
                label: 'LEGACY',
                url: legacy,
                icon: Icons.play_arrow,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'LATEST: sonido actual · LEGACY: grabación clásica',
            style: TextStyle(color: Colors.white38, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _CryControl extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;

  const _CryControl({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: enabled
              ? const Color(0xFF5A211D)
              : const Color(0xFF1B2723),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF3E4A45)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFFFF7043),
                ),
              )
            else
              Icon(
                icon,
                size: 19,
                color: enabled
                    ? const Color(0xFFFF7043)
                    : Colors.white24,
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: enabled ? Colors.white : Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
