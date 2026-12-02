import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/pokemon_image.dart';
import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_form.dart';
import '../providers/pokemon_providers.dart';

class PokemonFormSelector extends ConsumerWidget {
  final Pokemon pokemon;
  final ValueChanged<int> onPokemonSelected;
  final PokemonForm? selectedForm;
  final ValueChanged<PokemonForm?> onFormSelected;

  const PokemonFormSelector({
    super.key,
    required this.pokemon,
    required this.onPokemonSelected,
    required this.selectedForm,
    required this.onFormSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(pokemonCatalogProvider);

    return catalogAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          const Text('No se pudieron cargar las variantes.'),
      data: (catalog) {
        final variants = catalog
            .where(
              (candidate) =>
                  pokemon.speciesId != null &&
                  candidate.speciesId == pokemon.speciesId,
            )
            .toList();

        if (!variants.any((item) => item.id == pokemon.id)) {
          variants.add(pokemon);
        }

        variants.sort((a, b) => a.id.compareTo(b.id));

        final alternativeForms =
            pokemon.forms.where((form) => !form.isDefault).toList()
              ..sort((a, b) => a.formOrder.compareTo(b.formOrder));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (variants.length > 1) ...[
              const Text(
                'Variantes de esta especie',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 130 + MediaQuery.textScalerOf(context).scale(75),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: variants.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final variant = variants[index];
                    final selected = variant.id == pokemon.id;

                    return _VariantCard(
                      pokemon: variant,
                      selected: selected,
                      onTap: selected
                          ? null
                          : () => onPokemonSelected(variant.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
            ],
            if (alternativeForms.isNotEmpty) ...[
              const Text(
                'Formas alternativas',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ChoiceChip(
                    label: const Text('Forma base'),
                    selected: selectedForm == null,
                    onSelected: (_) => onFormSelected(null),
                  ),
                  ...alternativeForms.map((form) {
                    return ChoiceChip(
                      selected: selectedForm?.id == form.id,
                      onSelected: (_) => onFormSelected(form),
                      avatar: const Icon(Icons.auto_awesome, size: 16),
                      label: Text(
                        _formatFormName(
                          form.formName?.isNotEmpty == true
                              ? form.formName!
                              : form.name,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
            if (variants.length <= 1 && alternativeForms.isEmpty)
              const Text(
                'No hay otras variantes registradas para este Pokémon.',
              ),
          ],
        );
      },
    );
  }

  static String _formatFormName(String value) {
    return value
        .replaceAll('-', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}

class _VariantCard extends StatelessWidget {
  final Pokemon pokemon;
  final bool selected;
  final VoidCallback? onTap;

  const _VariantCard({
    required this.pokemon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = _typeColor(
      pokemon.types.isEmpty ? '' : pokemon.types.first.name,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: MediaQuery.textScalerOf(context).scale(145).clamp(145.0, 220.0),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: selected ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? primaryColor : primaryColor.withValues(alpha: 0.25),
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    '#${pokemon.id.toString().padLeft(3, '0')}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
                Expanded(
                  child: PokemonImage(
                    imageUrl: pokemon.imageUrl,
                    width: 105,
                    height: 105,
                  ),
                ),
                Text(
                  _capitalize(pokemon.name.replaceAll('-', ' ')),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                if (selected)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Seleccionado',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Text(
                    pokemon.types.isEmpty
                        ? 'Variante'
                        : _capitalize(pokemon.types.first.name),
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  static Color _typeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return const Color(0xFFEF5350);
      case 'water':
        return const Color(0xFF42A5F5);
      case 'grass':
        return const Color(0xFF66BB6A);
      case 'electric':
        return const Color(0xFFFFCA28);
      case 'psychic':
        return const Color(0xFFAB47BC);
      case 'ice':
        return const Color(0xFF26C6DA);
      case 'dragon':
        return const Color(0xFF5C6BC0);
      case 'dark':
        return const Color(0xFF78909C);
      case 'fairy':
        return const Color(0xFFEC407A);
      case 'fighting':
        return const Color(0xFF8D6E63);
      case 'poison':
        return const Color(0xFFAB47BC);
      case 'ground':
        return const Color(0xFFA1887F);
      case 'flying':
        return const Color(0xFF7E8CE0);
      case 'bug':
        return const Color(0xFF9CCC65);
      case 'rock':
        return const Color(0xFFBCAAA4);
      case 'ghost':
        return const Color(0xFF7E57C2);
      case 'steel':
        return const Color(0xFF90A4AE);
      default:
        return const Color(0xFF78909C);
    }
  }
}
