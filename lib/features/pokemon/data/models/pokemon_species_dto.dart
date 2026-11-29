class PokemonSpeciesDto {
  final int id;
  final String name;
  final int? generationId;
  final int? evolutionChainId;
  final bool isLegendary;
  final bool isMythical;

  const PokemonSpeciesDto({
    required this.id,
    required this.name,
    this.generationId,
    this.evolutionChainId,
    this.isLegendary = false,
    this.isMythical = false,
  });

  factory PokemonSpeciesDto.fromJson(
    Map<String, dynamic> json, {
    int? evolutionChainId,
  }) {
    final id = json['id'];
    final name = json['name'];
    final generationId = json['generation_id'];
    final rawChainId = json['evolution_chain_id'];
    final isLegendary = json['is_legendary'];
    final isMythical = json['is_mythical'];

    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        (generationId != null && generationId is! int) ||
        (rawChainId != null && rawChainId is! int) ||
        (isLegendary != null && isLegendary is! bool) ||
        (isMythical != null && isMythical is! bool)) {
      throw const FormatException('Datos de especie Pokémon inválidos.');
    }

    return PokemonSpeciesDto(
      id: id,
      name: name,
      generationId: generationId as int?,
      evolutionChainId: rawChainId as int? ?? evolutionChainId,
      isLegendary: isLegendary as bool? ?? false,
      isMythical: isMythical as bool? ?? false,
    );
  }
}
