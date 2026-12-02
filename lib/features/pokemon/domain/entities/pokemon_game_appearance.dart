class PokemonGameAppearance {
  final int versionId;
  final String versionName;
  final int? gameIndex;
  final int? generationId;
  final String? generationName;
  final int? versionGroupId;
  final String? versionGroupName;
  final String? regionName;
  final String? flavorTextEs;
  final String? flavorTextEn;

  const PokemonGameAppearance({
    required this.versionId,
    required this.versionName,
    this.gameIndex,
    this.generationId,
    this.generationName,
    this.versionGroupId,
    this.versionGroupName,
    this.regionName,
    this.flavorTextEs,
    this.flavorTextEn,
  });
}
