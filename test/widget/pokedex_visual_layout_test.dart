import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/connectivity/connection_status.dart';
import 'package:pokedex/core/di/core_providers.dart';
import 'package:pokedex/core/widgets/pokedex_panel.dart';
import 'package:pokedex/features/favorites/presentation/providers/favorites_providers.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_filter_sheet.dart';
import 'package:pokedex/features/trivia/presentation/pages/trivia_page.dart';

void main() {
  const pokemon = Pokemon(
    id: 25,
    name: 'pikachu',
    shinyUrl: 'https://example.com/shiny.png',
    types: [PokemonType(name: 'electric')],
  );

  void narrowScreen(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  testWidgets('trivia y filtros usan paneles Pokédex a 320 px', (tester) async {
    narrowScreen(tester);
    for (final screen in <Widget>[
      const TriviaPage(),
      const PokemonFilterSheet(),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pokemonCatalogProvider.overrideWith(
              (ref) => Stream.value([pokemon]),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: screen),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PokedexPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('shiny y compartir caben en la tarjeta en tema oscuro', (
    tester,
  ) async {
    narrowScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceConnectionProvider.overrideWith(
            (ref) => Stream.value(ConnectionStatus.offline),
          ),
          favoriteIdsProvider.overrideWith((ref) => Stream.value({25})),
          pokemonDetailProvider(25)
              .overrideWith((ref) => Stream.value(pokemon)),
          pokemonCatalogProvider.overrideWith((ref) => Stream.value([pokemon])),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const PokemonDetailPage(pokemonId: 25),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byTooltip('Mostrar shiny'), findsOneWidget);
    expect(find.byTooltip('Compartir tarjeta'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
