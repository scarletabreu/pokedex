class PokemonGameAppearanceDto {
  final int versionId;
  final String versionName;
  final int? gameIndex;
  final int? generationId;
  final String? generationName;
  final int? versionGroupId;
  final String? versionGroupName;
  final String? regionName;
  final String? flavorTextEs;
  final String? flavorTextEn;

  const PokemonGameAppearanceDto({
    required this.versionId,
    required this.versionName,
    this.gameIndex,
    this.generationId,
    this.generationName,
    this.versionGroupId,
    this.versionGroupName,
    this.regionName,
    this.flavorTextEs,
    this.flavorTextEn,
  });

  factory PokemonGameAppearanceDto.fromJson(Map<String, dynamic> json) {
    final gameIndex = json['game_index'];
    final rawVersion = json['version'];

    if (rawVersion is! Map) {
      throw const FormatException('Versión de videojuego inválida.');
    }

    final version = Map<String, dynamic>.from(rawVersion);
    final versionId = version['id'];
    final versionName = version['name'];

    if (versionId is! int ||
        versionId <= 0 ||
        versionName is! String ||
        versionName.trim().isEmpty ||
        (gameIndex != null && gameIndex is! int)) {
      throw const FormatException(
        'Datos de aparición en videojuego inválidos.',
      );
    }

    return PokemonGameAppearanceDto(
      versionId: versionId,
      versionName: versionName,
      gameIndex: gameIndex as int?,
    );
  }
}
