class PokemonAbility {
  final int id;
  final String name;
  final String? description;
  final bool isHidden;

  const PokemonAbility({
    required this.id,
    required this.name,
    this.description,
    this.isHidden = false,
  });
}
