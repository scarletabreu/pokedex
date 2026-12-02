
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/database_providers.dart';
import '../../../../core/database/app_database.dart';

enum PokemonSortOrder {
  numberAscending,
  numberDescending,
  nameAscending,
  nameDescending,
  stat,
}

enum PokemonStatSort {
  total,
  hp,
  attack,
  defense,
  specialAttack,
  specialDefense,
  speed,
}

enum PokemonFormFilter { all, base, variants }

class PokemonFiltersState {
  final String searchQuery;
  final Set<String> selectedTypes;
  final PokemonSortOrder sortOrder;
  final PokemonStatSort statSort;
  final bool statDescending;
  final int? generationId;
  final PokemonFormFilter formFilter;
  final bool favoritesOnly;

  const PokemonFiltersState({
    this.searchQuery = '',
    this.selectedTypes = const {},
    this.sortOrder = PokemonSortOrder.numberAscending,
    this.statSort = PokemonStatSort.total,
    this.statDescending = true,
    this.generationId,
    this.formFilter = PokemonFormFilter.all,
    this.favoritesOnly = false,
  });

  PokemonFiltersState copyWith({
    String? searchQuery,
    Set<String>? selectedTypes,
    PokemonSortOrder? sortOrder,
    PokemonStatSort? statSort,
    bool? statDescending,
    int? generationId,
    bool clearGeneration = false,
    PokemonFormFilter? formFilter,
    bool? favoritesOnly,
  }) {
    return PokemonFiltersState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      sortOrder: sortOrder ?? this.sortOrder,
      statSort: statSort ?? this.statSort,
      statDescending: statDescending ?? this.statDescending,
      generationId: clearGeneration
          ? null
          : generationId ?? this.generationId,
      formFilter: formFilter ?? this.formFilter,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    );
  }

  int get activeFilterCount =>
      selectedTypes.length +
          (sortOrder != PokemonSortOrder.numberAscending ? 1 : 0) +
          (generationId != null ? 1 : 0) +
          (formFilter != PokemonFormFilter.all ? 1 : 0) +
          (favoritesOnly ? 1 : 0);

  Map<String, dynamic> toJson() => {
    'selectedTypes': selectedTypes.toList(),
    'sortOrder': sortOrder.name,
    'statSort': statSort.name,
    'statDescending': statDescending,
    'generationId': generationId,
    'formFilter': formFilter.name,
    'favoritesOnly': favoritesOnly,
  };

  factory PokemonFiltersState.fromJson(Map<String, dynamic> json) {
    T enumValue<T extends Enum>(
        List<T> values,
        dynamic value,
        T fallback,
        ) {
      return values.firstWhere(
            (item) => item.name == value,
        orElse: () => fallback,
      );
    }

    return PokemonFiltersState(
      selectedTypes: Set<String>.unmodifiable(
        (json['selectedTypes'] as List? ?? const [])
            .whereType<String>(),
      ),
      sortOrder: enumValue(
        PokemonSortOrder.values,
        json['sortOrder'],
        PokemonSortOrder.numberAscending,
      ),
      statSort: enumValue(
        PokemonStatSort.values,
        json['statSort'],
        PokemonStatSort.total,
      ),
      statDescending: json['statDescending'] as bool? ?? true,
      generationId: json['generationId'] as int?,
      formFilter: enumValue(
        PokemonFormFilter.values,
        json['formFilter'],
        PokemonFormFilter.all,
      ),
      favoritesOnly: json['favoritesOnly'] as bool? ?? false,
    );
  }
}

class PokemonFiltersNotifier extends Notifier<PokemonFiltersState> {
  static const _preferenceKey = 'pokemon_filters';

  var _userChangedFilters = false;

  Future<void> _saveQueue = Future.value();

  @override
  PokemonFiltersState build() {
    final database = ref.watch(appDatabaseProvider);

    unawaited(_restore(database));

    return const PokemonFiltersState();
  }

  Future<void> _restore(AppDatabase database) async {
    try {
      final preference = await (database.select(
        database.userPreferences,
      )..where((row) => row.key.equals(_preferenceKey)))
          .getSingleOrNull();

      if (_userChangedFilters || preference == null) return;

      final decoded = jsonDecode(preference.value);

      if (decoded is Map<String, dynamic>) {
        state = PokemonFiltersState.fromJson(
          decoded,
        ).copyWith(
          searchQuery: state.searchQuery,
        );
      }
    } catch (_) {
      // Preferencias corruptas o incompatibles:
      // conservar los valores predeterminados.
    }
  }

  void _update(PokemonFiltersState next) {
    _userChangedFilters = true;
    state = next;
    _persist();
  }

  void _persist() {
    final database = ref.read(appDatabaseProvider);
    final value = jsonEncode(state.toJson());

    // Serializa escrituras para evitar que una escritura anterior
    // termine sobrescribiendo una preferencia más reciente.
    _saveQueue = _saveQueue
        .catchError((_) {})
        .then((_) async {
      await database
          .into(database.userPreferences)
          .insertOnConflictUpdate(
        UserPreferencesCompanion.insert(
          key: _preferenceKey,
          value: value,
        ),
      );
    });
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() => setSearchQuery('');

  void clearTypes() =>
      _update(state.copyWith(selectedTypes: {}));

  void setSortOrder(PokemonSortOrder order) =>
      _update(state.copyWith(sortOrder: order));

  void setStatSort(PokemonStatSort sort) =>
      _update(state.copyWith(statSort: sort));

  void setStatDescending(bool descending) =>
      _update(state.copyWith(statDescending: descending));

  void setGeneration(int? generationId) {
    _update(
      state.copyWith(
        generationId: generationId,
        clearGeneration: generationId == null,
      ),
    );
  }

  void setFormFilter(PokemonFormFilter filter) =>
      _update(state.copyWith(formFilter: filter));

  void setFavoritesOnly(bool value) =>
      _update(state.copyWith(favoritesOnly: value));

  void toggleType(String type) {
    final types = {...state.selectedTypes};

    if (!types.remove(type)) {
      types.add(type);
    }

    _update(
      state.copyWith(
        selectedTypes: Set.unmodifiable(types),
      ),
    );
  }

  void resetFilters() {
    _update(
      PokemonFiltersState(
        searchQuery: state.searchQuery,
      ),
    );
  }
}

final pokemonFiltersProvider =
NotifierProvider<PokemonFiltersNotifier, PokemonFiltersState>(
  PokemonFiltersNotifier.new,
);
