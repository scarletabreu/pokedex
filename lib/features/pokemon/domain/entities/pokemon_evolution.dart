class PokemonEvolution {
  final int pokemonId;
  final String pokemonName;
  final String? imageUrl;

  final int fromSpeciesId;
  final int toSpeciesId;

  final String? trigger;
  final int? minLevel;
  final String? itemName;
  final int? minHappiness;
  final String? timeOfDay;
  final String fromSpeciesName;
  final String? fromSpeciesUrl;

  final Map<String, dynamic> conditions;

  const PokemonEvolution({
    required this.pokemonId,
    required this.pokemonName,
    required this.fromSpeciesName,
    this.fromSpeciesUrl,
    this.imageUrl,
    required this.fromSpeciesId,
    required this.toSpeciesId,
    this.trigger,
    this.minLevel,
    this.itemName,
    this.minHappiness,
    this.timeOfDay,
    this.conditions = const {},
  });
}
