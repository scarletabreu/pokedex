
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pokemon_filters_notifier.dart';
import '../providers/pokemon_providers.dart';

class PokemonFilterSheet extends ConsumerWidget {
  const PokemonFilterSheet({super.key});

  static const Map<PokemonSortOrder, String> _sortLabels = {
    PokemonSortOrder.numberAscending: 'Número: menor a mayor',
    PokemonSortOrder.numberDescending: 'Número: mayor a menor',
    PokemonSortOrder.nameAscending: 'Nombre: A - Z',
    PokemonSortOrder.nameDescending: 'Nombre: Z - A',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(pokemonFiltersProvider);
    final notifier = ref.read(pokemonFiltersProvider.notifier);
    final catalogAsync = ref.watch(pokemonCatalogProvider);

    final catalog = catalogAsync.asData?.value ?? [];

    final types = catalog
        .expand((pokemon) => pokemon.types)
        .map((type) => type.name.toLowerCase())
        .toSet()
        .toList()
      ..sort();

    if (filters.selectedType != null &&
        !types.contains(filters.selectedType!.toLowerCase())) {
      types.add(filters.selectedType!.toLowerCase());
      types.sort();
    }

    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filtros y ordenamiento',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: notifier.resetFilters,
                  child: const Text('Restablecer'),
                ),
              ],
            ),
            const SizedBox(height: 22),

            Text(
              'Filtrar por tipo',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: filters.selectedType == null,
                  onSelected: (_) => notifier.clearType(),
                ),
                ...types.map((type) {
                  final selected =
                      filters.selectedType?.toLowerCase() == type;

                  return ChoiceChip(
                    label: Text(_capitalize(type)),
                    selected: selected,
                    onSelected: (_) {
                      notifier.setSelectedType(
                        selected ? null : type,
                      );
                    },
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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            ...PokemonSortOrder.values.map((order) {
              return RadioListTile<PokemonSortOrder>(
                value: order,
                groupValue: filters.sortOrder,
                onChanged: (value) {
                  if (value != null) {
                    notifier.setSortOrder(value);
                  }
                },
                title: Text(_sortLabels[order]!),
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: colors.primary,
              );
            }),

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
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;

    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}

