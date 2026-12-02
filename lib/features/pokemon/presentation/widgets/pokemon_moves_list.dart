import '../../../../core/widgets/pokemon_type_style.dart';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_move.dart';

/// Lista de movimientos.
///
/// Con pocos movimientos se muestran todos; con muchos, las tarjetas viven en
/// un recuadro de altura fija con su propio scroll (construido de forma
/// perezosa), así la página principal se puede seguir sin recorrerlas todas.
class PokemonMovesList extends StatefulWidget {
  final List<PokemonMove> moves;

  final int? preferredVersion;

  const PokemonMovesList({
    super.key,
    required this.moves,
    this.preferredVersion,
  });

  @override
  State<PokemonMovesList> createState() => _PokemonMovesListState();
}

class _PokemonMovesListState extends State<PokemonMovesList> {
  /// Hasta este número se muestran todas las tarjetas sin recuadro con scroll.
  static const _inlineLimit = 3;

  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? _version;
  String? _method = 'level-up';

  static const _versions = {
    1: 'Rojo / Azul',
    2: 'Amarillo',
    3: 'Oro / Plata',
    4: 'Cristal',
    5: 'Rubí / Zafiro',
    6: 'Esmeralda',
    7: 'Rojo Fuego / Verde Hoja',
    8: 'Diamante / Perla',
    9: 'Platino',
    10: 'Oro HeartGold / Plata SoulSilver',
    11: 'Negro / Blanco',
    12: 'Colosseum',
    13: 'XD',
    14: 'Negro 2 / Blanco 2',
    15: 'X / Y',
    16: 'Rubí Omega / Zafiro Alfa',
    17: 'Sol / Luna',
    18: 'Ultrasol / Ultraluna',
    19: 'Let’s Go, Pikachu / Eevee',
    20: 'Espada / Escudo',
    21: 'La isla de la armadura',
    22: 'Las nieves de la corona',
    23: 'Diamante Brillante / Perla Reluciente',
    24: 'Leyendas: Arceus',
    25: 'Escarlata / Púrpura',
    26: 'La máscara turquesa',
    27: 'El disco índigo',
    28: 'Rojo / Verde (Japón)',
    29: 'Azul (Japón)',
    30: 'Leyendas: Z-A',
    31: 'Megadimensión',
    32: 'Champions',
  };

  String _methodLabel(String value) => switch (value) {
    'level-up' => 'Por nivel',
    'machine' => 'Máquina técnica',
    'egg' => 'Huevo',
    'tutor' => 'Tutor',
    _ => _capitalize(value.replaceAll('-', ' ')),
  };

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _moveCard(BuildContext context, PokemonMove move) {
    final color = PokemonTypeStyle.colorOf(move.type ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        // Barra de color a la izquierda sin IntrinsicHeight (que es costoso).
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 6)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _capitalize(move.name),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (move.type != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _capitalize(move.type!),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _stat('Potencia', move.power?.toString() ?? '—'),
                  _stat(
                    'Precisión',
                    move.accuracy != null ? '${move.accuracy}%' : '—',
                  ),
                  _stat('PP', move.pp?.toString() ?? '—'),
                ],
              ),
              if (move.learnMethod != null) ...[
                const SizedBox(height: 10),
                Text(
                  move.learnMethod == 'level-up' && move.levelLearnedAt != null
                      ? move.levelLearnedAt == 0
                            ? 'Al evolucionar'
                            : 'Nivel ${move.levelLearnedAt}'
                      : _methodLabel(move.learnMethod!),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups =
        widget.moves
            .map((move) => move.versionGroupId)
            .whereType<int>()
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    if (groups.isEmpty) return const Text('No hay movimientos disponibles.');

    final version = groups.contains(_version)
        ? _version!
        : groups.contains(widget.preferredVersion)
        ? widget.preferredVersion!
        : groups.first;
    final versionMoves = widget.moves
        .where((move) => move.versionGroupId == version)
        .toList();
    final methods = versionMoves
        .map((move) => move.learnMethod)
        .whereType<String>()
        .toSet();
    final method = _method;
    final moves = versionMoves
        .where((move) => method == null || move.learnMethod == method)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButton<int>(
          value: version,
          isExpanded: true,
          itemHeight: null,
          items: [
            for (final group in groups)
              DropdownMenuItem(
                value: group,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(_versions[group] ?? 'Grupo $group'),
                  ),
                ),
              ),
          ],
          onChanged: (value) => setState(() {
            _version = value;
            _method = 'level-up';
          }),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Todos los métodos'),
              selected: method == null,
              onSelected: (_) => setState(() => _method = null),
            ),
            for (final option in {'level-up', ...methods})
              ChoiceChip(
                label: Text(_methodLabel(option)),
                selected: method == option,
                onSelected: (_) => setState(() => _method = option),
              ),
          ],
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey((version, method)),
          child: _buildMoves(context, moves),
        ),
      ],
    );
  }

  Widget _buildMoves(BuildContext context, List<PokemonMove> moves) {
    if (moves.isEmpty) {
      return const Text(
        'No hay movimientos para este método en la versión seleccionada.',
      );
    }

    if (moves.length <= _inlineLimit) {
      return Column(
        children: [for (final move in moves) _moveCard(context, move)],
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final boxHeight = (MediaQuery.sizeOf(context).height * 0.45).clamp(
      280.0,
      440.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.swap_vert, size: 16, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${moves.length} movimientos · desliza dentro del recuadro',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: boxHeight,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Scrollbar(
              controller: _controller,
              thumbVisibility: true,
              child: ListView.builder(
                controller: _controller,
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                itemCount: moves.length,
                itemBuilder: (context, index) =>
                    _moveCard(context, moves[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
