import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/orientation/landscape_pokedex_screen.dart';
import 'package:pokedex/app/orientation/orientation_pokeball_shell.dart';
import 'package:pokedex/app/orientation/widgets/advanced/gender_sprites_panel.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/connectivity/connection_status.dart';
import 'package:pokedex/core/di/core_providers.dart';
import 'package:pokedex/features/pokemon/di/pokemon_dependencies.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_cry.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_game_appearance.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_game_sprite.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_species_info.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_stat.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_providers.dart';

void main() {
  testWidgets(
    'conserva el estado al rotar y permite buscar, ver sprites y reproducir sonidos',
    (tester) async {
      const audioChannel = MethodChannel('xyz.luan/audioplayers');
      const codec = StandardMethodCodec();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final audioMethods = <String>[];
      messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global/events'),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(audioChannel, (call) async {
        audioMethods.add(call.method);
        if (call.arguments case {'playerId': final String playerId}) {
          final eventName = 'xyz.luan/audioplayers/events/$playerId';
          if (call.method == 'create') {
            messenger.setMockMethodCallHandler(
              MethodChannel(eventName),
              (_) async => null,
            );
          } else if (call.method == 'setSourceUrl') {
            await messenger.handlePlatformMessage(
              eventName,
              codec.encodeSuccessEnvelope({
                'event': 'audio.onPrepared',
                'value': true,
              }),
              (_) {},
            );
          }
        }
        return call.method == 'getCurrentPosition' ? 0 : null;
      });

      final portraitFocus = FocusNode();
      final portraitText = TextEditingController();
      final textScale = ValueNotifier(1.0);
      addTearDown(textScale.dispose);
      addTearDown(portraitFocus.dispose);
      addTearDown(portraitText.dispose);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      const bulbasaur = Pokemon(id: 1, name: 'bulbasaur');
      const pikachu = Pokemon(id: 25, name: 'pikachu');
      const localDetail = Pokemon(
        id: 25,
        name: 'pikachu',
        speciesName: 'Pokémon Ratón',
        height: 4,
        weight: 60,
        femaleFrontDefaultUrl: 'https://example.test/female.png',
        types: [PokemonType(name: 'electric')],
        stats: [PokemonStat(name: 'special-defense', baseValue: 50)],
        speciesInfo: PokemonSpeciesInfo(
          speciesId: 25,
          generationId: 1,
          genderRate: 4,
          hasGenderDifferences: true,
          eggGroups: ['field', 'fairy'],
        ),
        cries: PokemonCry(latestUrl: 'https://example.com/cry.ogg'),
        gameAppearances: [
          PokemonGameAppearance(
            versionId: 1,
            versionName: 'red',
            generationId: 1,
          ),
        ],
        gameSprites: [
          PokemonGameSprite(
            gameKey: 'red',
            gameName: 'red',
            generationKey: 'generation-i',
            generationName: 'generation-i',
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            serviceConnectionProvider.overrideWith(
              (ref) => Stream.value(ConnectionStatus.offline),
            ),
            connectionStatusProvider.overrideWithValue(
              const AsyncData(ConnectionStatus.offline),
            ),
            lastCatalogSyncProvider.overrideWith(
              (ref) => const Stream<DateTime?>.empty(),
            ),
            pokemonCatalogProvider.overrideWith(
              (ref) => Stream.value([bulbasaur, pikachu]),
            ),
            pokemonDetailProvider(1)
                .overrideWith((ref) => Stream.value(bulbasaur)),
            pokemonDetailProvider(25)
                .overrideWith((ref) => Stream.value(localDetail)),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            builder: (context, child) {
              return ValueListenableBuilder<double>(
                valueListenable: textScale,
                child: child,
                builder: (context, scale, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
              );
            },
            home: OrientationPokeballShell(
              portrait: Scaffold(
                body: TextField(
                  focusNode: portraitFocus,
                  controller: portraitText,
                ),
              ),
              landscape: const LandscapePokedexScreen(),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'texto conservado');
      expect(portraitFocus.hasFocus, isTrue);
      tester.view.physicalSize = const Size(820, 440);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(portraitFocus.canRequestFocus, isFalse);
      expect(portraitFocus.hasFocus, isFalse);
      expect(find.text('REGISTRO #001'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '25');
      await tester.pump();
      await tester.tap(find.text('#025'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('REGISTRO #025'), findsOneWidget);
      expect(find.text('Pokémon Ratón'), findsOneWidget);

      tester.view.physicalSize = const Size(568, 320);
      textScale.value = 2;
      await tester.pump();
      expect(tester.takeException(), isNull);

      final genderPanel = find.byType(GenderSpritesPanel);
      final genderShiny = find.descendant(
        of: genderPanel,
        matching: find.widgetWithText(ChoiceChip, 'Shiny'),
      );
      await tester.ensureVisible(genderShiny);
      await tester.pump();
      expect(tester.widget<ChoiceChip>(genderShiny).onSelected, isNull);

      final playButton = find
          .ancestor(of: find.text('LATEST'), matching: find.byType(InkWell))
          .first;
      await tester.ensureVisible(playButton);
      await tester.pump();
      final audioTarget = tester.getSize(playButton);
      expect(audioTarget.width, greaterThanOrEqualTo(48));
      expect(audioTarget.height, greaterThanOrEqualTo(48));
      await tester.tap(playButton);
      await tester.pump();
      expect(audioMethods, containsAllInOrder(['setSourceUrl', 'resume']));
      await tester.tap(playButton);
      await tester.pump();
      expect(audioMethods, contains('stop'));

      await tester.ensureVisible(find.text('Red'));
      await tester.pump();
      final spriteButton = find.byTooltip('Mostrar sprites de red').first;
      await tester.ensureVisible(spriteButton);
      await tester.pump();
      final spriteTarget = tester.getSize(spriteButton);
      expect(spriteTarget.width, greaterThanOrEqualTo(48));
      expect(spriteTarget.height, greaterThanOrEqualTo(48));
      await tester.tap(spriteButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final spritesDialog = find.byType(AlertDialog);
      expect(spritesDialog, findsOneWidget);
      final gameShiny = find.descendant(
        of: spritesDialog,
        matching: find.widgetWithText(ChoiceChip, 'Shiny'),
      );
      await tester.tap(gameShiny);
      await tester.pump();
      expect(tester.widget<ChoiceChip>(gameShiny).selected, isTrue);
      await tester.tap(find.text('Cerrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AlertDialog), findsNothing);
      tester.view.physicalSize = const Size(400, 800);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.text('texto conservado'), findsOneWidget);
      expect(portraitFocus.canRequestFocus, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
