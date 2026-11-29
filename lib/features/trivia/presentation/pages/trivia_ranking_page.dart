import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/pokedex_panel.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';
import '../providers/trivia_game_notifier.dart';

class TriviaRankingPage extends ConsumerWidget {
  final bool english;

  const TriviaRankingPage({super.key, required this.english});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ranking = ref.watch(triviaRankingProvider);
    return PokedexScaffold(
      title: english ? 'Leaderboard' : 'Clasificación',
      body: ranking.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Text(
            english
                ? 'Could not load results.'
                : 'No se pudieron cargar los resultados.',
          ),
        ),
        data: (results) => ListView(
          padding: const EdgeInsets.all(14),
          children: [
            PokedexPanel(
              title: english ? 'Local scores' : 'Puntuaciones locales',
              icon: Icons.leaderboard_outlined,
              child: results.isEmpty
                  ? Text(
                      english
                          ? 'Play a round to post a score.'
                          : 'Juega una partida para registrar tu puntuación.',
                    )
                  : Column(
                      children: [
                        for (final (index, result) in results.indexed) ...[
                          if (index > 0) const Divider(height: 1),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary,
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .onPrimary,
                              child: Text('#${index + 1}'),
                            ),
                            title: Text(
                              english
                                  ? '${result.score} points'
                                  : '${result.score} puntos',
                            ),
                            subtitle: Text(
                              '${result.correctAnswers}/${result.totalQuestions} · ${result.durationSeconds} s'
                              '\n${MaterialLocalizations.of(context).formatShortDate(result.playedAt)}',
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
