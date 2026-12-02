import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokeball_mark.dart';
import '../../../../core/widgets/pokedex_panel.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';
import '../../../pokemon/presentation/providers/pokemon_providers.dart';
import '../../domain/entities/trivia_question.dart';
import '../providers/trivia_game_notifier.dart';

class TriviaPage extends ConsumerStatefulWidget {
  const TriviaPage({super.key});

  @override
  ConsumerState<TriviaPage> createState() => _TriviaPageState();
}

class _TriviaPageState extends ConsumerState<TriviaPage> {
  bool _english = false;

  String _t(String es, String en) => _english ? en : es;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(triviaGameProvider);
    final game = ref.read(triviaGameProvider.notifier);
    final catalog = ref.watch(pokemonCatalogProvider);
    final pool = catalog.asData?.value ?? [];
    final eligible = pool
        .where((pokemon) => pokemon.isDefault && pokemon.types.isNotEmpty)
        .map((pokemon) => pokemon.name)
        .toSet()
        .length;
    final playing = state.questions.isNotEmpty && state.result == null;
    final result = state.result;
    final language = {'lang': _english ? 'en' : 'es'};

    return PokedexScaffold(
      title: 'Trivia',
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          PokedexPanel(
            // El mismo panel permanece montado al cambiar de pregunta.
            title: playing
                ? _t('¿Quién es ese Pokémon?', 'Who’s that Pokémon?')
                : result == null
                ? 'Trivia Pokémon'
                : _t('Resultado', 'Result'),
            icon: playing ? Icons.catching_pokemon : Icons.quiz_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!playing) ...[
                  Center(child: PokeballMark(size: result == null ? 76 : 56)),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    direction: MediaQuery.textScalerOf(context).scale(14) > 21
                        ? Axis.vertical
                        : Axis.horizontal,
                    segments: const [
                      ButtonSegment(value: false, label: Text('Español')),
                      ButtonSegment(value: true, label: Text('English')),
                    ],
                    selected: {_english},
                    onSelectionChanged: (values) =>
                        setState(() => _english = values.first),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => context.pushNamed(
                          'trivia-ranking',
                          queryParameters: language,
                        ),
                        icon: const Icon(Icons.leaderboard),
                        label: Text(_t('Clasificación', 'Leaderboard')),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.pushNamed(
                          'trivia-achievements',
                          queryParameters: language,
                        ),
                        icon: const Icon(Icons.emoji_events),
                        label: Text(_t('Logros', 'Achievements')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (result == null)
                    Text(
                      _t(
                        'Adivina 5 Pokémon en 60 segundos. Cada acierto vale 100 puntos.',
                        'Guess 5 Pokémon in 60 seconds. Each correct answer earns 100 points.',
                      ),
                    ),
                  if (result != null)
                    Text(
                      _t(
                        '${result.score} puntos · ${result.correctAnswers}/${result.totalQuestions} aciertos',
                        '${result.score} points · ${result.correctAnswers}/${result.totalQuestions} correct',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: AppFonts.display,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                  if (state.saving) const LinearProgressIndicator(),
                  if (state.saveFailed)
                    TextButton(
                      onPressed: game.retrySave,
                      child: Text(
                        _t(
                          'Reintentar guardar el resultado',
                          'Retry saving the result',
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (eligible < 5)
                    Text(
                      catalog.isLoading
                          ? _t(
                              'Cargando catálogo local…',
                              'Loading local catalog…',
                            )
                          : catalog.hasError
                          ? _t(
                              'No se pudo leer el catálogo local.',
                              'Could not read the local catalog.',
                            )
                          : _t(
                              'Descarga al menos 5 Pokémon para jugar sin conexión.',
                              'Download at least 5 Pokémon to play offline.',
                            ),
                    ),
                  FilledButton(
                    onPressed: eligible < 5 || state.saving || state.saveFailed
                        ? null
                        : () => game.start(pool, _english),
                    child: Text(
                      result == null
                          ? _t('Jugar', 'Play')
                          : _t('Jugar de nuevo', 'Play again'),
                    ),
                  ),
                ] else ...[
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        _t(
                          'Pregunta ${state.index + 1}/${state.questions.length}',
                          'Question ${state.index + 1}/${state.questions.length}',
                        ),
                      ),
                      Text('${state.secondsLeft} s'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: state.secondsLeft / TriviaGameNotifier.timeLimit,
                    semanticsLabel: _t('Tiempo restante', 'Time remaining'),
                    semanticsValue: _t(
                      '${state.secondsLeft} segundos',
                      '${state.secondsLeft} seconds',
                    ),
                  ),
                  const SizedBox(height: 18),
                  _QuestionClue(
                    key: ValueKey(state.index),
                    question: state.questions[state.index],
                    english: _english,
                  ),
                  for (final choice in state.questions[state.index].choices)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: () => game.answer(state.index, choice),
                        child: Text(choice.replaceAll('-', ' ')),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionClue extends StatelessWidget {
  final TriviaQuestion question;
  final bool english;

  const _QuestionClue({
    super.key,
    required this.question,
    required this.english,
  });

  @override
  Widget build(BuildContext context) {
    final pokemon = question.pokemon;
    final types = pokemon.types.map((type) => type.name).join(' / ');
    final clue = english
        ? 'Pokédex #${pokemon.id} · Type: $types'
        : 'Pokédex #${pokemon.id} · Tipo: $types';
    final fallback = Center(child: Text(clue, textAlign: TextAlign.center));
    final url = pokemon.imageUrl;
    return SizedBox(
      height: 200,
      child: url == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              imageBuilder: (context, image) => Image(
                image: image,
                color: Theme.of(context).colorScheme.onSurface,
                colorBlendMode: BlendMode.srcIn,
                fit: BoxFit.contain,
                semanticLabel: english
                    ? 'Pokémon silhouette. $clue'
                    : 'Silueta de Pokémon. $clue',
              ),
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}
