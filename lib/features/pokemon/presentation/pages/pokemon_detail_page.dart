import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/errors/exception_mapper.dart';
import '../../../../core/widgets/pokeball_mark.dart';
import '../../../../core/widgets/pokedex_app_bar.dart';
import '../../../../core/widgets/pokedex_panel.dart';
import '../../../../core/widgets/pokemon_type_style.dart';

import '../../../../core/widgets/pokemon_image.dart';
import '../../di/pokemon_dependencies.dart';
import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_type.dart';
import '../../domain/entities/pokemon_matchup.dart';
import '../providers/pokemon_providers.dart';
import '../widgets/pokemon_evolution_tree.dart';
import '../widgets/pokemon_moves_list.dart';
import '../widgets/pokemon_stats_chart.dart';
import '../widgets/pokemon_form_selector.dart';
import '../../../../core/connectivity/connection_status.dart';
import '../../../../core/di/core_providers.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';

class PokemonDetailPage extends ConsumerStatefulWidget {
  final int pokemonId;

  const PokemonDetailPage({super.key, required this.pokemonId});

  @override
  ConsumerState<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends ConsumerState<PokemonDetailPage> {
  final _cardKey = GlobalKey();
  int? _formId;
  bool _shiny = false;
  bool _sharing = false;
  bool _refreshing = false;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refreshDetail);
  }

  Future<void> _refreshDetail() async {
    if (!mounted || _refreshing) return;

    // Esperar a que el proveedor conozca el estado de conexión.
    try {
      await ref.read(serviceConnectionProvider.future);
    } catch (_) {
      // Si no se puede determinar la conexión, usamos los datos locales.
      if (mounted) {
        setState(() {
          _refreshing = false;
          _refreshError = null;
        });
      }
      return;
    }

    if (!mounted || _refreshing) return;

    final connectionStatus = ref.read(serviceConnectionProvider).asData?.value;

    // Sin conexión: no intentar actualizar mediante GraphQL.
    if (connectionStatus != ConnectionStatus.online) {
      setState(() {
        _refreshing = false;
        _refreshError = null;
      });
      return;
    }

    setState(() {
      _refreshing = true;
      _refreshError = null;
    });

    try {
      await ref.read(refreshPokemonDetailUseCaseProvider)(widget.pokemonId);
    } catch (error) {
      if (mounted) {
        final currentStatus = ref.read(serviceConnectionProvider).asData?.value;

        setState(() {
          if (currentStatus == ConnectionStatus.offline) {
            _refreshError =
                'Se ha perdido la conexión. Se muestran los datos guardados.';
          } else {
            _refreshError =
                '${ExceptionMapper.map(error).message} '
                'Se muestran los datos guardados.';
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _refreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pokemonAsync = ref.watch(pokemonDetailProvider(widget.pokemonId));

    ref.listen(serviceConnectionProvider, (previous, next) {
      if (previous?.asData?.value != ConnectionStatus.online &&
          next.asData?.value == ConnectionStatus.online) {
        _refreshDetail();
      }
    });

    return Scaffold(
      appBar: PokedexAppBar(
        context,
        title: 'Detalle',
        actions: [
          if (pokemonAsync.asData?.value != null)
            FavoriteButton(pokemonId: widget.pokemonId, inAppBar: true),
        ],
      ),
      body: pokemonAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _DetailErrorState(
          message: ExceptionMapper.map(error).message,
          onRetry: _refreshDetail,
        ),
        data: (pokemon) {
          if (pokemon == null) {
            if (_refreshError != null) {
              return _DetailErrorState(
                message: _refreshError!,
                onRetry: _refreshDetail,
              );
            }

            if (_refreshing) {
              return const Center(child: CircularProgressIndicator());
            }
            return _DetailErrorState(
              message: 'Este Pokémon todavía no está disponible en los datos locales.',
              onRetry: _refreshDetail,
            );
          }

          return _buildDetail(context, pokemon);
        },
      ),
    );
  }

  Future<void> _shareCard(BuildContext buttonContext, Pokemon pokemon) async {
    if (_sharing) return;
    final button = buttonContext.findRenderObject() as RenderBox?;
    final origin = button == null
        ? null
        : button.localToGlobal(Offset.zero) & button.size;
    setState(() => _sharing = true);
    ui.Image? image;
    try {
      final card = _cardKey.currentContext;
      if (card == null) return;
      await Scrollable.ensureVisible(
        card,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (!mounted || boundary == null) return;
      image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (!mounted || png == null) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
              mimeType: 'image/png',
            ),
          ],
          fileNameOverrides: ['pokedex-${pokemon.id}.png'],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo compartir la tarjeta.')),
        );
      }
    } finally {
      image?.dispose();
      if (mounted) setState(() => _sharing = false);
    }
  }

  Widget _buildDetail(BuildContext context, Pokemon pokemon) {
    final form = pokemon.forms.where((form) => form.id == _formId).firstOrNull;
    final types = form != null && form.types.isNotEmpty
        ? form.types
        : pokemon.types;
    final shinyUrl = form == null ? pokemon.shinyUrl : form.shinyUrl;
    final imageUrl = _shiny && shinyUrl != null
        ? shinyUrl
        : form?.imageUrl ?? pokemon.imageUrl;

    return RefreshIndicator(
      onRefresh: _refreshDetail,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Stack(
            children: [
              RepaintBoundary(
                key: _cardKey,
                child: _DetailHero(
                  pokemon: pokemon,
                  imageUrl: imageUrl,
                  name: form?.name ?? pokemon.name,
                  types: types,
                ),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (shinyUrl != null) ...[
                      PokedexIconButton(
                        icon: _shiny
                            ? Icons.auto_awesome
                            : Icons.auto_awesome_outlined,
                        tooltip: _shiny
                            ? 'Mostrar color normal'
                            : 'Mostrar shiny',
                        selected: _shiny,
                        onPressed: () => setState(() => _shiny = !_shiny),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Builder(
                      builder: (context) => PokedexIconButton(
                        icon: Icons.share_outlined,
                        tooltip: 'Compartir tarjeta',
                        onPressed: _sharing
                            ? null
                            : () => _shareCard(context, pokemon),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (_refreshing)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            ),

          if (_refreshError != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.wifi_off),
                title: Text(_refreshError!),
                trailing: IconButton(
                  tooltip: 'Reintentar actualización',
                  icon: const Icon(Icons.refresh),
                  onPressed: _refreshDetail,
                ),
              ),
            ),

          const SizedBox(height: 20),

          PokedexPanel(
            title: 'Información general',
            icon: Icons.info_outline,
            child: Row(
              children: [
                Expanded(
                  child: _InfoValue(
                    label: 'Altura',
                    value: pokemon.height == null
                        ? '—'
                        : '${pokemon.height! / 10} m',
                  ),
                ),
                Expanded(
                  child: _InfoValue(
                    label: 'Peso',
                    value: pokemon.weight == null
                        ? '—'
                        : '${pokemon.weight! / 10} kg',
                  ),
                ),
              ],
            ),
          ),

          PokedexPanel(
            title: 'Estadísticas',
            icon: Icons.bar_chart,
            child: PokemonStatsChart(stats: pokemon.stats),
          ),

          PokedexPanel(
            title: 'Habilidades',
            icon: Icons.auto_awesome,
            child: pokemon.abilities.isEmpty
                ? const Text('No hay habilidades disponibles.')
                : Column(
                    children: pokemon.abilities.map((ability) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_capitalize(ability.name)),
                        subtitle: ability.description == null
                            ? null
                            : Text(_summarizeAbility(ability.description!)),
                        trailing: ability.isHidden
                            ? const Chip(label: Text('Oculta'))
                            : null,
                      );
                    }).toList(),
                  ),
          ),

          PokedexPanel(
            title: 'Movimientos',
            icon: Icons.flash_on,
            child: PokemonMovesList(
              key: ValueKey(form?.id),
              moves: pokemon.moves,
              preferredVersion: form?.versionGroupId,
            ),
          ),

          PokedexPanel(
            title: 'Efectividad de tipos',
            icon: Icons.shield_outlined,
            child: _TypeMatchups(types: types),
          ),

          PokedexPanel(
            title: 'Evoluciones',
            icon: Icons.account_tree_outlined,
            child: PokemonEvolutionTree(
              evolutions: pokemon.evolutions,
              currentPokemonName: pokemon.name,
              currentPokemonImageUrl: pokemon.imageUrl,
            ),
          ),

          PokedexPanel(
            title: 'Formas alternativas',
            icon: Icons.auto_awesome,
            child: PokemonFormSelector(
              pokemon: pokemon,
              selectedForm: form,
              onFormSelected: (selected) => setState(() {
                _formId = selected?.id;
                _shiny = false;
              }),
              onPokemonSelected: (pokemonId) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PokemonDetailPage(pokemonId: pokemonId),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _summarizeAbility(String description) {
    final chars = description.characters;
    return chars.length <= 160 ? description : '${chars.take(159)}…';
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }
}

class _TypeMatchups extends StatelessWidget {
  final List<PokemonType> types;

  const _TypeMatchups({required this.types});

  @override
  Widget build(BuildContext context) {
    final damage = defendingTypeMatchups(types.map((type) => type.name));
    if (damage.isEmpty) {
      return const Text('No hay datos de efectividad para estos tipos.');
    }
    final groups = [
      ('Debilidades', damage.entries.where((item) => item.value > 1)),
      (
        'Resistencias',
        damage.entries.where((item) => item.value > 0 && item.value < 1),
      ),
      ('Inmunidades', damage.entries.where((item) => item.value == 0)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, entries) in groups) ...[
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          if (entries.isEmpty) const Text('Ninguna'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final entry in entries)
                TypeChip(
                  type: entry.key,
                  label:
                      '${pokemonTypeNamesEs[entry.key] ?? entry.key} ×${entry.value.toString().replaceFirst(RegExp(r"\.0$"), "")}',
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _DetailHero extends StatelessWidget {
  final Pokemon pokemon;

  final String? imageUrl;
  final String name;
  final List<PokemonType> types;

  const _DetailHero({
    required this.pokemon,
    required this.imageUrl,
    required this.name,
    required this.types,
  });

  @override
  Widget build(BuildContext context) {
    final primary = types.isNotEmpty
        ? PokemonTypeStyle.colorOf(types.first.name)
        : Colors.blueGrey;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PokedexColors.ink, width: 3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary.withValues(alpha: 0.45)],
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -40,
              top: -30,
              child: PokeballMark(
                size: 220,
                top: Colors.white.withValues(alpha: 0.18),
                bottom: Colors.white.withValues(alpha: 0.08),
                line: Colors.white.withValues(alpha: 0.22),
              ).animate(onPlay: (c) => c.repeat()).rotate(duration: 18.seconds),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        '#${pokemon.id.toString().padLeft(3, '0')}',
                        style: const TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 11,
                          color: Colors.white,
                          shadows: [
                            Shadow(color: Colors.black54, offset: Offset(2, 2)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                        height: 210,
                        child: Hero(
                          tag: 'pokemon-${pokemon.id}',
                          child: PokemonImage(
                            imageUrl: imageUrl,
                            width: double.infinity,
                            height: 210,
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(
                        begin: const Offset(0.85, 0.85),
                        curve: Curves.easeOutBack,
                      ),
                  const SizedBox(height: 10),
                  Text(
                    PokemonTypeStyle.capitalize(name.replaceAll('-', ' ')),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 16,
                      height: 1.4,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black87, offset: Offset(2, 2)),
                      ],
                    ),
                  ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.3),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final type in types) TypeChip(type: type.name),
                    ],
                  ).animate().fadeIn(delay: 300.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoValue extends StatelessWidget {
  final String label;
  final String value;

  const _InfoValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _DetailErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DetailErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            const Text(
              'No se pudo cargar el Pokémon',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
