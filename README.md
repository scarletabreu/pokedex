# Pokédex

Pokédex móvil desarrollada con Flutter para el proyecto final de Desarrollo de Aplicaciones Móviles de la PUCMM. Consulta PokeAPI mediante GraphQL y guarda los datos en SQLite para que el catálogo, los favoritos y la trivia sigan disponibles sin conexión.

## Funcionalidades

- **Catálogo.** Búsqueda por nombre, número de Pokédex o tipo. Permite combinar varios tipos con filtros de favoritos y variantes, y ordenar por número o nombre.
- **Detalle.** Estadísticas, evoluciones, descripciones de habilidades y movimientos por versión y método de aprendizaje. Muestra debilidades, resistencias e inmunidades combinando los tipos del Pokémon.
- **Formas y tarjeta.** Selector de variantes, vista shiny cuando existe una imagen compatible y exportación de la tarjeta como PNG mediante la hoja de compartir del dispositivo.
- **Favoritos.** Agrega o quita Pokémon desde el catálogo y el detalle. La lista de favoritos se actualiza al instante y se conserva al cerrar la app.
- **Trivia.** Cinco preguntas en 60 segundos, en español e inglés, con clasificación local y tres logros. Cada acierto vale 100 puntos. Si una imagen no está en caché, el juego muestra una pista de número y tipo.
- **Apariencia.** Tema del sistema, claro, oscuro y azul nocturno. La preferencia se guarda en el dispositivo.

## Requisitos

- Flutter con Dart compatible con `^3.13.7`, según `pubspec.yaml`.
- Un dispositivo o emulador Android, o macOS con Xcode para ejecutar en iOS.
- Conexión a Internet para descargar dependencias y sincronizar el catálogo por primera vez.

## Instalación y ejecución

```bash
git clone https://github.com/scarletabreu/pokedex.git
cd pokedex
flutter doctor
flutter pub get
flutter devices
flutter run
```

Si hay varios dispositivos conectados, usa `flutter run -d <id>`. En el primer inicio, deja que se descargue el catálogo antes de probar el modo sin conexión. Abre con conexión los detalles y las imágenes que quieras consultar después. Para iniciar la trivia se necesitan al menos cinco Pokémon base elegibles guardados.

## Arquitectura

El proyecto se organiza por funcionalidad y conserva la separación entre presentación, dominio y datos.

| Capa | Responsabilidad |
| --- | --- |
| Presentación | Widgets Flutter, navegación con GoRouter y estado reactivo con Riverpod. |
| Dominio | Entidades, contratos de repositorios y casos de uso. |
| Datos | Consultas GraphQL, DTO, mapeadores, repositorios y persistencia con Drift. |

```text
lib/
├── app/          Arranque, rutas, orientación y tema
├── core/         Base de datos, conectividad, dependencias y widgets compartidos
└── features/
    ├── pokemon/  Catálogo, detalle y sincronización
    ├── favorites/
    ├── trivia/
    └── settings/
test/             Pruebas unitarias, de widgets y de integración
```

PokeAPI proporciona los datos de los Pokémon. El repositorio escribe en SQLite y Riverpod observa los cambios locales para actualizar la interfaz. Los favoritos, los resultados, los logros y la apariencia se guardan en el dispositivo.

## Sincronización y funcionamiento sin conexión

El catálogo se solicita por páginas de 50 registros ordenados por ID. Cada página se compara con los datos guardados y se aplica en una transacción. Si un nombre, tipo u otro campo sincronizado difiere de PokeAPI, la app actualiza el registro usando el mismo ID, lo que conserva la relación con los favoritos. La consulta del detalle también permite verificar el Pokémon que se está viendo.

La verificación se activa al iniciar con servicio disponible, al recuperar la conexión con PokeAPI y cada cinco minutos mientras la aplicación está montada. Cuando falla una verificación y el servicio sigue disponible, la app programa hasta tres reintentos con esperas de 2, 4 y 8 segundos. Las solicitudes concurrentes del mismo recurso comparten la operación en curso. La página pendiente de una verificación se conserva en memoria mientras vive el proceso. Al reiniciar la app, la verificación vuelve a comparar desde el inicio y el catálogo guardado sigue disponible.

El indicador distingue **En línea**, **Sin conexión**, **Servicio no disponible** y **Sincronizando**. Comprueba la disponibilidad de GraphQL además del estado de la red. Ajustes muestra cuándo terminó la última verificación del catálogo.

## Pruebas

```bash
flutter analyze
flutter test test/unit test/widget
flutter test test/integration/pokemon_graphql_test.dart
```

Las pruebas cubren la reparación del catálogo, la reanudación sin descargas duplicadas, la persistencia de favoritos y resultados, la migración de SQLite, los filtros y la interfaz a 320 px. La prueba de integración requiere Internet y verifica datos de detalle contra PokeAPI. En la última ejecución pasaron **20 pruebas** y el análisis estático quedó limpio.

## Limitaciones

- El catálogo y los detalles requieren una sincronización previa para estar disponibles sin conexión. Los sprites dependen de que el recurso exista y de que se haya guardado en caché.
- La vista shiny y los datos específicos de una forma dependen de lo que devuelve PokeAPI.
- La hoja nativa de compartir y la revisión visual en un teléfono físico quedan pendientes de validación.

## Créditos

- Datos e imágenes de Pokémon proporcionados por [PokeAPI](https://pokeapi.co/).
- Proyecto académico de Desarrollo de Aplicaciones Móviles de la PUCMM.
