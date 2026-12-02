class PokemonSpeciesInfo {
  final int speciesId;
  final int? generationId;
  final bool isLegendary;
  final bool isMythical;
  final int? genderRate;
  final bool? hasGenderDifferences;
  final String? habitatName;
  final List<String> eggGroups;

  const PokemonSpeciesInfo({
    required this.speciesId,
    this.generationId,
    this.isLegendary = false,
    this.isMythical = false,
    this.genderRate,
    this.hasGenderDifferences,
    this.habitatName,
    this.eggGroups = const [],
  });

  double? get femalePercentage {
    if (genderRate == null || genderRate == -1) return null;
    return genderRate! * 12.5;
  }

  double? get malePercentage {
    final female = femalePercentage;
    if (female == null) return null;
    return 100 - female;
  }

  bool get isGenderless => genderRate == -1;
}
