import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/pokemon_type_style.dart';
import '../../../../features/pokemon/domain/entities/pokemon.dart';
import '../../../theme/app_theme.dart';

class PokemonExplorerList extends StatelessWidget {
  final List<Pokemon> pokemons;
  final int selectedId;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final ValueChanged<Pokemon> onSelect;

  const PokemonExplorerList({
    super.key,
    required this.pokemons,
    required this.selectedId,
    required this.searchController,
    required this.onSearch,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141D1A).withValues(alpha: 0.92),
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              color: PokedexColors.redHeader,
              border: Border(
                bottom: BorderSide(color: PokedexColors.ink, width: 2.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.list_alt, color: Colors.white, size: 17),
                SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'POKÉMON',
                      semanticsLabel: 'Pokémon',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: TextField(
                controller: searchController,
                onChanged: onSearch,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'Buscar Pokémon',
                  labelStyle: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 17,
                    color: Color(0xFFEEF3F0),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1B2723),
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: Color(0xFF3E4A45)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: Color(0xFF3E4A45)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(
                      color: Color(0xFFFF7043),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: pokemons.isEmpty
                ? const Center(
                    child: Text(
                      'Sin resultados',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  )
                : ListView.builder(
                    itemCount: pokemons.length,
                    itemBuilder: (context, index) {
                      final pokemon = pokemons[index];
                      final selected = pokemon.id == selectedId;

                      return _PokemonExplorerRow(
                        pokemon: pokemon,
                        selected: selected,
                        onTap: () => onSelect(pokemon),
                      );
                    },
                  ),
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 27),
            alignment: Alignment.center,
            color: const Color(0xFF222E2A),
            child: Text(
              '${pokemons.length} REGISTROS',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFEEF3F0),
                fontSize: 9,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PokemonExplorerRow extends StatelessWidget {
  const _PokemonExplorerRow({
    required this.pokemon,
    required this.selected,
    required this.onTap,
  });

  final Pokemon pokemon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF5A211D) : Colors.transparent,
            border: Border(
              left: BorderSide(
                color: selected ? const Color(0xFFFF7043) : Colors.transparent,
                width: 3,
              ),
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(39),
                child: Text(
                  '#${pokemon.id.toString().padLeft(3, '0')}',
                  style: TextStyle(
                    color: selected ? const Color(0xFFFF7043) : Colors.white54,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  PokemonTypeStyle.capitalize(
                    pokemon.name.replaceAll('-', ' '),
                  ),
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFFFF7043),
                  size: 17,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
