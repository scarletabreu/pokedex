import 'package:flutter/foundation.dart';
import 'package:graphql/client.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/exception_mapper.dart';
import '../../../../core/network/api_failure_simulator.dart';
import '../../../../core/sync/sync_policy.dart';

import '../models/pokemon_dto.dart';
import '../models/pokemon_detail_dto.dart';
import '../models/pokemon_game_appearance_dto.dart';

abstract interface class PokemonRemoteDataSource {
  Future<List<PokemonDto>> fetchCatalog({
    required int limit,
    required int offset,
  });
  Future<PokemonDetailDto?> fetchDetail({required int id});
}

class GraphQLPokemonRemoteDataSource implements PokemonRemoteDataSource {
  final GraphQLClient client;

  GraphQLPokemonRemoteDataSource(this.client);

  static const _catalogFields = r'''
        id
        pokemon_species_id
        name
        is_default
        
        pokemonspecy {
          name
          generation_id
        }

        pokemontypes(order_by: { slot: asc }) {
          slot
          type {
            id
            name
          }
        }
        
        pokemonstats {
          base_stat
          stat {
            name
          }
        }

        pokemonsprites {
          sprites(path: "other.official-artwork.front_default")
          fallback: sprites(path: "front_default")
        }
  ''';

  static const _catalogQuery =
      r'''
    query GetPokemonCatalog($limit: Int!, $offset: Int!) {
      pokemon(
        limit: $limit
        offset: $offset
        order_by: { id: asc }
      ) {
        ''' +
      _catalogFields +
      r'''
      }
    }
  ''';

  static const _detailQuery =
      r'''
  query GetPokemonDetail($id: Int!) {
    pokemon(where: { id: { _eq: $id } }) {
      ''' +
      _catalogFields +
      r'''
      height
      weight
      pokemongameindices {
        game_index
        version {
          id
          name
        }
      }
      pokemonforms {
        id
        pokemon_id
        name
        form_name
        is_default
        is_mega
        is_battle_only
        form_order
        version_group_id
        pokemonformsprites {
          normal: sprites(path: "front_default")
          shiny: sprites(path: "front_shiny")
        }
        pokemonformtypes(order_by: {slot: asc}) { type { name } }
      }
      pokemonsprites {
        shiny: sprites(path: "other.official-artwork.front_shiny")
        shinyFallback: sprites(path: "front_shiny")
      }

      pokemonstats {
        base_stat
        stat {
          name
        }
      }

      pokemonabilities {
        slot
        is_hidden
        ability {
          id
          name
          abilityeffecttexts(where: {language_id: {_in: [7, 9]}}) {
            language_id
            short_effect
          }
          abilityflavortexts(
            where: {language_id: {_in: [7, 9]}}
            order_by: {version_group_id: desc}
          ) {
            language_id
            flavor_text
          }
        }
      }
      pokemonmoves {
        version_group_id
        level
        movelearnmethod {
          name
        }
        move {
          id
          name
          power
          accuracy
          pp
          type {
            id
            name
          }
        }
      }
      pokemonspecy {
        id
        generation_id
        evolution_chain_id
        is_legendary
        is_mythical
        gender_rate
        has_gender_differences

        pokemonhabitat {
          name
        }

        pokemonegggroups {
          egggroup {
            id
            name
          }
        }
        evolutionchain {
          id
          pokemonspecies {
            id
            name
            generation_id
            evolution_chain_id
            is_legendary
            is_mythical
            evolves_from_species_id
            pokemonevolutions {
              id
              evolved_species_id
              min_level
              min_happiness
              min_affection
              min_beauty
              min_damage_taken
              min_move_count
              min_steps
              known_move_id
              known_move_type_id
              party_species_id
              party_type_id
              percentage_chance
              relative_physical_stats
              location_id
              region_id
              held_item_id
              gender_id
              required_pokemon_form_id
              evolved_pokemon_form_id
              used_move_id
              nature_bitmask
              near_special_rock
              needs_multiplayer
              needs_overworld_rain
              turn_upside_down
              version_group_id
              condition_expression
              time_of_day
              evolutiontrigger {
                id
                name
              }
              item {
                name
              }
            }
          }
        }
      }
    }
  }
''';

  @override
  Future<PokemonDetailDto?> fetchDetail({required int id}) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id');
    }

    ApiFailureSimulator.throwIfEnabled();

    final QueryResult result;

    try {
      result = await client
          .query(
            QueryOptions(
              document: gql(_detailQuery),
              variables: {'id': id},
              fetchPolicy: FetchPolicy.noCache,
              // `all` conserva `data` junto a `errors`, lo que permite
              // distinguir respuestas parciales (RNF-RES-05).
              errorPolicy: ErrorPolicy.all,
            ),
          )
          .timeout(SyncPolicy.detailRequestTimeout);
    } catch (error) {
      throw ExceptionMapper.map(error);
    }

    if (result.hasException) {
      final failure = ExceptionMapper.fromResult(result);
      debugPrint('[POKEAPI] detalle $id falló: $failure');
      throw failure;
    }
    final response = result.data;

    if (response == null || response['pokemon'] is! List) {
      throw const DataFailure('Missing Pokemon detail response.');
    }

    final records = response['pokemon'] as List;

    if (records.isEmpty) {
      return null;
    }

    if (records.length != 1 || records.first is! Map) {
      throw const DataFailure('Unexpected Pokemon detail response.');
    }

    final record = Map<String, dynamic>.from(records.first as Map);
    final detail = PokemonDetailDto.fromJson(
      record,
      catalog: PokemonDto.fromJson(record),
    );

    if (detail.id != id) {
      throw const DataFailure(
        'The returned Pokémon ID does not match the requested ID.',
      );
    }

    return detail;
  }

  @override
  Future<List<PokemonDto>> fetchCatalog({
    required int limit,
    required int offset,
  }) async {
    if (limit <= 0 || limit > 100 || offset < 0) {
      throw ArgumentError('Parametros inválidos: limit=$limit, offset=$offset');
    }

    ApiFailureSimulator.throwIfEnabled();

    final QueryResult result;

    try {
      result = await client
          .query(
            QueryOptions(
              document: gql(_catalogQuery),
              variables: {'limit': limit, 'offset': offset},
              fetchPolicy: FetchPolicy.noCache,
              errorPolicy: ErrorPolicy.all,
            ),
          )
          .timeout(SyncPolicy.catalogRequestTimeout);
    } catch (error) {
      throw ExceptionMapper.map(error);
    }

    if (result.hasException) {
      throw ExceptionMapper.fromResult(result);
    }

    final response = result.data;

    if (response == null || response['pokemon'] is! List) {
      throw const DataFailure('Missing Pokemon catalog in GraphQL response');
    }

    final records = response['pokemon'] as List;

    if (records.length > limit) {
      throw const DataFailure('Tamaño de página de catálogo inesperada');
    }

    final pokemons = records.map((item) {
      return PokemonDto.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();

    final ids = pokemons.map((p) => p.id).toSet();

    if (ids.length != pokemons.length) {
      throw const DataFailure('IDs de pokemones duplicados en la respuesta');
    }

    return pokemons;
  }
}
