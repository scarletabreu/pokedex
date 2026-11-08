import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_evolution.dart';

class PokemonEvolutionTree extends StatelessWidget {
  final List<PokemonEvolution> evolutions;
  final String currentPokemonName;
  final String? currentPokemonImageUrl;

  const PokemonEvolutionTree({
    super.key,
    required this.evolutions,
    required this.currentPokemonName,
    this.currentPokemonImageUrl,
  });

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  String _formatTrigger(String trigger) {
    switch (trigger.toLowerCase()) {
      case 'level-up':
        return 'Subir de nivel';
      case 'use-item':
        return 'Usar objeto';
      case 'trade':
        return 'Intercambio';
      case 'shed':
        return 'Separación';
      case 'spin':
        return 'Girar';
      case 'three-critical-hits':
        return 'Tres golpes críticos';
      case 'take-damage':
        return 'Recibir daño';
      case 'other':
        return 'Condición especial';
      case 'agile-style':
        return 'Estilo ágil';
      case 'strong-style':
        return 'Estilo fuerte';
      default:
        return _capitalize(trigger.replaceAll('-', ' '));
    }
  }

  List<String> _conditions(PokemonEvolution evolution) {
    return [
      if (evolution.minLevel != null)
        'Nivel ${evolution.minLevel}',
      if (evolution.itemName != null)
        'Objeto: ${_capitalize(evolution.itemName!)}',
      if (evolution.minHappiness != null)
        'Felicidad: ${evolution.minHappiness}',
      if (evolution.timeOfDay != null)
        'Momento: ${_capitalize(evolution.timeOfDay!)}',
      if (evolution.trigger != null &&
          evolution.trigger!.isNotEmpty)
        _formatTrigger(evolution.trigger!),
    ];
  }

  List<List<_EvolutionNode>> _buildLevels() {
    final nodes = <int, _EvolutionNode>{};
    final children = <int, List<int>>{};
    final incoming = <int, PokemonEvolution>{};
    final inDegree = <int, int>{};

    for (final evolution in evolutions) {
      nodes.putIfAbsent(
        evolution.fromSpeciesId,
            () => _EvolutionNode(
          id: evolution.fromSpeciesId,
          name: evolution.fromSpeciesName,
          imageUrl: evolution.fromSpeciesName.toLowerCase() ==
              currentPokemonName.toLowerCase()
              ? currentPokemonImageUrl
              : evolution.fromSpeciesUrl,
        ),
      );

      nodes.putIfAbsent(
        evolution.toSpeciesId,
            () => _EvolutionNode(
          id: evolution.toSpeciesId,
          name: evolution.pokemonName,
          imageUrl: evolution.imageUrl,
        ),
      );

      final destinations = children.putIfAbsent(
        evolution.fromSpeciesId,
            () => [],
      );

      if (!destinations.contains(evolution.toSpeciesId)) {
        destinations.add(evolution.toSpeciesId);
        inDegree[evolution.toSpeciesId] =
            (inDegree[evolution.toSpeciesId] ?? 0) + 1;
      }

      incoming.putIfAbsent(evolution.toSpeciesId, () => evolution);
      inDegree.putIfAbsent(evolution.fromSpeciesId, () => 0);
    }

    if (nodes.isEmpty) return [];

    var currentLevel = nodes.values
        .where((node) => (inDegree[node.id] ?? 0) == 0)
        .toList();

    final levels = <List<_EvolutionNode>>[];
    final visited = <int>{};

    while (currentLevel.isNotEmpty) {
      final newLevel = <_EvolutionNode>[];

      for (final node in currentLevel) {
        if (!visited.add(node.id)) continue;

        newLevel.add(
          node.copyWith(
            incomingEvolution: incoming[node.id],
          ),
        );
      }

      if (newLevel.isNotEmpty) {
        levels.add(newLevel);
      }

      final nextLevelIds = <int>{};

      for (final node in currentLevel) {
        for (final childId in children[node.id] ?? <int>[]) {
          if (!visited.contains(childId)) {
            nextLevelIds.add(childId);
          }
        }
      }

      currentLevel = nextLevelIds
          .map((id) => nodes[id]!)
          .toList();
    }

    return levels;
  }

  Widget _buildPokemonImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return const Icon(
        Icons.catching_pokemon,
        size: 48,
        color: Colors.grey,
      );
    }

    return Image.network(
      imageUrl,
      width: 76,
      height: 76,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.catching_pokemon,
          size: 48,
          color: Colors.grey,
        );
      },
    );
  }

  Widget _buildEvolutionCard(
      BuildContext context,
      _EvolutionNode node,
      ) {
    final isCurrent = node.name.toLowerCase() ==
        currentPokemonName.toLowerCase();

    final color = isCurrent
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    final conditions = node.incomingEvolution == null
        ? <String>[]
        : _conditions(node.incomingEvolution!);

    return SizedBox(
      width: 150,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isCurrent
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color,
                width: isCurrent ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                _buildPokemonImage(node.imageUrl),
                const SizedBox(height: 6),
                Text(
                  _capitalize(node.name),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCurrent
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
                if (isCurrent) ...[
                  const SizedBox(height: 5),
                  Text(
                    'Consultando',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (conditions.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...conditions.map(
                  (condition) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  condition,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (evolutions.isEmpty) {
      return const Text('No hay evoluciones registradas.');
    }

    final levels = _buildLevels();

    return Column(
      children: [
        for (var i = 0; i < levels.length; i++) ...[
          if (i > 0) ...[
            const SizedBox(height: 12),
            Icon(
              Icons.arrow_downward,
              color: Theme.of(context).colorScheme.outline,
              size: 24,
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 16,
            children: levels[i]
                .map((node) => _buildEvolutionCard(context, node))
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _EvolutionNode {
  final int id;
  final String name;
  final String? imageUrl;
  final PokemonEvolution? incomingEvolution;

  const _EvolutionNode({
    required this.id,
    required this.name,
    this.imageUrl,
    this.incomingEvolution,
  });

  _EvolutionNode copyWith({
    PokemonEvolution? incomingEvolution,
  }) {
    return _EvolutionNode(
      id: id,
      name: name,
      imageUrl: imageUrl,
      incomingEvolution: incomingEvolution,
    );
  }
}
