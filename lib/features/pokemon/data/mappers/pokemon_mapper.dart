import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_type.dart';
import '../models/pokemon_dto.dart';
import '../../../../core/database/daos/pokemon_dao.dart';
import '../../domain/entities/pokemon_stat.dart';
import '../../domain/entities/pokemon_ability.dart';
import '../../domain/entities/pokemon_move.dart';
import '../../domain/entities/pokemon_evolution.dart';
import '../../domain/entities/pokemon_form.dart';
import '../../domain/entities/pokemon_species_info.dart';
import '../../domain/entities/pokemon_game_appearance.dart';
import '../../domain/entities/pokemon_game_sprite.dart';
import '../../domain/entities/pokemon_cry.dart';

class PokemonMapper {
  const PokemonMapper._();

  /// Convierte un DTO recibido desde GraphQL
  /// en una entidad del dominio.
  static Pokemon toDomain(PokemonDto dto) {
    return Pokemon(
      id: dto.id,
      speciesId: dto.speciesId,
      name: dto.name,
      imageUrl: dto.imageUrl,
      isDefault: dto.isDefault,
      types: dto.types
          .map((type) => PokemonType(name: type.name))
          .toList(growable: false),
    );
  }

  static Pokemon fromDetail(PokemonDetailRecord record) {
    return Pokemon(
      id: record.pokemon.id,
      name: record.pokemon.name,
      imageUrl: record.imageUrl,
      isDefault: record.pokemon.isDefault,
      shinyUrl: record.shinyUrl,
      height: record.pokemon.height,
      weight: record.pokemon.weight,
      speciesId: record.pokemon.speciesId,

      types: record.types
          .map((name) => PokemonType(name: name))
          .toList(growable: false),

      stats: record.stats
          .map(
            (stat) => PokemonStat(name: stat.name, baseValue: stat.baseValue),
          )
          .toList(growable: false),

      abilities: record.abilities
          .map(
            (ability) => PokemonAbility(
              id: ability.id,
              name: ability.name,
              description: ability.effectEs ?? ability.effectEn,
              isHidden: ability.isHidden,
            ),
          )
          .toList(growable: false),

      moves: record.moves
          .map((move) {
            return PokemonMove(
              id: move.id,
              name: move.name,
              power: move.power,
              accuracy: move.accuracy,
              pp: move.pp,
              type: move.type,
              versionGroupId: move.versionGroupId,
              learnMethod: move.learnMethod,
              levelLearnedAt: move.levelLearnedAt,
            );
          })
          .toList(growable: false),
      evolutions: record.evolutions
          .map((evolution) {
            return PokemonEvolution(
              fromSpeciesName: evolution.fromSpeciesName,
              fromSpeciesUrl: evolution.fromSpeciesImageUrl,
              pokemonId: evolution.pokemonId,
              pokemonName: evolution.pokemonName,
              imageUrl: evolution.imageUrl,
              fromSpeciesId: evolution.fromSpeciesId,
              toSpeciesId: evolution.toSpeciesId,
              trigger: evolution.trigger,
              minLevel: evolution.minLevel,
              itemName: evolution.itemName,
              minHappiness: evolution.minHappiness,
              timeOfDay: evolution.timeOfDay,
              conditions: evolution.conditions,
            );
          })
          .toList(growable: false),
      forms: record.forms
          .map((form) {
            return PokemonForm(
              id: form.id,
              name: form.name,
              formName: form.formName,
              imageUrl: form.imageUrl,
              shinyUrl: form.shinyUrl,
              types: [for (final name in form.types) PokemonType(name: name)],
              isDefault: form.isDefault,
              isMega: form.isMega,
              isBattleOnly: form.isBattleOnly,
              formOrder: form.formOrder,
              versionGroupId: form.versionGroupId,
            );
          })
          .toList(growable: false),
      speciesInfo: record.speciesInfo == null
          ? null
          : PokemonSpeciesInfo(
              speciesId: record.speciesInfo!.speciesId,
              generationId: record.speciesInfo!.generationId,
              isLegendary: record.speciesInfo!.isLegendary,
              isMythical: record.speciesInfo!.isMythical,
              genderRate: record.speciesInfo!.genderRate,
              hasGenderDifferences: record.speciesInfo!.hasGenderDifferences,
              habitatName: record.speciesInfo!.habitatName,
              eggGroups: record.speciesInfo!.eggGroups,
            ),

      gameAppearances: record.gameAppearances
          .map(
            (appearance) => PokemonGameAppearance(
              versionId: appearance.versionId,
              versionName: appearance.versionName,
              gameIndex: appearance.gameIndex,
              generationId: appearance.generationId,
              generationName: appearance.generationName,
              versionGroupId: appearance.versionGroupId,
              versionGroupName: appearance.versionGroupName,
              regionName: appearance.regionName,
              flavorTextEs: appearance.flavorTextEs,
              flavorTextEn: appearance.flavorTextEn,
            ),
          )
          .toList(growable: false),
      gameSprites: record.gameSprites
          .map(
            (sprite) => PokemonGameSprite(
              generationKey: sprite.generationKey,
              generationName: sprite.generationName,
              gameKey: sprite.gameKey,
              gameName: sprite.gameName,
              frontDefault: sprite.frontDefault,
              backDefault: sprite.backDefault,
              frontShiny: sprite.frontShiny,
              backShiny: sprite.backShiny,
              frontFemale: sprite.frontFemale,
              backFemale: sprite.backFemale,
              frontShinyFemale: sprite.frontShinyFemale,
              backShinyFemale: sprite.backShinyFemale,
            ),
          )
          .toList(growable: false),

      cries: record.cries == null
          ? null
          : PokemonCry(
              latestUrl: record.cries!.latestUrl,
              legacyUrl: record.cries!.legacyUrl,
            ),

      femaleFrontDefaultUrl: record.femaleFrontDefaultUrl,
      femaleBackDefaultUrl: record.femaleBackDefaultUrl,
      femaleFrontShinyUrl: record.femaleFrontShinyUrl,
      femaleBackShinyUrl: record.femaleBackShinyUrl,
    );
  }

  /// Convierte un registro de Drift
  /// en una entidad del dominio.

  static Pokemon fromLocal(PokemonCatalogRecord record) {
    final species = record.speciesInfo;

    return Pokemon(
      id: record.pokemon.id,
      name: record.pokemon.name,
      imageUrl: record.imageUrl,
      isDefault: record.pokemon.isDefault,
      speciesId: record.pokemon.speciesId,

      types: record.types
          .map((type) => PokemonType(name: type))
          .toList(growable: false),

      stats: record.stats
          .map(
            (stat) => PokemonStat(
          name: stat.name,
          baseValue: stat.baseValue,
        ),
      )
          .toList(growable: false),

      speciesInfo: species == null
          ? null
          : PokemonSpeciesInfo(
        speciesId: species.speciesId,
        generationId: species.generationId,
        isLegendary: species.isLegendary,
        isMythical: species.isMythical,
        genderRate: species.genderRate,
        hasGenderDifferences: species.hasGenderDifferences,
        habitatName: species.habitatName,
        eggGroups: species.eggGroups,
      ),
    );
  }

}
