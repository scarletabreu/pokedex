import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/app.dart';
import 'package:pokedex/core/connectivity/connection_status.dart';
import 'package:pokedex/core/database/app_database.dart' show AppDatabase;
import 'package:pokedex/core/di/core_providers.dart';
import 'package:pokedex/core/di/database_providers.dart';
import 'package:pokedex/features/favorites/di/favorites_dependencies.dart';
import 'package:pokedex/features/favorites/presentation/pages/favorites_page.dart';
import 'package:pokedex/features/pokemon/di/pokemon_dependencies.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_catalog_page.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/features/settings/di/settings_dependencies.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/presentation/pages/settings_page.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_result.dart';
import 'package:pokedex/features/trivia/presentation/providers/trivia_game_notifier.dart';

void main() {
  testWidgets('navega sin conexión y conserva la búsqueda al 200 %', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    const pokemon = Pokemon(id: 25, name: 'pikachu');

    Future<void> pumpRoute() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          appearanceProvider.overrideWith(
            (ref) => Stream.value(AppAppearance.light),
          ),
          serviceConnectionProvider.overrideWith(
            (ref) => Stream.value(ConnectionStatus.offline),
          ),
          connectionStatusProvider.overrideWithValue(
            const AsyncData(ConnectionStatus.offline),
          ),
          lastCatalogSyncProvider.overrideWith((ref) => Stream.value(null)),
          favoriteIdsProvider.overrideWith((ref) => Stream.value({25})),
          triviaRankingProvider.overrideWith(
            (ref) => Stream.value([
              TriviaResult(
                correctAnswers: 1,
                totalQuestions: 5,
                durationSeconds: 20,
                playedAt: DateTime(2025, 1, 1),
                english: false,
              ),
            ]),
          ),
          triviaAchievementsProvider.overrideWith(
            (ref) => Stream.value({'first-100'}),
          ),
          pokemonCatalogProvider.overrideWith((ref) => Stream.value([pokemon])),
          pokemonDetailProvider(25)
              .overrideWith((ref) => Stream.value(pokemon)),
        ],
        child: const MainApp(),
      ),
    );

    await pumpRoute();
    final search = find.byType(TextField);
    await tester.enterText(search, 'pika');
    await pumpRoute();

    await tester.tap(find.text('Pikachu'));
    await pumpRoute();
    expect(find.byType(PokemonDetailPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpRoute();
    expect(find.byType(PokemonCatalogPage), findsOneWidget);
    expect(tester.widget<TextField>(search).controller?.text, 'pika');

    await tester.tap(find.byTooltip('Favoritos'));
    await pumpRoute();
    expect(find.byType(FavoritesPage), findsOneWidget);
    expect(find.text('Pikachu'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpRoute();

    await tester.tap(find.byTooltip('Ajustes'));
    await pumpRoute();
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<AppAppearance>));
    await pumpRoute();
    expect(find.text('Azul nocturno'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpRoute();
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpRoute();
    expect(tester.widget<TextField>(search).controller?.text, 'pika');

    await tester.tap(find.byTooltip('Trivia'));
    await pumpRoute();
    await tester.ensureVisible(find.text('Clasificación'));
    await tester.tap(find.text('Clasificación'));
    await pumpRoute();
    expect(find.text('100 puntos'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpRoute();
    await tester.ensureVisible(find.text('Logros'));
    await tester.tap(find.text('Logros'));
    await pumpRoute();
    expect(find.text('Primer acierto'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await pumpRoute();
    await tester.binding.handlePopRoute();
    await pumpRoute();
    expect(tester.widget<TextField>(search).controller?.text, 'pika');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
