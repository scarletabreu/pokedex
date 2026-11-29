import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PokemonSortOrder {
  numberAscending,
  numberDescending,
  nameAscending,
  nameDescending,
}

enum PokemonFormFilter { all, base, variants }

class PokemonFiltersState {
  final String searchQuery;
  final Set<String> selectedTypes;
  final PokemonSortOrder sortOrder;
  final PokemonFormFilter formFilter;
  final bool favoritesOnly;

  const PokemonFiltersState({
    this.searchQuery = '',
    this.selectedTypes = const {},
    this.sortOrder = PokemonSortOrder.numberAscending,
    this.formFilter = PokemonFormFilter.all,
    this.favoritesOnly = false,
  });

  PokemonFiltersState copyWith({
    String? searchQuery,
    Set<String>? selectedTypes,
    PokemonSortOrder? sortOrder,
    PokemonFormFilter? formFilter,
    bool? favoritesOnly,
  }) => PokemonFiltersState(
    searchQuery: searchQuery ?? this.searchQuery,
    selectedTypes: selectedTypes ?? this.selectedTypes,
    sortOrder: sortOrder ?? this.sortOrder,
    formFilter: formFilter ?? this.formFilter,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
  );

  int get activeFilterCount =>
      selectedTypes.length +
      (sortOrder == PokemonSortOrder.numberAscending ? 0 : 1) +
      (formFilter == PokemonFormFilter.all ? 0 : 1) +
      (favoritesOnly ? 1 : 0);
}

class PokemonFiltersNotifier extends Notifier<PokemonFiltersState> {
  @override
  PokemonFiltersState build() => const PokemonFiltersState();

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);
  void clearSearch() => setSearchQuery('');
  void clearTypes() => state = state.copyWith(selectedTypes: {});
  void setSortOrder(PokemonSortOrder order) =>
      state = state.copyWith(sortOrder: order);
  void setFormFilter(PokemonFormFilter filter) =>
      state = state.copyWith(formFilter: filter);
  void setFavoritesOnly(bool value) =>
      state = state.copyWith(favoritesOnly: value);

  void toggleType(String type) {
    final types = {...state.selectedTypes};
    if (!types.remove(type)) types.add(type);
    state = state.copyWith(selectedTypes: Set.unmodifiable(types));
  }

  void resetFilters() =>
      state = PokemonFiltersState(searchQuery: state.searchQuery);
}

final pokemonFiltersProvider =
    NotifierProvider<PokemonFiltersNotifier, PokemonFiltersState>(
      PokemonFiltersNotifier.new,
    );
