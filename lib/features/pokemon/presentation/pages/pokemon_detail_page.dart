import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokeball_mark.dart';
import '../../../../core/widgets/pokedex_app_bar.dart';
import '../../../../core/widgets/pokemon_type_style.dart';

import '../../../../core/widgets/pokemon_image.dart';
import '../../di/pokemon_dependencies.dart';
import '../../domain/entities/pokemon.dart';
import '../providers/pokemon_providers.dart';
import '../widgets/pokemon_evolution_tree.dart';
import '../widgets/pokemon_moves_list.dart';
import '../widgets/pokemon_stats_chart.dart';
import '../widgets/pokemon_form_selector.dart';
import '../../../../core/connectivity/connection_status.dart';
import '../../../../core/di/core_providers.dart';

class PokemonDetailPage extends ConsumerStatefulWidget {
  final int pokemonId;

  const PokemonDetailPage({super.key, required this.pokemonId});

  @override
  ConsumerState<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends ConsumerState<PokemonDetailPage> {
  bool _refreshing = false;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refreshDetail);
  }

  Future<void> _refreshDetail() async {
    // Esperar a que el proveedor conozca el estado de conexión.
    try {
      await ref.read(connectionStatusProvider.future);
    } catch (_) {
      // Si no se puede determinar la conexión, usamos los datos locales.
      if (mounted) {
        setState(() {
          _refreshing = false;
          _refreshError = null;
        });
      }
      return;
    }

    if (!mounted) return;

    final connectionStatus =
        ref.read(connectionStatusProvider).asData?.value;

    // Sin conexión: no intentar actualizar mediante GraphQL.
    if (connectionStatus != ConnectionStatus.online) {
      setState(() {
        _refreshing = false;
        _refreshError = null;
      });
      return;
    }

    setState(() {
      _refreshing = true;
      _refreshError = null;
    });

    try {
      await ref.read(refreshPokemonDetailUseCaseProvider)(widget.pokemonId);
    } catch (error) {
      if (mounted) {
        final currentStatus =
            ref.read(connectionStatusProvider).asData?.value;

        setState(() {
          if (currentStatus == ConnectionStatus.offline) {
            _refreshError =
            'Se ha perdido la conexión. Se muestran los datos guardados.';
          } else {
            _refreshError =
            'No se pudo actualizar el detalle. Se muestran los datos guardados.';
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _refreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pokemonAsync = ref.watch(pokemonDetailProvider(widget.pokemonId));

    return Scaffold(
      appBar: const PokedexAppBar(title: 'Detalle'),
      body: pokemonAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _DetailErrorState(
          message: error.toString(),
          onRetry: _refreshDetail,
        ),
        data: (pokemon) {
          if (pokemon == null) {
            if (_refreshError != null) {
              return _DetailErrorState(
                message: _refreshError!,
                onRetry: _refreshDetail,
              );
            }

            return const Center(child: CircularProgressIndicator());
          }

          return _buildDetail(context, pokemon);
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, Pokemon pokemon) {
    return RefreshIndicator(
      onRefresh: _refreshDetail,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailHero(pokemon: pokemon),

          if (_refreshing)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            ),

          if (_refreshError != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.wifi_off),
                title: Text(_refreshError!),
                trailing: IconButton(
                  tooltip: 'Reintentar actualización',
                  icon: const Icon(Icons.refresh),
                  onPressed: _refreshDetail,
                ),
              ),
            ),

          const SizedBox(height: 20),

          _DetailSection(
            title: 'Información general',
            icon: Icons.info_outline,
            child: Row(
              children: [
                Expanded(
                  child: _InfoValue(
                    label: 'Altura',
                    value: pokemon.height == null
                        ? '—'
                        : '${pokemon.height! / 10} m',
                  ),
                ),
                Expanded(
                  child: _InfoValue(
                    label: 'Peso',
                    value: pokemon.weight == null
                        ? '—'
                        : '${pokemon.weight! / 10} kg',
                  ),
                ),
              ],
            ),
          ),

          _DetailSection(
            title: 'Estadísticas',
            icon: Icons.bar_chart,
            child: PokemonStatsChart(stats: pokemon.stats),
          ),

          _DetailSection(
            title: 'Habilidades',
            icon: Icons.auto_awesome,
            child: pokemon.abilities.isEmpty
                ? const Text('No hay habilidades disponibles.')
                : Column(
                    children: pokemon.abilities.map((ability) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_capitalize(ability.name)),
                        subtitle: ability.description == null
                            ? null
                            : Text(ability.description!),
                        trailing: ability.isHidden
                            ? const Chip(label: Text('Oculta'))
                            : null,
                      );
                    }).toList(),
                  ),
          ),

          _DetailSection(
            title: 'Movimientos',
            icon: Icons.flash_on,
            child: PokemonMovesList(moves: pokemon.moves),
          ),

          _DetailSection(
            title: 'Evoluciones',
            icon: Icons.account_tree_outlined,
            child: PokemonEvolutionTree(
              evolutions: pokemon.evolutions,
              currentPokemonName: pokemon.name,
              currentPokemonImageUrl: pokemon.imageUrl,
            ),
          ),

          _DetailSection(
            title: 'Formas alternativas',
            icon: Icons.auto_awesome,
            child: PokemonFormSelector(
              pokemon: pokemon,
              onPokemonSelected: (pokemonId) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PokemonDetailPage(pokemonId: pokemonId),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PokedexColors.ink, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: PokedexColors.red,
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              border: Border(
                bottom: BorderSide(color: PokedexColors.ink, width: 2.5),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.06, curve: Curves.easeOutCubic);
  }
}

class _DetailHero extends StatelessWidget {
  final Pokemon pokemon;

  const _DetailHero({required this.pokemon});

  @override
  Widget build(BuildContext context) {
    final primary = pokemon.types.isNotEmpty
        ? PokemonTypeStyle.colorOf(pokemon.types.first.name)
        : Colors.blueGrey;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PokedexColors.ink, width: 3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary.withValues(alpha: 0.45)],
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -40,
              top: -30,
              child: PokeballMark(
                size: 220,
                top: Colors.white.withValues(alpha: 0.18),
                bottom: Colors.white.withValues(alpha: 0.08),
                line: Colors.white.withValues(alpha: 0.22),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .rotate(duration: 18.seconds),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        '#${pokemon.id.toString().padLeft(3, '0')}',
                        style: const TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 11,
                          color: Colors.white,
                          shadows: [Shadow(color: Colors.black54, offset: Offset(2, 2))],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 210,
                    child: Hero(
                      tag: 'pokemon-${pokemon.id}',
                      child: PokemonImage(
                        imageUrl: pokemon.imageUrl,
                        width: double.infinity,
                        height: 210,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
                  const SizedBox(height: 10),
                  Text(
                    PokemonTypeStyle.capitalize(pokemon.name),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 16,
                      height: 1.4,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black87, offset: Offset(2, 2))],
                    ),
                  ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.3),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final type in pokemon.types) TypeChip(type: type.name),
                    ],
                  ).animate().fadeIn(delay: 300.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoValue extends StatelessWidget {
  final String label;
  final String value;

  const _InfoValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _DetailErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DetailErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            const Text(
              'No se pudo cargar el Pokémon',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
