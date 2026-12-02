# ADR 0003 · Límites de transacción en Drift

## Estado

Aceptada. Describe las transacciones explícitas de la aplicación.

## Contexto

La base local sirve el contenido disponible sin conexión y registra el avance de la sincronización. Las escrituras que representan un mismo cambio deben confirmarse juntas para preservar las relaciones entre filas y permitir reanudar la descarga desde una página válida.

## Decisión

| Operación | Tablas de Drift | Invariante |
| --- | --- | --- |
| `DriftPokemonLocalDataSource.saveCatalogPage` | `pokemons`, `pokemonSpecies`, `types`, `pokemonTypes`, `pokemonStats`, `pokemonImages`, `catalogPages`, `syncMetadata` | Los registros reparados, el cursor de progreso de la página y sus metadatos de éxito se confirman juntos. Una página vacía puede registrar su propio fin sin añadir Pokémon |
| `DriftPokemonLocalDataSource.savePokemonDetail` | `pokemons`, `pokemonSpecies`, `types`, `pokemonTypes`, `pokemonStats`, `pokemonImages`, `abilities`, `pokemonAbilities`, `moves`, `pokemonMoves`, `eggGroups`, `speciesEggGroups`, `pokemonGameAppearances`, `pokemonGameSprites`, `pokemonCries`, `evolutionLinks`, `pokemonForms` | La reparación de catálogo cuando corresponde, las actualizaciones del detalle y el reemplazo de relaciones se confirman juntos. El lote ordena inserciones de registros padre antes de las relaciones dependientes |
| `PokemonDao.upsertPokemons` | `pokemons` | El lote de inserciones o actualizaciones se aplica como una unidad |
| `FavoriteDao.toggle` | `favorites` | El borrado y la inserción condicional representan un único cambio de estado |
| `SyncMetadataDao.registerFailure` | `syncMetadata` | La lectura del contador y el incremento junto al error conservan el registro de fallos |
| `TriviaLocalDataSource.save` | `triviaResults`, `achievements`, `unlockedAchievements` | El resultado y los desbloqueos correspondientes se confirman juntos. Un logro ya desbloqueado conserva su fecha original |

Una excepción que sale de la operación revierte las escrituras de su transacción. Las peticiones GraphQL y REST se realizan antes de abrir la transacción de persistencia. Las escrituras autónomas de una sentencia, como añadir o quitar un favorito, guardar una preferencia o actualizar el estado global de catálogo, usan la atomicidad de esa sentencia. Las consultas de lectura tampoco abren una transacción explícita.

## Alternativas consideradas

- Escribir filas y marcadores de progreso por separado. Un fallo entre sentencias podría dejar una página marcada como completa con datos parciales o un detalle con relaciones ausentes.
- Mantener una transacción abierta durante la sincronización completa. Incluiría esperas de red y reintentos en el alcance de una escritura y descartaría el progreso de páginas que ya se habían guardado correctamente.

## Consecuencias

Las páginas se confirman de forma independiente. Si falla una página, se conserva el avance de las páginas confirmadas. El estado global del catálogo se escribe por separado del marcador de cada página. Los fallos de detalle se registran después de que se revierta la escritura local correspondiente, y el detalle previamente guardado sigue disponible.

## Implementación relacionada

- [Persistencia de catálogo y detalle](../../lib/features/pokemon/data/datasources/pokemon_local_datasource.dart) y [DAO de Pokémon](../../lib/core/database/daos/pokemon_dao.dart).
- [DAO de favoritos](../../lib/core/database/daos/favorite_dao.dart), [DAO de metadatos](../../lib/core/database/daos/sync_metadata_dao.dart) y [persistencia de trivia](../../lib/features/trivia/data/datasources/trivia_local_datasource.dart).
- [Definición de base y activación de claves foráneas](../../lib/core/database/app_database.dart).
