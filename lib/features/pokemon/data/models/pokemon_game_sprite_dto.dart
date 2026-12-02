import '../../domain/entities/pokemon_game_sprite.dart';

class PokemonGameSpriteDto {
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

  const PokemonGameSpriteDto({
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

  factory PokemonGameSpriteDto.fromJson({
    required String generationKey,
    required String generationName,
    required String gameKey,
    required Map<String, dynamic> json,
  }) {
    String? url(String key) {
      final value = json[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    return PokemonGameSpriteDto(
      generationKey: generationKey,
      generationName: generationName,
      gameKey: gameKey,
      gameName: gameKey.replaceAll('-', ' '),
      frontDefault: url('front_default'),
      backDefault: url('back_default'),
      frontShiny: url('front_shiny'),
      backShiny: url('back_shiny'),
      frontFemale: url('front_female'),
      backFemale: url('back_female'),
      frontShinyFemale: url('front_shiny_female'),
      backShinyFemale: url('back_shiny_female'),
    );
  }

  PokemonGameSprite toDomain() => PokemonGameSprite(
    generationKey: generationKey,
    generationName: generationName,
    gameKey: gameKey,
    gameName: gameName,
    frontDefault: frontDefault,
    backDefault: backDefault,
    frontShiny: frontShiny,
    backShiny: backShiny,
    frontFemale: frontFemale,
    backFemale: backFemale,
    frontShinyFemale: frontShinyFemale,
    backShinyFemale: backShinyFemale,
  );
}
