class PokemonEvolutionDto {
  final int fromSpeciesId;
  final int toSpeciesId;
  final String trigger;
  final int? minLevel;
  final String? itemName;
  final int? minHappiness;
  final String? timeOfDay;
  final Map<String, dynamic> conditions;

  const PokemonEvolutionDto({
    required this.fromSpeciesId,
    required this.toSpeciesId,
    required this.trigger,
    this.minLevel,
    this.itemName,
    this.minHappiness,
    this.timeOfDay,
    this.conditions = const {},
  });

  factory PokemonEvolutionDto.fromJson(
      Map<String, dynamic> json,
      int fromSpeciesId,
      ) {
    final toSpeciesId = json['evolved_species_id'];
    final rawTrigger = json['evolutiontrigger'];

    if (toSpeciesId is! int ||
        toSpeciesId <= 0 ||
        fromSpeciesId <= 0 ||
        rawTrigger is! Map) {
      throw const FormatException(
        'Relación de evolución inválida.',
      );
    }

    final triggerData = Map<String, dynamic>.from(rawTrigger);
    final trigger = triggerData['name'];

    if (trigger is! String || trigger.trim().isEmpty) {
      throw const FormatException(
        'Desencadenante de evolución inválido.',
      );
    }

    final rawItem = json['item'];
    String? itemName;

    if (rawItem != null) {
      if (rawItem is! Map) {
        throw const FormatException('Objeto evolutivo inválido.');
      }

      final item = Map<String, dynamic>.from(rawItem);
      final name = item['name'];

      if (name is! String || name.trim().isEmpty) {
        throw const FormatException('Nombre del objeto inválido.');
      }

      itemName = name;
    }

    final minLevel = json['min_level'];
    final minHappiness = json['min_happiness'];
    final timeOfDay = json['time_of_day'];

    if ((minLevel != null && minLevel is! int) ||
        (minHappiness != null && minHappiness is! int) ||
        timeOfDay is! String) {
      throw const FormatException(
        'Condiciones básicas de evolución inválidas.',
      );
    }

    const conditionFields = [
      'min_affection',
      'min_beauty',
      'min_damage_taken',
      'min_move_count',
      'min_steps',
      'known_move_id',
      'known_move_type_id',
      'party_species_id',
      'party_type_id',
      'percentage_chance',
      'relative_physical_stats',
      'location_id',
      'region_id',
      'held_item_id',
      'gender_id',
      'required_pokemon_form_id',
      'evolved_pokemon_form_id',
      'used_move_id',
      'nature_bitmask',
      'near_special_rock',
      'needs_multiplayer',
      'needs_overworld_rain',
      'turn_upside_down',
      'version_group_id',
      'condition_expression',
    ];

    final conditions = <String, dynamic>{};

    for (final field in conditionFields) {
      final value = json[field];

      if (value != null && value != '' && value != false) {
        conditions[field] = value;
      }
    }

    return PokemonEvolutionDto(
      fromSpeciesId: fromSpeciesId,
      toSpeciesId: toSpeciesId,
      trigger: trigger,
      minLevel: minLevel as int?,
      itemName: itemName,
      minHappiness: minHappiness as int?,
      timeOfDay: timeOfDay.isEmpty ? null : timeOfDay,
      conditions: conditions,
    );
  }
}
