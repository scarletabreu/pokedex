import 'dart:ui' show Tristate;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/orientation/widgets/advanced/game_appearances/game_sprites_dialog.dart';
import 'package:pokedex/app/orientation/widgets/advanced/pokemon_explorer_list.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/widgets/pokedex_app_bar.dart';
import 'package:pokedex/core/widgets/pokedex_scaffold.dart';
import 'package:pokedex/core/widgets/pokemon_type_style.dart';
import 'package:pokedex/features/favorites/di/favorites_dependencies.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_game_sprite.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_card.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_filter_sheet.dart';
import 'package:pokedex/features/trivia/presentation/pages/trivia_page.dart';

void main() {
  const pokemon = Pokemon(
    id: 10100,
    name: 'venusaur-mega-extended-name',
    types: [
      PokemonType(name: 'electric'),
      PokemonType(name: 'flying'),
    ],
  );

  void viewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Widget app(Widget home) => ProviderScope(
    overrides: [
      favoriteIdsProvider.overrideWith((ref) => Stream.value({})),
      pokemonCatalogProvider.overrideWith((ref) => Stream.value([pokemon])),
    ],
    child: MaterialApp(theme: AppTheme.light, home: home),
  );

  testWidgets('encabezado, tarjeta y favorito son accesibles al 200 %', (
    tester,
  ) async {
    viewport(tester, const Size(320, 640));
    final semantics = tester.ensureSemantics();
    try {
      var opened = false;
      await tester.pumpWidget(
        app(
          PokedexScaffold(
            title: 'Pokédex',
            actions: [
              for (final label in ['Favoritos', 'Trivia', 'Ajustes'])
                PokedexIconButton(
                  icon: Icons.star,
                  tooltip: label,
                  onPressed: () {},
                ),
            ],
            body: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                SizedBox(
                  height: 320,
                  child: PokemonCard(
                    pokemon: pokemon,
                    onTap: () => opened = true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.getSemantics(find.text('POKÉDEX')).label,
        contains('Pokédex'),
      );
      expect(find.byTooltip('Agregar a favoritos'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(find.text('Venusaur mega extended name'));
      expect(opened, isTrue);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('trivia y filtros admiten texto al 200 % en portrait', (
    tester,
  ) async {
    viewport(tester, const Size(320, 640));
    await tester.pumpWidget(app(const TriviaPage()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Español'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(app(const Scaffold(body: PokemonFilterSheet())));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.text('Todas las generaciones'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Todas las generaciones'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explorador landscape expone selección al 200 %', (tester) async {
    viewport(tester, const Size(568, 320));
    final semantics = tester.ensureSemantics();
    try {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      Pokemon? selected;
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 190,
                child: PokemonExplorerList(
                  pokemons: const [pokemon],
                  selectedId: pokemon.id,
                  searchController: controller,
                  onSearch: (_) {},
                  onSelect: (value) => selected = value,
                ),
              ),
            ),
          ),
        ),
      );
      final row = find.bySemanticsLabel(RegExp('Venusaur mega extended name'));
      expect(
        tester.getSemantics(row).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      final name = find.text('Venusaur mega extended name');
      await Scrollable.ensureVisible(tester.element(name), alignment: 0.5);
      await tester.pump();
      await tester.tap(name);
      expect(selected, pokemon);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('diálogo de sprites sigue desplazable y se cierra al 200 %', (
    tester,
  ) async {
    viewport(tester, const Size(568, 320));
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const GameSpritesDialog(
                    title: 'Pokémon en varios juegos',
                    sprites: [
                      PokemonGameSprite(
                        generationKey: 'generation-i',
                        generationName: 'Primera generación',
                        gameKey: 'red-blue',
                        gameName: 'red-and-blue-long-label',
                      ),
                    ],
                  ),
                ),
                child: const Text('Mostrar sprites'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mostrar sprites'));
      await tester.pumpAndSettle();
      expect(find.byType(Scrollable), findsWidgets);
      expect(find.text('Cerrar').hitTestable(), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(GameSpritesDialog), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  test('el texto de los tipos tiene contraste WCAG AA', () {
    for (final type in pokemonTypeNamesEs.keys) {
      final background = PokemonTypeStyle.colorOf(type);
      final foreground = PokemonTypeStyle.onColor(background);
      final luminances = [
        foreground.computeLuminance(),
        background.computeLuminance(),
      ]..sort();
      expect(
        (luminances.last + 0.05) / (luminances.first + 0.05),
        greaterThanOrEqualTo(4.5),
        reason: type,
      );
    }
  });
}
