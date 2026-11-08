class PokemonForm {
  final int id;
  final String name;
  final String? formName;
  final String? imageUrl;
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
    this.isDefault = false,
    this.isMega = false,
    this.isBattleOnly = false,
    this.formOrder = 0,
    this.versionGroupId,
  });
}
