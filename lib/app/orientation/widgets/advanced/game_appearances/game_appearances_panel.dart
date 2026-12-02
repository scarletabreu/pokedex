import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/pokemon_type_style.dart';
import '../../../../../features/pokemon/domain/entities/pokemon_game_appearance.dart';
import '../../../../../features/pokemon/domain/entities/pokemon_game_sprite.dart';
import '../empty_advanced_info.dart';
import 'generation_appearance_section.dart';

class GameAppearancesPanel extends StatelessWidget {
  final List<PokemonGameAppearance> appearances;
  final List<PokemonGameSprite> sprites;

  const GameAppearancesPanel({
    super.key,
    required this.appearances,
    required this.sprites,
  });

  String _normalize(String value) {
    return value.toLowerCase().replaceAll('_', '-').trim();
  }

  String _generationKey(PokemonGameAppearance appearance) {
    if (appearance.generationName != null &&
        appearance.generationName!.isNotEmpty) {
      return _normalize(appearance.generationName!);
    }

    if (appearance.generationId != null) {
      return 'generation-${_generationRoman(appearance.generationId!)}';
    }

    return 'unknown';
  }

  String _generationRoman(int number) {
    const values = {
      1: 'i',
      2: 'ii',
      3: 'iii',
      4: 'iv',
      5: 'v',
      6: 'vi',
      7: 'vii',
      8: 'viii',
      9: 'ix',
    };

    return values[number] ?? '$number';
  }

  String _generationLabel(String key, List<PokemonGameAppearance> items) {
    final name = items.first.generationName;

    if (name != null && name.isNotEmpty) {
      return PokemonTypeStyle.capitalize(
        name.replaceAll('-', ' ').replaceAll('_', ' '),
      );
    }

    final id = items.first.generationId;
    return id == null ? 'Generación no identificada' : 'Generación $id';
  }

  List<PokemonGameSprite> _spritesForGeneration(
    String key,
    List<PokemonGameSprite> allSprites,
  ) {
    return allSprites.where((sprite) {
      return _normalize(sprite.generationKey) == key ||
          _normalize(sprite.generationName) == key;
    }).toList();
  }

  List<PokemonGameSprite> _spritesForGame(
    PokemonGameAppearance appearance,
    List<PokemonGameSprite> generationSprites,
  ) {
    final version = _normalize(appearance.versionName);
    final group = appearance.versionGroupName == null
        ? ''
        : _normalize(appearance.versionGroupName!);

    final matching = generationSprites.where((sprite) {
      final key = _normalize(sprite.gameKey);
      final name = _normalize(sprite.gameName);

      return key == version ||
          name == version ||
          (group.isNotEmpty && (key == group || name == group));
    }).toList();

    return matching.isNotEmpty ? matching : generationSprites;
  }

  @override
  Widget build(BuildContext context) {
    if (appearances.isEmpty) {
      return const EmptyAdvancedInfo(
        message: 'No hay apariciones en videojuegos guardadas.',
      );
    }

    final grouped = <String, List<PokemonGameAppearance>>{};

    for (final appearance in appearances) {
      grouped.putIfAbsent(_generationKey(appearance), () => []);
      grouped[_generationKey(appearance)]!.add(appearance);
    }

    final keys = grouped.keys.toList()
      ..sort((a, b) {
        final aId = grouped[a]!.first.generationId ?? 999;
        final bId = grouped[b]!.first.generationId ?? 999;
        return aId.compareTo(bId);
      });

    return Column(
      children: [
        for (final key in keys)
          GenerationAppearanceSection(
            title: _generationLabel(key, grouped[key]!),
            appearances: grouped[key]!,
            sprites: _spritesForGeneration(key, sprites),
            spriteMatcher: _spritesForGame,
          ),
      ],
    );
  }
}
