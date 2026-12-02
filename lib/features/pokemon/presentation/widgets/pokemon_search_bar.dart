import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/pokemon_type.dart';
import '../providers/pokemon_filters_notifier.dart';
import '../providers/pokemon_providers.dart';
import 'pokemon_filter_sheet.dart';

class PokemonSearchBar extends ConsumerStatefulWidget {
  const PokemonSearchBar({super.key});

  @override
  ConsumerState<PokemonSearchBar> createState() => _PokemonSearchBarState();
}

class _PokemonSearchBarState extends ConsumerState<PokemonSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: ref.read(pokemonFiltersProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(pokemonFiltersProvider);

    ref.listen<PokemonFiltersState>(pokemonFiltersProvider, (previous, next) {
      if (_controller.text != next.searchQuery) {
        _controller.value = TextEditingValue(
          text: next.searchQuery,
          selection: TextSelection.collapsed(offset: next.searchQuery.length),
        );
      }
    });

    final activeFilterCount = filters.activeFilterCount;
    final resultCount = ref
        .watch(filteredPokemonCatalogProvider)
        .asData
        ?.value
        .length;
    final notifier = ref.read(pokemonFiltersProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: (value) {
                    ref
                        .read(pokemonFiltersProvider.notifier)
                        .setSearchQuery(value);
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: 'Buscar Pokémon',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: filters.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Limpiar búsqueda',
                            onPressed: () {
                              _controller.clear();
                              ref
                                  .read(pokemonFiltersProvider.notifier)
                                  .clearSearch();
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF15161A),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 3,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton.filled(
                    tooltip: activeFilterCount == 0
                        ? 'Filtros y ordenamiento'
                        : 'Filtros y ordenamiento, $activeFilterCount activos',
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        showDragHandle: true,
                        builder: (_) => const PokemonFilterSheet(),
                      );
                    },
                    icon: const Icon(Icons.tune),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(
                          color: Color(0xFF15161A),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  if (activeFilterCount > 0)
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$activeFilterCount',
                          semanticsLabel: '',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (activeFilterCount > 0)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Wrap(
                spacing: 6,
                children: [
                  for (final type in filters.selectedTypes)
                    _ActiveFilterChip(
                      label: pokemonTypeNamesEs[type] ?? type,
                      onRemove: () => notifier.toggleType(type),
                    ),
                  if (filters.favoritesOnly)
                    _ActiveFilterChip(
                      label: 'Favoritos',
                      onRemove: () => notifier.setFavoritesOnly(false),
                    ),
                  if (filters.formFilter != PokemonFormFilter.all)
                    _ActiveFilterChip(
                      label: filters.formFilter == PokemonFormFilter.base
                          ? 'Formas base'
                          : 'Variantes',
                      onRemove: () =>
                          notifier.setFormFilter(PokemonFormFilter.all),
                    ),
                  if (filters.sortOrder != PokemonSortOrder.numberAscending)
                    _ActiveFilterChip(
                      label: 'Orden personalizado',
                      onRemove: () => notifier.setSortOrder(
                        PokemonSortOrder.numberAscending,
                      ),
                    ),
                  if (filters.generationId != null)
                    _ActiveFilterChip(
                      label: 'Generación ${filters.generationId}',
                      onRemove: () => notifier.setGeneration(null),
                    ),
                  if (filters.sortOrder == PokemonSortOrder.stat)
                    _ActiveFilterChip(
                      label: _statSortLabel(filters.statSort),
                      onRemove: () => notifier.setSortOrder(
                        PokemonSortOrder.numberAscending,
                      ),
                    ),
                ],
              ),
            ),
          if (resultCount != null &&
              (activeFilterCount > 0 || filters.searchQuery.trim().isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                resultCount == 1 ? '1 resultado' : '$resultCount resultados',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  String _statSortLabel(PokemonStatSort sort) {
    return switch (sort) {
      PokemonStatSort.total => 'Total',
      PokemonStatSort.hp => 'HP',
      PokemonStatSort.attack => 'Ataque',
      PokemonStatSort.defense => 'Defensa',
      PokemonStatSort.specialAttack => 'At. Esp.',
      PokemonStatSort.specialDefense => 'Def. Esp.',
      PokemonStatSort.speed => 'Velocidad',
    };
  }
}

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveFilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 6),
          const Icon(Icons.close, size: 18),
        ],
      ),
      tooltip: 'Quitar filtro $label',
      onPressed: onRemove,
    );
  }
}
