import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      appBar: AppBar(title: const Text('Pokémon Detail')),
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
    final colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _refreshDetail,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text(
              '#${pokemon.id.toString().padLeft(3, '0')}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _capitalize(pokemon.name),
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: PokemonImage(
              imageUrl: pokemon.imageUrl,
              width: double.infinity,
              height: 220,
            ),
          ),
          const SizedBox(height: 16),

          if (pokemon.types.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: pokemon.types.map((type) {
                return Chip(label: Text(_capitalize(type.name)));
              }).toList(),
            ),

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
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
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
