import 'pokemon_type.dart';
import 'pokemon_stat.dart';
import 'pokemon_ability.dart';
import 'pokemon_move.dart';
import 'pokemon_evolution.dart';
import 'pokemon_form.dart';
import 'pokemon_species_info.dart';
import 'pokemon_game_appearance.dart';
import 'pokemon_game_sprite.dart';
import 'pokemon_cry.dart';

class Pokemon {
  final int id;
  final int? speciesId;
  final String name;
  final String? speciesName;
  final String? imageUrl;
  final String? shinyUrl;
  final bool isDefault;

  final int? height;
  final int? weight;

  final List<PokemonType> types;
  final List<PokemonStat> stats;
  final List<PokemonAbility> abilities;
  final List<PokemonMove> moves;
  final List<PokemonEvolution> evolutions;
  final List<PokemonForm> forms;
  final PokemonSpeciesInfo? speciesInfo;
  final List<PokemonGameAppearance> gameAppearances;
  final List<PokemonGameSprite> gameSprites;
  final PokemonCry? cries;
  final String? femaleFrontDefaultUrl;
  final String? femaleBackDefaultUrl;
  final String? femaleFrontShinyUrl;
  final String? femaleBackShinyUrl;

  const Pokemon({
    required this.id,
    required this.name,
    this.speciesId,
    this.speciesName,
    this.imageUrl,
    this.shinyUrl,
    this.isDefault = true,
    this.height,
    this.weight,
    this.types = const [],
    this.stats = const [],
    this.abilities = const [],
    this.moves = const [],
    this.evolutions = const [],
    this.forms = const [],
    this.speciesInfo,
    this.gameAppearances = const [],
    this.gameSprites = const [],
    this.cries,
    this.femaleFrontDefaultUrl,
    this.femaleBackDefaultUrl,
    this.femaleFrontShinyUrl,
    this.femaleBackShinyUrl,
  });
}
