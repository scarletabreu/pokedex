import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/connectivity/connection_status.dart';
import '../../../../core/di/core_providers.dart';
import '../../../../core/errors/exception_mapper.dart';
import '../../../../features/pokemon/di/pokemon_dependencies.dart';
import '../../../../features/pokemon/domain/entities/pokemon.dart';
import '../../../../features/pokemon/presentation/providers/pokemon_providers.dart';
import 'pokemon_advanced_detail.dart';
import 'pokemon_explorer_list.dart';

class PokemonExplorer extends ConsumerStatefulWidget {
  const PokemonExplorer({super.key});

  @override
  ConsumerState<PokemonExplorer> createState() => _AdvancedExplorerState();
}

class _AdvancedExplorerState extends ConsumerState<PokemonExplorer> {
  final TextEditingController _searchController = TextEditingController();

  final Set<int> _attemptedDetails = {};
  final Set<int> _scheduledDetails = {};
  final Set<int> _loadingDetails = {};
  final Map<int, String> _detailErrors = {};

  String _search = '';
  int? _selectedPokemonId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _hasCompleteDetails(Pokemon? pokemon) {
    if (pokemon == null) return false;

    return pokemon.height != null &&
        pokemon.weight != null &&
        pokemon.stats.length == 6 &&
        pokemon.forms.isNotEmpty;
  }

  void _scheduleDetails(Pokemon pokemon) {
    final id = pokemon.id;

    if (_hasCompleteDetails(pokemon) ||
        _attemptedDetails.contains(id) ||
        _scheduledDetails.contains(id)) {
      return;
    }

    _scheduledDetails.add(id);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduledDetails.remove(id);

      if (mounted) {
        _loadDetails(pokemon);
      }
    });
  }

  Future<void> _loadDetails(Pokemon pokemon) async {
    final id = pokemon.id;

    if (!mounted ||
        _hasCompleteDetails(pokemon) ||
        !_attemptedDetails.add(id)) {
      return;
    }

    setState(() {
      _loadingDetails.add(id);
      _detailErrors.remove(id);
    });

    try {
      final connection = await ref.read(serviceConnectionProvider.future);

      if (!mounted) return;

      if (connection != ConnectionStatus.online) {
        _detailErrors[id] =
            'Sin conexión. Se muestran los datos disponibles '
            'guardados localmente.';
        return;
      }

      // Comprobar nuevamente por si otro componente
      // descargó el detalle mientras tanto.
      final current = ref.read(pokemonDetailProvider(id)).asData?.value;

      if (_hasCompleteDetails(current)) return;

      await ref.read(refreshPokemonDetailUseCaseProvider)(id);
    } catch (error) {
      _detailErrors[id] =
          '${ExceptionMapper.map(error).message} '
          'Se conservan los datos locales.';
    } finally {
      _loadingDetails.remove(id);

      if (mounted) {
        setState(() {});
      }
    }
  }

  void _retryDetails(Pokemon pokemon) {
    _attemptedDetails.remove(pokemon.id);
    _detailErrors.remove(pokemon.id);
    _scheduleDetails(pokemon);
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(sortedPokemonCatalogProvider);

    // Si se recupera la conexión, intentar completar
    // el Pokémon que está seleccionado actualmente.
    ref.listen(serviceConnectionProvider, (previous, next) {
      if (next.asData?.value == ConnectionStatus.online &&
          previous?.asData?.value != ConnectionStatus.online) {
        final id = _selectedPokemonId;

        if (id != null) {
          final current = ref.read(pokemonDetailProvider(id)).asData?.value;

          if (current != null) {
            _attemptedDetails.remove(id);
            _scheduleDetails(current);
          }
        }
      }
    });

    return catalogAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF7043)),
      ),
      error: (error, stack) => Center(
        child: Text(
          'ERROR AL LEER EL CATÁLOGO\n$error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 11),
        ),
      ),
      data: (catalog) {
        if (catalog.isEmpty) {
          return const Center(
            child: Text(
              'NO HAY POKÉMON DISPONIBLES',
              style: TextStyle(color: Color(0xFFEEF3F0)),
            ),
          );
        }

        final query = _search.trim().toLowerCase();
        final filtered = catalog.where((pokemon) {
          if (query.isEmpty) return true;

          return pokemon.name.toLowerCase().contains(query) ||
              pokemon.id.toString().contains(query);
        }).toList();

        final selected = catalog.firstWhere(
          (pokemon) => pokemon.id == _selectedPokemonId,
          orElse: () => catalog.first,
        );

        // Observar primero la información local.
        final selectedDetailAsync = ref.watch(
          pokemonDetailProvider(selected.id),
        );

        // Solo después de obtener la respuesta local,
        // decidir si hace falta completar el detalle.
        final localDetail = selectedDetailAsync.asData?.value;

        if (localDetail != null) {
          _scheduleDetails(localDetail);
        }

        final displayedDetail = localDetail ?? selected;
        final detailError = selectedDetailAsync.error;

        return LayoutBuilder(
          builder: (context, constraints) {
            final listWidth = (constraints.maxWidth * 0.27)
                .clamp(190.0, 285.0)
                .toDouble();

            return Row(
              children: [
                SizedBox(
                  width: listWidth,
                  child: PokemonExplorerList(
                    pokemons: filtered,
                    selectedId: selected.id,
                    searchController: _searchController,
                    onSearch: (value) {
                      setState(() => _search = value);
                    },
                    onSelect: (pokemon) {
                      setState(() {
                        _selectedPokemonId = pokemon.id;
                      });
                    },
                  ),
                ),
                Container(width: 2, color: const Color(0xFF3E4A45)),
                Expanded(
                  child: PokemonAdvancedDetail(
                    pokemon: displayedDetail,
                    hasCompleteDetails: _hasCompleteDetails(displayedDetail),
                    isLoading: selectedDetailAsync.isLoading,
                    readError: detailError == null
                        ? null
                        : ExceptionMapper.map(detailError).message,
                    isRefreshing: _loadingDetails.contains(selected.id),
                    loadError: _detailErrors[selected.id],
                    onRetry: () {
                      _retryDetails(displayedDetail);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
