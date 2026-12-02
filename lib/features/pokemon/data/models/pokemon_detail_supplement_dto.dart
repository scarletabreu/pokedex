import 'pokemon_cry_dto.dart';
import 'pokemon_game_appearance_dto.dart';
import 'pokemon_game_sprite_dto.dart';

class PokemonDetailSupplementDto {
  final List<PokemonGameAppearanceDto> gameAppearances;
  final List<PokemonGameSpriteDto> gameSprites;
  final PokemonCryDto cries;
  final Map<String, String?> genderSprites;

  const PokemonDetailSupplementDto({
    this.gameAppearances = const [],
    this.gameSprites = const [],
    this.cries = const PokemonCryDto(),
    this.genderSprites = const {},
  });
}
