import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/pokedex_panel.dart';
import '../../domain/entities/pokemon_type.dart';
import '../providers/pokemon_filters_notifier.dart';
import '../providers/pokemon_providers.dart';

class PokemonFilterSheet extends ConsumerWidget {
  const PokemonFilterSheet({super.key});

  static const Map<PokemonSortOrder, String> _sortLabels = {
    PokemonSortOrder.numberAscending: 'Número: menor a mayor',
    PokemonSortOrder.numberDescending: 'Número: mayor a menor',
    PokemonSortOrder.nameAscending: 'Nombre: A - Z',
    PokemonSortOrder.nameDescending: 'Nombre: Z - A',
    PokemonSortOrder.stat: 'Estadísticas',
  };

  static const Map<PokemonStatSort, String> _statLabels = {
    PokemonStatSort.total: 'Estadísticas totales',
    PokemonStatSort.hp: 'PS (HP)',
    PokemonStatSort.attack: 'Ataque',
    PokemonStatSort.defense: 'Defensa',
    PokemonStatSort.specialAttack: 'Ataque especial',
    PokemonStatSort.specialDefense: 'Defensa especial',
    PokemonStatSort.speed: 'Velocidad',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final catalogAsync = ref.watch(pokemonCatalogProvider);

    final catalog = catalogAsync.asData?.value ?? [];

    final types =
        catalog
            .expand((pokemon) => pokemon.types)
            .map((type) => type.name.toLowerCase())
            .toSet()
            .toList()
          ..sort();

    types.addAll(filters.selectedTypes.where((type) => !types.contains(type)));
    types.sort(
      (a, b) =>
          (pokemonTypeNamesEs[a] ?? a).compareTo(pokemonTypeNamesEs[b] ?? b),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: PokedexPanel(
          title: 'Filtros y orden',
          icon: Icons.tune,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: notifier.resetFilters,
                  child: const Text('Restablecer'),
                ),
              ),

              Text(
                'Tipos (debe tener todos los seleccionados)',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  ChoiceChip(
                    label: const Text('Todos'),
                    selected: filters.selectedTypes.isEmpty,
                    onSelected: (_) => notifier.clearTypes(),
                  ),
                  ...types.map((type) {
                    return FilterChip(
                      label: Text(
                        pokemonTypeNamesEs[type] ?? _capitalize(type),
                      ),
                      selected: filters.selectedTypes.contains(type),
                      onSelected: (_) => notifier.toggleType(type),
                    );
                  }),
                ],
              ),

              if (catalogAsync.isLoading && catalog.isEmpty) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],

              const SizedBox(height: 28),

              Text(
                'Ordenar por',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              RadioGroup<PokemonSortOrder>(
                groupValue: filters.sortOrder,
                onChanged: (value) {
                  if (value != null) notifier.setSortOrder(value);
                },
                child: Column(
                  children: [
                    for (final order in PokemonSortOrder.values)
                      RadioListTile<PokemonSortOrder>(
                        value: order,
                        title: Text(_sortLabels[order]!),
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 48,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                isExpanded: true,
                isDense: false,
                itemHeight: null,
                initialValue: filters.generationId ?? 0,
                key: ValueKey(filters.generationId),
                decoration: const InputDecoration(labelText: 'Generación'),
                items: [
                  const DropdownMenuItem(
                    value: 0,
                    child: Text('Todas las generaciones'),
                  ),
                  for (var generation = 1; generation <= 9; generation++)
                    DropdownMenuItem(
                      value: generation,
                      child: Text('Generación ${_roman(generation)}'),
                    ),
                ],
                onChanged: (value) {
                  notifier.setGeneration(
                    value == null || value == 0 ? null : value,
                  );
                },
              ),

              if (filters.sortOrder == PokemonSortOrder.stat) ...[
                const SizedBox(height: 18),

                DropdownButtonFormField<PokemonStatSort>(
                  isExpanded: true,
                  isDense: false,
                  itemHeight: null,
                  initialValue: filters.statSort,
                  key: ValueKey(filters.statSort),
                  decoration: const InputDecoration(labelText: 'Estadística'),
                  items: [
                    for (final entry in _statLabels.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) notifier.setStatSort(value);
                  },
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mayor a menor'),
                  value: filters.statDescending,
                  onChanged: notifier.setStatDescending,
                ),
              ],

              const SizedBox(height: 12),
              DropdownButtonFormField<PokemonFormFilter>(
                isExpanded: true,
                isDense: false,
                itemHeight: null,
                initialValue: filters.formFilter,
                key: ValueKey(filters.formFilter),
                decoration: const InputDecoration(labelText: 'Formas'),
                items: const [
                  DropdownMenuItem(
                    value: PokemonFormFilter.all,
                    child: Text('Todas'),
                  ),
                  DropdownMenuItem(
                    value: PokemonFormFilter.base,
                    child: Text('Solo formas base'),
                  ),
                  DropdownMenuItem(
                    value: PokemonFormFilter.variants,
                    child: Text('Solo variantes'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) notifier.setFormFilter(value);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Solo favoritos'),
                value: filters.favoritesOnly,
                onChanged: notifier.setFavoritesOnly,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Listo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;

    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  static String _roman(int number) {
    const numerals = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX'];

    return numerals[number - 1];
  }
}
