import '../../domain/entities/pokemon_cry.dart';

class PokemonCryDto {
  final String? latestUrl;
  final String? legacyUrl;

  const PokemonCryDto({this.latestUrl, this.legacyUrl});

  factory PokemonCryDto.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PokemonCryDto();

    final latest = json['latest'];
    final legacy = json['legacy'];

    return PokemonCryDto(
      latestUrl: latest is String && latest.isNotEmpty ? latest : null,
      legacyUrl: legacy is String && legacy.isNotEmpty ? legacy : null,
    );
  }

  PokemonCry toDomain() =>
      PokemonCry(latestUrl: latestUrl, legacyUrl: legacyUrl);
}
