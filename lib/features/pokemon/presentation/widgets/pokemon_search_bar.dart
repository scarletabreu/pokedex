
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pokemon_filters_notifier.dart';
import 'pokemon_filter_sheet.dart';

class PokemonSearchBar extends ConsumerStatefulWidget {
  const PokemonSearchBar({super.key});

  @override
  ConsumerState<PokemonSearchBar> createState() =>
      _PokemonSearchBarState();
}

class _PokemonSearchBarState
    extends ConsumerState<PokemonSearchBar> {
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

    ref.listen<PokemonFiltersState>(
      pokemonFiltersProvider,
          (previous, next) {
        if (_controller.text != next.searchQuery) {
          _controller.value = TextEditingValue(
            text: next.searchQuery,
            selection: TextSelection.collapsed(
              offset: next.searchQuery.length,
            ),
          );
        }
      },
    );

    final hasTypeFilter = filters.selectedType != null;
    final hasSortFilter =
        filters.sortOrder != PokemonSortOrder.numberAscending;

    final activeFilterCount =
        (hasTypeFilter ? 1 : 0) + (hasSortFilter ? 1 : 0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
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
                hintText: 'Buscar por nombre o número...',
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
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton.filledTonal(
                tooltip: 'Filtros y ordenamiento',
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
                    borderRadius: BorderRadius.circular(16),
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
    );
  }
}

