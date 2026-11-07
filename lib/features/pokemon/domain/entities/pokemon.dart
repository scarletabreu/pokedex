import 'pokemon_type.dart';

class Pokemon {
  final int id;
  final String name;
  final String? imageUrl;
  final List<PokemonType> types;

  const Pokemon({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.types,
  });
}