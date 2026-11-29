import 'pokemon_type.dart';

class PokemonForm {
  final int id;
  final String name;
  final String? formName;
  final String? imageUrl;
  final String? shinyUrl;
  final List<PokemonType> types;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;
  final int formOrder;
  final int? versionGroupId;

  const PokemonForm({
    required this.id,
    required this.name,
    this.formName,
    this.imageUrl,
    this.shinyUrl,
    this.types = const [],
    this.isDefault = false,
    this.isMega = false,
    this.isBattleOnly = false,
    this.formOrder = 0,
    this.versionGroupId,
  });
}
