# ADR 0002 · Coordinación y deduplicación de sincronización

## Estado

Aceptada. Describe la coordinación implementada en la aplicación.

## Contexto

El arranque, una reconexión, una verificación periódica y las pantallas que consultan un detalle pueden activar trabajo de sincronización. Repetirlo a la vez aumentaría las solicitudes y las escrituras locales.

## Decisión

La exclusión lógica de cada operación se implementa en memoria, con alcance por instancia. En condiciones normales la composición de Riverpod comparte un coordinador y un repositorio por contenedor. Las operaciones con claves diferentes pueden ejecutarse en paralelo.

| Capa | Identidad y alcance | Comportamiento ante otra llamada | Liberación |
| --- | --- | --- | --- |
| `InitialCatalogSyncController` | Bandera `_running` por controlador, para la resincronización de arranque | Retorna de inmediato. El llamador puede observar el estado del controlador | Restablece la bandera en `finally` tras éxito o error |
| `CatalogSyncRepository.syncAll` | Una operación de catálogo por instancia de repositorio | Comparte el resultado en curso con el tamaño de página y la opción de reinicio de la primera llamada | Limpia `_catalogSync` y notifica actividad en `whenComplete` |
| `CatalogSyncRepository.syncPage` | Par `(limit, offset)` | Comparte descarga y escritura de esa página | Elimina la entrada en `whenComplete` |
| `CatalogSyncRepository.syncPokemonDetail` | ID del Pokémon | Comparte la descarga base, los complementos y la escritura de ese detalle | Elimina la entrada y notifica actividad en `whenComplete` |
| `SyncCoordinator.run` | Claves `catalog_page:<limit>:<offset>`, `detail_fetch:<id>` y `supplement:<id>` | Comparte el resultado de la tarea remota y de sus reintentos, incluida la espera | Elimina la clave en `whenComplete` |

El controlador publica estado para la interfaz y captura los errores de la resincronización. El repositorio registra los fallos de catálogo completo y detalle en la base y propaga el fallo a sus llamadores. La limpieza de los futuros se ejecuta aunque se agoten los reintentos o falle una escritura. Los consumidores de una clave deben conservar un tipo de resultado coherente para poder compartir su futuro.

El cliente REST también usa un mapa propio por URL. Comparte peticiones al mismo recurso y conserva respuestas correctas durante la vida de la fuente de datos. Elimina las entradas fallidas para que los reintentos puedan volver a solicitar el recurso.

## Alternativas consideradas

- Mutex global con cola. Serializaría detalles independientes y haría esperar solicitudes distintas durante el backoff.
- Cola por clave. Ejecutaría secuencialmente duplicados que necesitan el mismo resultado.
- Confiar solo en las transacciones de Drift. Protege la consistencia de las escrituras, pero las descargas se duplicarían.

## Consecuencias

El repositorio deduplica el trabajo de extremo a extremo, y el coordinador se ocupa de las solicitudes remotas y sus políticas de reintento. Una continuación y un reinicio concurrentes de catálogo comparten la primera configuración. Para solicitar otra modalidad se espera a que termine la operación en curso. La exclusión vive en memoria y la protección de los datos persistidos depende de los límites transaccionales descritos en el [ADR 0003](0003-database-transactions.md).

## Implementación relacionada

- [Controlador de arranque](../../lib/app/startup/initial_catalog_sync_controller.dart) y [disparadores de arranque, red y verificación](../../lib/app/startup/startup_sync_gate.dart).
- [Repositorio de sincronización](../../lib/features/pokemon/data/repositories/catalog_sync_repository.dart), [coordinador](../../lib/core/sync/sync_coordinator.dart) y [fuente REST complementaria](../../lib/features/pokemon/data/datasources/pokemon_supplement_remote_datasource.dart).
