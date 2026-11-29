class PokemonMove {
  final int id;
  final String name;
  final int? power;
  final int? accuracy;
  final int? pp;
  final String? type;
  final String? damageClass;
  final int? versionGroupId;
  final String? learnMethod;
  final int? levelLearnedAt;

  const PokemonMove({
    required this.id,
    required this.name,
    this.power,
    this.accuracy,
    this.pp,
    this.type,
    this.damageClass,
    this.versionGroupId,
    this.learnMethod,
    this.levelLearnedAt,
  });
}
