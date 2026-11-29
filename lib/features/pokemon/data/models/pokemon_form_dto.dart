class PokemonFormDto {
  final String? imageUrl;
  final String? shinyUrl;
  final List<String> types;
  final int id;
  final int pokemonId;
  final String name;
  final String? formName;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;
  final int formOrder;
  final int? versionGroupId;

  const PokemonFormDto({
    this.imageUrl,
    this.shinyUrl,
    this.types = const [],
    required this.id,
    required this.pokemonId,
    required this.name,
    this.formName,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    required this.formOrder,
    this.versionGroupId,
  });

  factory PokemonFormDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final pokemonId = json['pokemon_id'];
    final name = json['name'];
    final formName = json['form_name'];
    final isDefault = json['is_default'];
    final isMega = json['is_mega'];
    final isBattleOnly = json['is_battle_only'];
    final formOrder = json['form_order'];
    final versionGroupId = json['version_group_id'];

    if (id is! int ||
        id <= 0 ||
        pokemonId is! int ||
        pokemonId <= 0 ||
        name is! String ||
        name.trim().isEmpty ||
        (formName != null && formName is! String) ||
        isDefault is! bool ||
        isMega is! bool ||
        isBattleOnly is! bool ||
        formOrder is! int ||
        (versionGroupId != null && versionGroupId is! int)) {
      throw const FormatException('Datos de forma Pokémon inválidos.');
    }

    final sprites = (json['pokemonformsprites'] as List?) ?? [];
    final sprite = sprites.firstOrNull as Map?;
    final types = (json['pokemonformtypes'] as List?) ?? [];

    return PokemonFormDto(
      imageUrl: sprite?['normal'] as String?,
      shinyUrl: sprite?['shiny'] as String?,
      types: [for (final row in types) row['type']['name'] as String],
      id: id,
      pokemonId: pokemonId,
      name: name,
      formName: formName as String?,
      isDefault: isDefault,
      isMega: isMega,
      isBattleOnly: isBattleOnly,
      formOrder: formOrder,
      versionGroupId: versionGroupId as int?,
    );
  }
}
