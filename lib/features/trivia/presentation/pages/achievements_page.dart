import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/pokedex_panel.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';
import '../../domain/entities/trivia_achievement.dart';
import '../providers/trivia_game_notifier.dart';

class AchievementsPage extends ConsumerWidget {
  final bool english;

  const AchievementsPage({super.key, required this.english});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(triviaAchievementsProvider);
    return PokedexScaffold(
      title: english ? 'Achievements' : 'Logros',
      body: unlocked.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Text(
            english
                ? 'Could not load achievements.'
                : 'No se pudieron cargar los logros.',
          ),
        ),
        data: (ids) => ListView(
          padding: const EdgeInsets.all(14),
          children: [
            PokedexPanel(
              title: english ? 'Trivia badges' : 'Medallas de trivia',
              icon: Icons.emoji_events_outlined,
              child: Column(
                children: [
                  for (final (index, achievement)
                      in TriviaAchievement.all.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        ids.contains(achievement.id)
                            ? Icons.emoji_events
                            : Icons.lock_outline,
                        color: ids.contains(achievement.id)
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(
                        english ? achievement.english : achievement.spanish,
                      ),
                      subtitle: Text(
                        english
                            ? '${achievement.requiredScore} points · ${ids.contains(achievement.id) ? 'Unlocked' : 'Locked'}'
                            : '${achievement.requiredScore} puntos · ${ids.contains(achievement.id) ? 'Desbloqueado' : 'Bloqueado'}',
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
