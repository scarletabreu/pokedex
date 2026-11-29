import 'package:animations/animations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/pokemon/presentation/pages/pokemon_catalog_page.dart';
import '../../features/pokemon/presentation/pages/pokemon_detail_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/trivia/presentation/pages/trivia_page.dart';
import '../../features/trivia/presentation/pages/trivia_ranking_page.dart';
import '../../features/trivia/presentation/pages/achievements_page.dart';

CustomTransitionPage<void> _axisPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 380),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: SharedAxisTransitionType.horizontal,
        fillColor: Colors.transparent,
        child: child,
      );
    },
  );
}

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'catalog',
      builder: (context, state) => const PokemonCatalogPage(),
    ),
    GoRoute(
      path: '/pokemon/:id',
      name: 'pokemon-detail',
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);

        // Fade-through: respeta el vuelo del Hero de la tarjeta al detalle.
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: PokemonDetailPage(pokemonId: id),
          transitionDuration: const Duration(milliseconds: 420),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeThroughTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              fillColor: Colors.transparent,
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/favorites',
      name: 'favorites',
      pageBuilder: (context, state) => _axisPage(state, const FavoritesPage()),
    ),
    GoRoute(
      path: '/trivia',
      name: 'trivia',
      pageBuilder: (context, state) => _axisPage(state, const TriviaPage()),
      routes: [
        GoRoute(
          path: 'ranking',
          name: 'trivia-ranking',
          pageBuilder: (context, state) => _axisPage(
            state,
            TriviaRankingPage(
              english: state.uri.queryParameters['lang'] == 'en',
            ),
          ),
        ),
        GoRoute(
          path: 'achievements',
          name: 'trivia-achievements',
          pageBuilder: (context, state) => _axisPage(
            state,
            AchievementsPage(
              english: state.uri.queryParameters['lang'] == 'en',
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      pageBuilder: (context, state) => _axisPage(state, const SettingsPage()),
    ),
  ],
);
