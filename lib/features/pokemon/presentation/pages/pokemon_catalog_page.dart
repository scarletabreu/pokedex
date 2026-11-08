import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/startup/initial_catalog_sync_controller.dart';
import '../../../../app/startup/initial_sync_status.dart';
import '../../../../core/widgets/connectivity_banner.dart';
import '../providers/pokemon_providers.dart';

import '../widgets/pokemon_card.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/connectivity/connection_status.dart';
import '../widgets/pokemon_search_bar.dart';

class PokemonCatalogPage extends ConsumerWidget {
  const PokemonCatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStatus = ref.watch(initialCatalogSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokedex'),
        actions: [
          IconButton(
            tooltip: 'Favoritos',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () => context.push('/favorites'),
          ),
          IconButton(
            tooltip: 'Trivia',
            icon: const Icon(Icons.quiz_outlined),
            onPressed: () => context.push('/trivia'),
          ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),

          if (syncStatus == InitialSyncStatus.syncing)
            const LinearProgressIndicator(),

          if (syncStatus == InitialSyncStatus.failed)
            MaterialBanner(
              content: const Text(
                'No se pudo actualizar el catálogo. '
                    'Puedes seguir usando los datos locales.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    ref.read(initialCatalogSyncProvider.notifier).retry();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),

          const PokemonSearchBar(),

          const Expanded(
            child: PokemonCatalogGrid(),
          ),
        ],
      ),
    );
  }
}


class PokemonCatalogGrid extends ConsumerWidget {
  const PokemonCatalogGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(sortedPokemonCatalogProvider);
    final localCatalogAsync = ref.watch(pokemonCatalogProvider);
    final connectionAsync = ref.watch(connectionStatusProvider);

    return catalogAsync.when(
      loading: () => const _CatalogLoadingState(),

      error: (error, stackTrace) => _CatalogErrorState(
        onRetry: () async {
          await ref
              .read(initialCatalogSyncProvider.notifier)
              .retry();

          ref.invalidate(pokemonCatalogProvider);
        },
      ),

      data: (pokemonList) {
        if (pokemonList.isEmpty) {
          return localCatalogAsync.when(
            loading: () => const _CatalogLoadingState(),
            error: (error, stackTrace) => _CatalogErrorState(
              onRetry: () {
                ref.invalidate(pokemonCatalogProvider);
              },
            ),
            data: (allPokemon) {
              if (allPokemon.isNotEmpty) {
                return const _CatalogNoResultsState();
              }

              return connectionAsync.when(
                loading: () => const _CatalogLoadingState(),
                error: (error, stackTrace) => _CatalogErrorState(
                  onRetry: () {
                    ref.invalidate(pokemonCatalogProvider);
                  },
                ),
                data: (status) => _CatalogEmptyState(
                  connectionStatus: status,
                ),
              );
            },
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemCount: pokemonList.length,
          itemBuilder: (context, index) {
            final pokemon = pokemonList[index];

            return PokemonCard(
              pokemon: pokemon,
              onTap: () {
                context.pushNamed(
                  'pokemon-detail',
                  pathParameters: {
                    'id': pokemon.id.toString(),
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}


class _CatalogLoadingState extends StatelessWidget {
  const _CatalogLoadingState();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 90,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CatalogEmptyState extends StatelessWidget {
  final ConnectionStatus? connectionStatus;

  const _CatalogEmptyState({
    this.connectionStatus,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final String title;
    final String message;
    final IconData icon;

    switch (connectionStatus) {
      case ConnectionStatus.offline:
        title = 'Sin conexión';
        message =
        'Conéctate a Internet por primera vez para descargar '
            'el catálogo de Pokémon.';
        icon = Icons.wifi_off;

      case ConnectionStatus.syncing:
        title = 'Preparando catálogo';
        message = 'Estamos descargando los datos de Pokémon.';
        icon = Icons.sync;

      case ConnectionStatus.serviceUnavailable:
        title = 'Servicio no disponible';
        message =
        'No podemos acceder al servicio en este momento. '
            'Inténtalo nuevamente más tarde.';
        icon = Icons.cloud_off;

      case ConnectionStatus.online:
      case null:
        title = 'Catálogo vacío';
        message = 'Todavía no hay Pokémon disponibles para mostrar.';
        icon = Icons.catching_pokemon;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _CatalogErrorState({
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 56,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            Text(
              'No se pudo cargar el catálogo',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Ocurrió un problema al consultar los datos guardados.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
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


class _CatalogNoResultsState extends StatelessWidget {
  const _CatalogNoResultsState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron Pokémon',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Prueba con otro nombre, número o tipo de Pokémon.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
