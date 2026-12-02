# ADR 0001 · Reintentos remotos con backoff

## Estado

Aceptada. Describe la política implementada en la aplicación.

## Contexto

La sincronización usa GraphQL para el catálogo y el detalle base, y REST para los datos complementarios. Los fallos temporales pueden resolverse durante una misma sincronización. Los datos ya guardados siguen disponibles mientras se espera.

## Decisión

El coordinador permite hasta cuatro intentos totales para cada operación remota de sincronización. Tras un fallo recuperable y para el reintento número `n` (desde 1), calcula:

1. Espera nominal de `min(30 s, 2 s × 2^(n−1))`. Las tres esperas nominales de la política actual son 2, 4 y 8 segundos.
2. Multiplica la espera por `1 + (2U − 1) × 0,2`, donde `U` es uniforme en `[0, 1)`. Redondea a microsegundos y vuelve a aplicar el máximo de 30 segundos.
3. Si una respuesta HTTP 429 indica un `Retry-After` mayor que la espera calculada, usa el valor del servidor con un máximo de 60 segundos. Admite segundos o fecha HTTP. Una fecha vencida equivale a cero y un valor ilegible se ignora. El jitter se aplica solo al backoff calculado.

Son recuperables los fallos de red, los timeouts, HTTP 429, los fallos de servidor sin estado o con estado 500 o superior y las respuestas GraphQL con datos parciales y errores. La aplicación descarta esas respuestas parciales antes de persistirlas. Los demás estados HTTP inferiores a 500, los recursos ausentes, las respuestas inválidas, los errores GraphQL sin datos y los fallos desconocidos terminan el intento.

La espera inicial de 2 segundos permite recuperarse pronto de fallos breves. El aumento hasta 4 y 8 segundos limita la presión tras fallos repetidos, y el jitter dispersa los reintentos de distintos clientes. El máximo de cuatro intentos y los límites de espera acotan el tiempo de cada ejecución. La indicación del servidor puede ampliar esa espera para evitar volver a solicitar datos antes de que se levante el límite de tasa.

## Alternativas consideradas

- Intervalo fijo. Requiere elegir entre reaccionar rápido y aliviar un servicio que falla de forma persistente.
- Reintentos ilimitados. Mantienen una operación pendiente durante un tiempo indefinido e incrementan la carga sobre el servicio.
- Aplicar la misma política al catálogo completo. Volvería a recorrer etapas ya completadas por fallos de una sola solicitud.

## Consecuencias

El coordinador conserva la operación en curso durante el backoff y emite fases de error y espera. Una vez agotados sus intentos, el fallo se propaga. La puerta de arranque tiene una recuperación distinta de la sincronización completa, con pausa fija de 30 segundos, hasta tres reintentos cuando sigue en línea y verificación periódica cada cinco minutos. El límite local de 60 segundos puede acortar una espera de servidor superior a ese valor.

## Implementación relacionada

- [Política y parámetros](../../lib/core/sync/retry_policy.dart) y [configuración de sincronización](../../lib/core/sync/sync_policy.dart).
- [Clasificación de fallos](../../lib/core/errors/app_failure.dart) y [lectura de errores GraphQL y de Retry-After](../../lib/core/errors/exception_mapper.dart).
- [Cliente REST de datos complementarios](../../lib/features/pokemon/data/datasources/pokemon_supplement_remote_datasource.dart), [coordinador](../../lib/core/sync/sync_coordinator.dart) y [puerta de arranque](../../lib/app/startup/startup_sync_gate.dart).
