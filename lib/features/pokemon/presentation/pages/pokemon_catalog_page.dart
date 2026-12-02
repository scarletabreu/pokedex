import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/startup/initial_catalog_sync_controller.dart';
import '../../../../app/startup/initial_sync_status.dart';

import 'package:flutter_animate/flutter_animate.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokeball_mark.dart';
import '../../../../core/widgets/pokedex_app_bar.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';
import '../../di/pokemon_dependencies.dart';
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
    final serviceOnline =
        ref.watch(serviceConnectionProvider).asData?.value ==
        ConnectionStatus.online;

    return PokedexScaffold(
      title: 'Pokédex',
      actions: [
        PokedexIconButton(
          icon: Icons.favorite,
          tooltip: 'Favoritos',
          onPressed: () => context.push('/favorites'),
        ),
        const SizedBox(width: 6),
        PokedexIconButton(
          icon: Icons.quiz,
          tooltip: 'Trivia',
          onPressed: () => context.push('/trivia'),
        ),
        const SizedBox(width: 6),
        PokedexIconButton(
          icon: Icons.settings,
          tooltip: 'Ajustes',
          onPressed: () => context.push('/settings'),
        ),
      ],
      body: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (syncStatus) {
              InitialSyncStatus.syncing => const LinearProgressIndicator(
                key: ValueKey('syncing'),
                minHeight: 4,
              ),
              InitialSyncStatus.failed => _SyncFailedBar(
                key: const ValueKey('failed'),
                onRetry: serviceOnline
                    ? () =>
                          ref.read(initialCatalogSyncProvider.notifier).retry()
                    : null,
              ),
              _ => const SizedBox.shrink(key: ValueKey('idle')),
            },
          ),
          const PokemonSearchBar(),
          const Expanded(child: PokemonCatalogGrid()),
        ],
      ),
    );
  }
}

class _SyncFailedBar extends StatelessWidget {
  final VoidCallback? onRetry;

  const _SyncFailedBar({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      color: colors.errorContainer,
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 18, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No se pudo actualizar el catálogo. '
              'Puedes seguir usando los datos locales.',
              style: TextStyle(color: colors.onErrorContainer, fontSize: 12),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    ).animate().fadeIn(duration: 250.ms).slideY(begin: -0.3);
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
          await ref.read(initialCatalogSyncProvider.notifier).retry();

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
                data: (status) => _CatalogEmptyState(connectionStatus: status),
              );
            },
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                (constraints.maxWidth /
                        MediaQuery.textScalerOf(context).scale(160))
                    .floor()
                    .clamp(1, 6);

            return GridView.builder(
              padding: const EdgeInsets.all(14),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.74,
              ),
              itemCount: pokemonList.length,
              itemBuilder: (context, index) {
                final pokemon = pokemonList[index];

                return PokemonCard(
                      pokemon: pokemon,
                      onTap: () {
                        context.pushNamed(
                          'pokemon-detail',
                          pathParameters: {'id': pokemon.id.toString()},
                        );
                      },
                    )
                    .animate(delay: ((index % 6) * 45).ms)
                    .fadeIn(duration: 320.ms)
                    .slideY(begin: 0.12, curve: Curves.easeOutCubic);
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
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;

    Widget block(double? w, double h, double r) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(r),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 180)
            .floor()
            .clamp(2, 6)
            .toInt();

        return GridView.builder(
          padding: const EdgeInsets.all(14),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: columns * 3,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.74,
          ),
          itemBuilder: (context, index) {
            return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: base, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      block(44, 12, 6),
                      const SizedBox(height: 10),
                      Expanded(child: block(double.infinity, 0, 14)),
                      const SizedBox(height: 10),
                      block(90, 14, 6),
                      const SizedBox(height: 8),
                      block(60, 18, 9),
                    ],
                  ),
                )
                .animate(onPlay: (c) => c.repeat(), delay: (index * 80).ms)
                .shimmer(duration: 1300.ms, color: Colors.white54);
          },
        );
      },
    );
  }
}

class _CatalogEmptyState extends StatelessWidget {
  final ConnectionStatus? connectionStatus;

  const _CatalogEmptyState({this.connectionStatus});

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
            Icon(icon, size: 64, color: colors.onSurfaceVariant)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(
                  begin: -4,
                  end: 4,
                  duration: 1200.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 12,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _CatalogErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PokeballMark(size: 64)
                .animate()
                .fadeIn(duration: 300.ms)
                .shake(hz: 3, duration: 700.ms),
            const SizedBox(height: 16),
            Text(
              'No se pudo cargar el catálogo',
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 12,
                height: 1.6,
              ),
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
            Icon(Icons.search_off, size: 64, color: colors.onSurfaceVariant)
                .animate()
                .fadeIn(duration: 300.ms)
                .scale(begin: const Offset(0.8, 0.8)),
            const SizedBox(height: 16),
            Text(
              'No se encontraron Pokémon',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 12,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Prueba con otro nombre, número o tipo de Pokémon.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
