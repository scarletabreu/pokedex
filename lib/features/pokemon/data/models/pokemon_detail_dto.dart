import 'pokemon_dto.dart';

import 'pokemon_evolution_dto.dart';
import 'pokemon_species_dto.dart';
import 'pokemon_form_dto.dart';
import 'pokemon_game_appearance_dto.dart';
import 'pokemon_detail_supplement_dto.dart';

class PokemonStatDto {
  final String name;
  final int baseValue;

  const PokemonStatDto({required this.name, required this.baseValue});

  factory PokemonStatDto.fromJson(Map<String, dynamic> json) {
    final rawStat = json['stat'];

    if (rawStat is! Map) {
      throw const FormatException('Estadística inválida.');
    }

    final stat = Map<String, dynamic>.from(rawStat);
    final name = stat['name'];
    final baseValue = json['base_stat'];

    if (name is! String ||
        name.trim().isEmpty ||
        baseValue is! int ||
        baseValue < 0) {
      throw const FormatException('Datos de estadística inválidos.');
    }

    return PokemonStatDto(name: name, baseValue: baseValue);
  }
}

class PokemonAbilityDto {
  final String? effectEs;
  final String? effectEn;
  final int id;
  final String name;
  final int slot;
  final bool isHidden;

  const PokemonAbilityDto({
    this.effectEs,
    this.effectEn,
    required this.id,
    required this.name,
    required this.slot,
    required this.isHidden,
  });

  factory PokemonAbilityDto.fromJson(Map<String, dynamic> json) {
    final rawAbility = json['ability'];

    if (rawAbility is! Map) {
      throw const FormatException('Habilidad inválida.');
    }

    final ability = Map<String, dynamic>.from(rawAbility);

    final id = ability['id'];
    final name = ability['name'];
    final slot = json['slot'];
    final isHidden = json['is_hidden'];

    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        slot is! int ||
        slot <= 0 ||
        isHidden is! bool) {
      throw const FormatException('Datos de habilidad inválidos.');
    }

    String? description(int language) {
      for (final (field, textKey) in [
        ('abilityeffecttexts', 'short_effect'),
        ('abilityflavortexts', 'flavor_text'),
      ]) {
        for (final row in (ability[field] as List? ?? [])) {
          final text = row[textKey];
          if (row['language_id'] == language &&
              text is String &&
              text.trim().isNotEmpty) {
            return text.replaceAll(RegExp(r'\s+'), ' ').trim();
          }
        }
      }
      return null;
    }

    return PokemonAbilityDto(
      effectEs: description(7),
      effectEn: description(9),
      id: id,
      name: name,
      slot: slot,
      isHidden: isHidden,
    );
  }
}

class PokemonMoveDto {
  final int id;
  final String name;
  final int? power;
  final int? accuracy;
  final int? pp;
  final int typeId;
  final String typeName;
  final int versionGroupId;
  final String learnMethod;
  final int levelLearnedAt;

  const PokemonMoveDto({
    required this.id,
    required this.name,
    this.power,
    this.accuracy,
    this.pp,
    required this.typeId,
    required this.typeName,
    required this.versionGroupId,
    required this.learnMethod,
    required this.levelLearnedAt,
  });

  factory PokemonMoveDto.fromJson(Map<String, dynamic> json) {
    final rawMove = json['move'];
    final rawMethod = json['movelearnmethod'];

    if (rawMove is! Map || rawMethod is! Map) {
      throw const FormatException('Movimiento inválido.');
    }

    final move = Map<String, dynamic>.from(rawMove);
    final method = Map<String, dynamic>.from(rawMethod);

    final rawType = move['type'];

    if (rawType is! Map) {
      throw const FormatException('Tipo de movimiento inválido.');
    }

    final type = Map<String, dynamic>.from(rawType);

    final id = move['id'];
    final name = move['name'];
    final power = move['power'];
    final accuracy = move['accuracy'];
    final pp = move['pp'];
    final typeId = type['id'];
    final typeName = type['name'];
    final versionGroupId = json['version_group_id'];
    final learnMethod = method['name'];
    final level = json['level'];

    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        (power != null && power is! int) ||
        (accuracy != null && accuracy is! int) ||
        (pp != null && pp is! int) ||
        typeId is! int ||
        typeId <= 0 ||
        typeName is! String ||
        typeName.trim().isEmpty ||
        versionGroupId is! int ||
        versionGroupId <= 0 ||
        learnMethod is! String ||
        learnMethod.trim().isEmpty ||
        level is! int ||
        level < 0) {
      throw const FormatException('Datos de movimiento inválidos.');
    }

    return PokemonMoveDto(
      id: id,
      name: name,
      power: power as int?,
      accuracy: accuracy as int?,
      pp: pp as int?,
      typeId: typeId,
      typeName: typeName,
      versionGroupId: versionGroupId,
      learnMethod: learnMethod,
      levelLearnedAt: level,
    );
  }
}

class PokemonDetailDto {
  final PokemonDto? catalog;
  final String? shinyUrl;
  final int id;
  final String name;
  final int height;
  final int weight;
  final List<PokemonStatDto> stats;
  final List<PokemonAbilityDto> abilities;
  final List<PokemonMoveDto> moves;
  final List<PokemonEvolutionDto> evolutions;
  final List<PokemonSpeciesDto> species;
  final List<PokemonFormDto> forms;
  final List<PokemonGameAppearanceDto> gameAppearances;
  final PokemonDetailSupplementDto supplement;

  const PokemonDetailDto({
    this.catalog,
    this.shinyUrl,
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.stats,
    required this.abilities,
    required this.moves,
    required this.evolutions,
    required this.species,
    required this.forms,
    required this.gameAppearances,
    this.supplement = const PokemonDetailSupplementDto(),
  });

  factory PokemonDetailDto.fromJson(
    Map<String, dynamic> json, {
    PokemonDto? catalog,
  }) {
    final id = json['id'];
    final name = json['name'];
    final height = json['height'];
    final weight = json['weight'];

    if (id is! int ||
        id <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        height is! int ||
        weight is! int) {
      throw const FormatException('Datos principales del Pokémon inválidos.');
    }

    final rawStats = json['pokemonstats'];
    final rawAbilities = json['pokemonabilities'];
    final rawMoves = json['pokemonmoves'];
    final rawForms = json['pokemonforms'];

    if (rawStats is! List ||
        rawAbilities is! List ||
        rawMoves is! List ||
        rawForms is! List) {
      throw const FormatException('Detalles del Pokémon incompletos.');
    }

    final stats = rawStats.map((item) {
      if (item is! Map) {
        throw const FormatException('Registro de estadística inválido.');
      }

      return PokemonStatDto.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final abilities = rawAbilities.map((item) {
      if (item is! Map) {
        throw const FormatException('Registro de habilidad inválido.');
      }

      return PokemonAbilityDto.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final moves = rawMoves.map((item) {
      if (item is! Map) {
        throw const FormatException('Registro de movimiento inválido.');
      }

      return PokemonMoveDto.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final forms = rawForms
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Registro de forma inválido.');
          }

          return PokemonFormDto.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);

    if (forms.any((form) => form.pokemonId != id)) {
      throw const FormatException('Una forma pertenece a otro Pokémon.');
    }

    final rawSpecies = json['pokemonspecy'];

    if (rawSpecies is! Map) {
      throw const FormatException('Información de especie inválida.');
    }

    final species = Map<String, dynamic>.from(rawSpecies);
    final speciesId = species['id'];
    final rawChain = species['evolutionchain'];

    if (speciesId is! int || speciesId <= 0 || rawChain is! Map) {
      throw const FormatException('Cadena evolutiva inválida.');
    }

    final chain = Map<String, dynamic>.from(rawChain);
    final chainId = chain['id'];
    final rawSpeciesList = chain['pokemonspecies'];

    if (chainId is! int || chainId <= 0 || rawSpeciesList is! List) {
      throw const FormatException('Cadena evolutiva inválida.');
    }

    final speciesList = rawSpeciesList
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Registro de especie inválido.');
          }

          return PokemonSpeciesDto.fromJson(
            Map<String, dynamic>.from(item),
            evolutionChainId: chainId,
          );
        })
        .toList(growable: false);

    final currentSpecies = PokemonSpeciesDto.fromJson(
      species,
      evolutionChainId: chainId,
    );

    final currentSpeciesIndex = speciesList.indexWhere(
      (item) => item.id == currentSpecies.id,
    );

    if (currentSpeciesIndex >= 0) {
      speciesList[currentSpeciesIndex] = currentSpecies;
    }

    final evolutions = <PokemonEvolutionDto>[];

    for (final rawEvolutionSpecies in rawSpeciesList) {
      if (rawEvolutionSpecies is! Map) {
        throw const FormatException('Especie de evolución inválida.');
      }

      final evolutionSpecies = Map<String, dynamic>.from(rawEvolutionSpecies);

      final toSpeciesId = evolutionSpecies['id'];
      final fromSpeciesId = evolutionSpecies['evolves_from_species_id'];
      final rawEvolutionList = evolutionSpecies['pokemonevolutions'];

      if (toSpeciesId is! int || rawEvolutionList is! List) {
        throw const FormatException('Datos de evolución incompletos.');
      }

      if (fromSpeciesId == null) continue;

      if (fromSpeciesId is! int) {
        throw const FormatException('Especie de origen inválida.');
      }

      for (final rawEvolution in rawEvolutionList) {
        if (rawEvolution is! Map) {
          throw const FormatException('Condición de evolución inválida.');
        }

        final evolution = PokemonEvolutionDto.fromJson(
          Map<String, dynamic>.from(rawEvolution),
          fromSpeciesId,
        );

        if (evolution.toSpeciesId != toSpeciesId) {
          throw const FormatException('La especie de destino no coincide.');
        }

        evolutions.add(evolution);
      }
    }

    final sprites = (json['pokemonsprites'] as List?)?.firstOrNull as Map?;

    final rawGameAppearances = json['pokemongameindices'];

    if (rawGameAppearances is! List) {
      throw const FormatException('Apariciones en videojuegos inválidas.');
    }

    final gameAppearances = rawGameAppearances
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Registro de aparición inválido.');
          }

          return PokemonGameAppearanceDto.fromJson(
            Map<String, dynamic>.from(item),
          );
        })
        .toList(growable: false);

    return PokemonDetailDto(
      shinyUrl: (sprites?['shiny'] ?? sprites?['shinyFallback']) as String?,
      catalog: catalog,
      id: id,
      name: name,
      height: height,
      weight: weight,
      stats: stats,
      abilities: abilities,
      moves: moves,
      evolutions: evolutions,
      forms: forms,
      species: speciesList,
      gameAppearances: gameAppearances,
    );
  }

  PokemonDetailDto withSupplement(PokemonDetailSupplementDto value) {
    return PokemonDetailDto(
      catalog: catalog,
      shinyUrl: shinyUrl,
      id: id,
      name: name,
      height: height,
      weight: weight,
      stats: stats,
      abilities: abilities,
      moves: moves,
      evolutions: evolutions,
      species: species,
      forms: forms,
      gameAppearances: value.gameAppearances.isEmpty
          ? gameAppearances
          : value.gameAppearances,
      supplement: value,
    );
  }
}
