
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/exception_mapper.dart';
import '../../../../core/network/api_failure_simulator.dart';
import '../../../../core/sync/sync_policy.dart';
import '../models/pokemon_cry_dto.dart';
import '../models/pokemon_detail_supplement_dto.dart';
import '../models/pokemon_game_appearance_dto.dart';
import '../models/pokemon_game_sprite_dto.dart';

abstract interface class PokemonSupplementRemoteDataSource {
  Future<PokemonDetailSupplementDto> fetchSupplement({
    required int pokemonId,
    required int speciesId,
  });
}

class PokeApiSupplementRemoteDataSource
    implements PokemonSupplementRemoteDataSource {
  final http.Client client;

  PokeApiSupplementRemoteDataSource(this.client);

  static const _baseUrl = 'https://pokeapi.co/api/v2';

  final Map<String, Future<Map<String, dynamic>>> _resourceCache = {};

  static const _tag = '[POKEAPI-SUPPLEMENT]';

  void _log(String message) {
    debugPrint('$_tag $message');
  }

  void _logError(String message, Object error, StackTrace stackTrace) {
    debugPrint('$_tag ERROR: $message');
    debugPrint('$_tag Exception: $error');
    debugPrint('$_tag StackTrace:\n$stackTrace');
  }

  Future<Map<String, dynamic>> _getJson(String url) async {
    final cached = _resourceCache[url];

    if (cached != null) {
      _log('CACHE HIT: $url');
      return cached;
    }

    final request = () async {
      final stopwatch = Stopwatch()..start();

      try {
        ApiFailureSimulator.throwIfEnabled();
        _log('HTTP GET: $url');

        final response = await client
            .get(Uri.parse(url))
            .timeout(SyncPolicy.supplementRequestTimeout);

        stopwatch.stop();

        _log(
          'HTTP RESPONSE: ${response.statusCode} | '
              '${stopwatch.elapsedMilliseconds}ms | '
              '${response.bodyBytes.length} bytes | $url',
        );

        if (response.statusCode != 200) {
          _log('HTTP BODY ERROR: ${response.body}');
          final status = response.statusCode;
          if (status == 429) {
            throw RateLimitFailure(
              retryAfterHint: ExceptionMapper.parseRetryAfter(
                response.headers['retry-after'],
              ),
            );
          }
          if (status == 404) throw NotFoundFailure(url);
          throw ServerFailure(statusCode: status);
        }

        final decoded = jsonDecode(response.body);

        if (decoded is! Map) {
          _log('JSON ERROR: La respuesta no es un objeto JSON.');
          throw const DataFailure('Respuesta REST inválida.');
        }

        final result = Map<String, dynamic>.from(decoded);

        _log(
          'JSON OK: ${result.keys.length} keys | '
              'keys: ${result.keys.join(', ')}',
        );

        return result;
      } catch (error, stackTrace) {
        stopwatch.stop();
        _logError('Falló GET $url', error, stackTrace);
        throw ExceptionMapper.map(error);
      }
    }();

    _resourceCache[url] = request;

    try {
      return await request;
    } catch (_) {
      _resourceCache.remove(url);
      rethrow;
    }
  }

  String _generationLabel(String key) {
    const roman = {
      'generation-i': 'I',
      'generation-ii': 'II',
      'generation-iii': 'III',
      'generation-iv': 'IV',
      'generation-v': 'V',
      'generation-vi': 'VI',
      'generation-vii': 'VII',
      'generation-viii': 'VIII',
      'generation-ix': 'IX',
    };

    final value = roman[key];

    return value == null ? key : 'Generación $value';
  }

  String? _resourceUrl(dynamic value) {
    if (value is! Map) return null;

    final url = value['url'];

    return url is String && url.isNotEmpty ? url : null;
  }

  int? _resourceId(String? url) {
    if (url == null || url.isEmpty) return null;

    final segments = Uri.parse(url)
        .pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();

    if (segments.isEmpty) return null;

    return int.tryParse(segments.last);
  }

  String _readName(dynamic value, {String fallback = ''}) {
    if (value is Map && value['name'] is String) {
      return value['name'] as String;
    }

    return fallback;
  }

  String? _flavorText(
      List<dynamic> entries,
      String versionName,
      String language,
      ) {
    for (final entry in entries) {
      if (entry is! Map) continue;

      final version = entry['version'];
      final languageData = entry['language'];

      if (_readName(version) != versionName ||
          _readName(languageData) != language) {
        continue;
      }

      final text = entry['flavor_text'];

      if (text is String && text.trim().isNotEmpty) {
        return text
            .replaceAll(RegExp(r'[\n\f]+'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
      }
    }

    return null;
  }

  Future<({
  int? generationId,
  String? generationName,
  int? versionGroupId,
  String? versionGroupName,
  String? regionName,
  })> _versionMetadata(String versionUrl) async {
  _log('METADATA: Consultando versión $versionUrl');

  final version = await _getJson(versionUrl);
  final groupUrl = _resourceUrl(version['version_group']);

  if (groupUrl == null) {
    _log('METADATA WARNING: La versión no tiene version_group.');

    return (
    generationId: null,
    generationName: null,
    versionGroupId: null,
    versionGroupName: null,
    regionName: null,
    );
  }

  _log('METADATA: Version group $groupUrl');

  final group = await _getJson(groupUrl);
  final generationUrl = _resourceUrl(group['generation']);
  final generationId = _resourceId(generationUrl);

  Map<String, dynamic>? generation;

  if (generationUrl != null) {
    _log('METADATA: Generation $generationUrl');
    generation = await _getJson(generationUrl);
  }

  final region = group['region'];

  final result = (
  generationId: generationId,
  generationName: _readName(generation, fallback: ''),
  versionGroupId: _resourceId(groupUrl),
  versionGroupName: group['name'] is String
      ? group['name'] as String
      : null,
  regionName: region is Map && region['name'] is String
      ? region['name'] as String
      : null,
  );

  _log(
    'METADATA OK: '
        'generation=${result.generationName} '
        '(${result.generationId}), '
        'versionGroup=${result.versionGroupName} '
        '(${result.versionGroupId}), '
        'region=${result.regionName}',
  );

  return result;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  return <String, dynamic>{};
}

@override
Future<PokemonDetailSupplementDto> fetchSupplement({
  required int pokemonId,
  required int speciesId,
}) async {
  final stopwatch = Stopwatch()..start();

  _log('========================================');
  _log('INICIO fetchSupplement');
  _log('pokemonId=$pokemonId | speciesId=$speciesId');

  try {
    if (pokemonId <= 0 || speciesId <= 0) {
      throw ArgumentError(
        'Los IDs del Pokémon y su especie deben ser válidos.',
      );
    }

    final pokemonUrl = '$_baseUrl/pokemon/$pokemonId/';
    final speciesUrl = '$_baseUrl/pokemon-species/$speciesId/';

    _log('Solicitando Pokémon: $pokemonUrl');
    _log('Solicitando especie: $speciesUrl');

    final responses = await Future.wait([
      _getJson(pokemonUrl),
      _getJson(speciesUrl),
    ]);

    final pokemon = responses[0];
    final species = responses[1];

    _log('RESPUESTAS PRINCIPALES OK');
    _log('Pokemon keys: ${pokemon.keys.join(', ')}');
    _log('Species keys: ${species.keys.join(', ')}');

    // CRIES
    _log('PROCESANDO CRIES');

    final rawCries = pokemon['cries'];

    _log('Cries raw: $rawCries');

    final cries = PokemonCryDto.fromJson(
      rawCries is Map ? Map<String, dynamic>.from(rawCries) : null,
    );

    _log('Cries DTO creado correctamente');

    // GENDER SPRITES
    _log('PROCESANDO GENDER SPRITES');

    final rawSprites = _asMap(pokemon['sprites']);

    _log('Sprites keys: ${rawSprites.keys.join(', ')}');

    final genderSprites = <String, String?>{
      'female_front_default': rawSprites['front_female'] as String?,
      'female_back_default': rawSprites['back_female'] as String?,
      'female_front_shiny': rawSprites['front_shiny_female'] as String?,
      'female_back_shiny': rawSprites['back_shiny_female'] as String?,
    };

    _log('Gender sprites: $genderSprites');

    // GAME SPRITES
    _log('PROCESANDO GAME SPRITES');

    final rawVersions = _asMap(rawSprites['versions']);
    final gameSprites = <PokemonGameSpriteDto>[];

    _log('Generaciones encontradas: ${rawVersions.keys.toList()}');

    for (final generationEntry in rawVersions.entries) {
      final generationKey = generationEntry.key;
      final generationData = _asMap(generationEntry.value);

      _log(
        'Generación: $generationKey | '
            'Juegos: ${generationData.keys.toList()}',
      );

      for (final gameEntry in generationData.entries) {
        final gameData = _asMap(gameEntry.value);

        if (gameData.isEmpty) {
          _log('SPRITE WARNING: ${gameEntry.key} está vacío.');
          continue;
        }

        try {
          final dto = PokemonGameSpriteDto.fromJson(
            generationKey: generationKey,
            generationName: _generationLabel(generationKey),
            gameKey: gameEntry.key,
            json: gameData,
          );

          gameSprites.add(dto);

          _log(
            'SPRITE OK: ${dto.generationName} / ${gameEntry.key}',
          );
        } catch (error, stackTrace) {
          _logError(
            'Error creando sprite DTO: '
                '$generationKey / ${gameEntry.key}',
            error,
            stackTrace,
          );
          rethrow;
        }
      }
    }

    _log('TOTAL GAME SPRITES: ${gameSprites.length}');

    // GAME APPEARANCES
    _log('PROCESANDO GAME APPEARANCES');

    final rawGameIndices = pokemon['game_indices'];
    final rawFlavorTexts = species['flavor_text_entries'];

    final gameAppearances = <PokemonGameAppearanceDto>[];

    _log(
      'Game indices: '
          '${rawGameIndices is List ? rawGameIndices.length : 'NO ES LISTA'}',
    );

    _log(
      'Flavor text entries: '
          '${rawFlavorTexts is List ? rawFlavorTexts.length : 'NO ES LISTA'}',
    );

    if (rawGameIndices is List) {
      for (final item in rawGameIndices) {
        if (item is! Map) continue;

        final versionUrl = _resourceUrl(item['version']);
        final versionName = _readName(item['version']);
        final versionId = _resourceId(versionUrl);
        final gameIndex = item['game_index'];

        _log(
          'GAME INDEX: version=$versionName | '
              'versionId=$versionId | gameIndex=$gameIndex',
        );

        if (versionUrl == null ||
            versionId == null ||
            versionName.isEmpty ||
            gameIndex is! int) {
          _log('GAME INDEX SKIPPED: datos incompletos.');
          continue;
        }

        try {
          final metadata = await _versionMetadata(versionUrl);

          final entries = rawFlavorTexts is List
              ? rawFlavorTexts
              : const <dynamic>[];

          final flavorEs = _flavorText(entries, versionName, 'es');
          final flavorEn = _flavorText(entries, versionName, 'en');

          _log(
            'FLAVOR TEXT: $versionName | '
                'ES=${flavorEs != null} | EN=${flavorEn != null}',
          );

          gameAppearances.add(
            PokemonGameAppearanceDto(
              versionId: versionId,
              versionName: versionName,
              gameIndex: gameIndex,
              generationId: metadata.generationId,
              generationName: metadata.generationName,
              versionGroupId: metadata.versionGroupId,
              versionGroupName: metadata.versionGroupName,
              regionName: metadata.regionName,
              flavorTextEs: flavorEs,
              flavorTextEn: flavorEn,
            ),
          );

          _log('APPEARANCE OK: $versionName');
        } catch (error, stackTrace) {
          _logError(
            'Error procesando appearance: $versionName',
            error,
            stackTrace,
          );
          rethrow;
        }
      }
    }

    // REMOVE DUPLICATES
    _log('ELIMINANDO APARICIONES DUPLICADAS');

    final uniqueAppearances = <int, PokemonGameAppearanceDto>{};

    for (final appearance in gameAppearances) {
      uniqueAppearances[appearance.versionId] = appearance;
    }

    _log(
      'APPEARANCES: ${gameAppearances.length} originales | '
          '${uniqueAppearances.length} únicas',
    );

    // FINAL DTO
    _log('CONSTRUYENDO SUPPLEMENT DTO');

    final result = PokemonDetailSupplementDto(
      gameAppearances: uniqueAppearances.values.toList(growable: false),
      gameSprites: gameSprites,
      cries: cries,
      genderSprites: genderSprites,
    );

    stopwatch.stop();

    _log('========================================');
    _log('SUPPLEMENT COMPLETADO');
    _log('Pokemon ID: $pokemonId');
    _log('Game appearances: ${result.gameAppearances.length}');
    _log('Game sprites: ${result.gameSprites.length}');
    _log('Gender sprites: ${result.genderSprites.length}');
    _log('Tiempo total: ${stopwatch.elapsedMilliseconds}ms');
    _log('========================================');

    return result;
  } catch (error, stackTrace) {
    stopwatch.stop();

    _logError(
      'fetchSupplement FALLÓ para pokemonId=$pokemonId, '
          'speciesId=$speciesId después de '
          '${stopwatch.elapsedMilliseconds}ms',
      error,
      stackTrace,
    );

    rethrow;
  }
}
}
