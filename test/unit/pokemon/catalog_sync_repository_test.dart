import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/errors/app_failure.dart';
import 'package:pokedex/core/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_supplement_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/models/pokemon_detail_dto.dart';
import 'package:pokedex/features/pokemon/data/models/pokemon_dto.dart';
import 'package:pokedex/features/pokemon/data/repositories/catalog_sync_repository.dart';
import 'package:pokedex/core/database/daos/sync_metadata_dao.dart';

class FakePokemonRemoteDataSource implements PokemonRemoteDataSource {
  final offsets = <int>[];
  int? failingOffset;
  Completer<void>? firstPage;

  @override
  Future<List<PokemonDto>> fetchCatalog({
    required int limit,
    required int offset,
  }) async {
    offsets.add(offset);
    if (offset == failingOffset) throw StateError('Servicio caído');
    if (offset == 0) await firstPage?.future;
    if (offset != 0) {
      return [];
    }

    return const [
      PokemonDto(
        id: 25,
        speciesId: 25,
        speciesName: 'pikachu',
        name: 'pikachu',
        imageUrl: null,
        types: [PokemonTypeDto(id: 13, name: 'electric', slot: 1)],
        isDefault: true,
      ),
    ];
  }

  @override
  Future<PokemonDetailDto?> fetchDetail({required int id}) {
    throw UnsupportedError('Este escenario solo consulta el catálogo local.');
  }
}

void main() {
  group('Sincronización del catálogo', () {
    late AppDatabase database;
    late CatalogSyncRepository repository;
    late FakePokemonRemoteDataSource remote;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      final coordinator = SyncCoordinator();
      final client = MockClient((request) {
        throw StateError('Solicitud REST inesperada: ${request.url}');
      });
      addTearDown(coordinator.dispose);
      addTearDown(client.close);

      remote = FakePokemonRemoteDataSource();
      repository = CatalogSyncRepository(
        remote: remote,
        local: DriftPokemonLocalDataSource(database),
        syncMetadataDao: SyncMetadataDao(database),
        supplementRemote: PokeApiSupplementRemoteDataSource(client),
        coordinator: coordinator,
      );
    });

    tearDown(() async {
      await database.close();
    });

    test('guarda un Pokemon en SQLite', () async {
      await repository.syncPage(limit: 20, offset: 0);

      final pokemons = await database.select(database.pokemons).get();

      expect(pokemons.length, 1);
      expect(pokemons.first.id, 25);
      expect(pokemons.first.name, 'pikachu');
    });

    test('no duplica Pokemon al sincronizar dos veces', () async {
      await repository.syncPage(limit: 20, offset: 0);
      await repository.syncPage(limit: 20, offset: 0);

      final pokemons = await database.select(database.pokemons).get();

      final types = await database.select(database.pokemonTypes).get();

      expect(pokemons.length, 1);
      expect(types.length, 1);
    });

    test('registra metadatos de sincronizacion', () async {
      await repository.syncPage(limit: 20, offset: 0);

      final metadata = await database.select(database.syncMetadata).get();

      expect(metadata.length, 1);
      expect(metadata.first.status, 'completed');
      expect(metadata.first.lastSuccessAt, isNotNull);
    });

    test('registra la pagina descargada', () async {
      await repository.syncPage(limit: 20, offset: 0);

      final pages = await database.select(database.catalogPages).get();

      expect(pages.length, 1);
      expect(pages.first.offset, 0);
      expect(pages.first.returnedCount, 1);
    });

    test('sincroniza una pagina vacia sin errores', () async {
      await repository.syncPage(limit: 20, offset: 20);

      final pokemons = await database.select(database.pokemons).get();

      final pages = await database.select(database.catalogPages).get();

      expect(pokemons, isEmpty);
      expect(pages.length, 1);
      expect(pages.first.returnedCount, 0);
    });

    test('repara el catálogo y conserva el detalle y el favorito', () async {
      await repository.syncAll(restart: true);
      await database.favoriteDao.toggle(25);
      await database
          .update(database.pokemons)
          .write(
            const PokemonsCompanion(name: Value('alterado'), height: Value(4)),
          );
      await database.delete(database.pokemonTypes).go();

      await repository.syncAll(restart: true);

      final pokemon = await database.pokemonDao.getById(25);
      final type = await database.select(database.pokemonTypes).getSingle();
      expect(pokemon?.name, 'pikachu');
      expect(pokemon?.height, 4);
      expect(type.typeId, 13);
      expect(await database.favoriteDao.watchIsFavorite(25).first, isTrue);
    });

    test(
      'comparte la sincronización y reanuda desde la página fallida',
      () async {
        remote.firstPage = Completer<void>();
        remote.failingOffset = 1;
        final first = repository.syncAll(pageSize: 1, restart: true);
        final second = repository.syncAll(pageSize: 1, restart: true);
        expect(identical(first, second), isTrue);
        remote.firstPage!.complete();
        await expectLater(
          first,
          throwsA(
            isA<UnknownFailure>().having(
              (failure) => failure.cause,
              'causa',
              isA<StateError>(),
            ),
          ),
        );
        expect(remote.offsets, [0, 1]);

        remote.failingOffset = null;
        await repository.syncAll(pageSize: 1, restart: true);
        expect(remote.offsets, [0, 1, 1]);
        expect(await database.select(database.pokemons).get(), hasLength(1));
      },
    );
  });

  test('persiste el favorito tras reabrir SQLite y permite quitarlo', () async {
    final dir = Directory.systemTemp.createTempSync('pokedex-favorites-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/pokedex.sqlite');
    final first = AppDatabase(NativeDatabase(file));
    try {
      await DriftPokemonLocalDataSource(first).saveCatalogPage(
        pokemons: await FakePokemonRemoteDataSource().fetchCatalog(
          limit: 50,
          offset: 0,
        ),
        limit: 50,
        offset: 0,
      );
      await first.favoriteDao.toggle(25);
    } finally {
      await first.close();
    }

    final reopened = AppDatabase(NativeDatabase(file));
    try {
      expect(await reopened.favoriteDao.watchIsFavorite(25).first, isTrue);
      await reopened.favoriteDao.toggle(25);
      expect(await reopened.favoriteDao.watchIsFavorite(25).first, isFalse);
    } finally {
      await reopened.close();
    }
  });
}
