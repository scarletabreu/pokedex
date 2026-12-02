class PokemonEggGroupDto {
  final int id;
  final String name;

  const PokemonEggGroupDto({required this.id, required this.name});
}

class PokemonSpeciesDto {
  final int id;
  final String name;
  final int? generationId;
  final int? evolutionChainId;
  final bool isLegendary;
  final bool isMythical;

  final int? genderRate;
  final bool? hasGenderDifferences;
  final String? habitatName;
  final List<PokemonEggGroupDto> eggGroups;

  const PokemonSpeciesDto({
    required this.id,
    required this.name,
    this.generationId,
    this.evolutionChainId,
    this.isLegendary = false,
    this.isMythical = false,
    this.genderRate,
    this.hasGenderDifferences,
    this.habitatName,
    this.eggGroups = const [],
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

    final genderRate = json['gender_rate'];
    final hasGenderDifferences = json['has_gender_differences'];

    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        (generationId != null && generationId is! int) ||
        (rawChainId != null && rawChainId is! int) ||
        (isLegendary != null && isLegendary is! bool) ||
        (isMythical != null && isMythical is! bool) ||
        (genderRate != null &&
            (genderRate is! int || genderRate < -1 || genderRate > 8)) ||
        (hasGenderDifferences != null && hasGenderDifferences is! bool)) {
      throw const FormatException('Datos de especie Pokémon inválidos.');
    }

    String? habitatName;

    final rawHabitat = json['pokemonhabitat'];

    if (rawHabitat is Map) {
      final habitat = Map<String, dynamic>.from(rawHabitat);
      habitatName = habitat['name'] as String?;
    }

    final eggGroups = <PokemonEggGroupDto>[];

    final rawEggGroups = json['pokemonegggroups'];

    if (rawEggGroups is List) {
      for (final rawEntry in rawEggGroups) {
        if (rawEntry is! Map) continue;

        final entry = Map<String, dynamic>.from(rawEntry);
        final rawGroup = entry['egggroup'];

        if (rawGroup is! Map) continue;

        final group = Map<String, dynamic>.from(rawGroup);
        final groupId = group['id'];
        final groupName = group['name'];

        if (groupId is int &&
            groupId > 0 &&
            groupName is String &&
            groupName.trim().isNotEmpty) {
          eggGroups.add(PokemonEggGroupDto(id: groupId, name: groupName));
        }
      }
    }

    return PokemonSpeciesDto(
      id: id,
      name: name,
      generationId: generationId as int?,
      evolutionChainId: rawChainId as int? ?? evolutionChainId,
      isLegendary: isLegendary as bool? ?? false,
      isMythical: isMythical as bool? ?? false,
      genderRate: genderRate as int?,
      hasGenderDifferences: hasGenderDifferences as bool?,
      habitatName: habitatName,
      eggGroups: eggGroups,
    );
  }
}
