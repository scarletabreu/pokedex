class PokemonGameSprite {
  final String generationKey;
  final String generationName;
  final String gameKey;
  final String gameName;
  final String? frontDefault;
  final String? backDefault;
  final String? frontShiny;
  final String? backShiny;
  final String? frontFemale;
  final String? backFemale;
  final String? frontShinyFemale;
  final String? backShinyFemale;

  const PokemonGameSprite({
    required this.generationKey,
    required this.generationName,
    required this.gameKey,
    required this.gameName,
    this.frontDefault,
    this.backDefault,
    this.frontShiny,
    this.backShiny,
    this.frontFemale,
    this.backFemale,
    this.frontShinyFemale,
    this.backShinyFemale,
  });
}
