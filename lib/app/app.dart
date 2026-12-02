import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/connectivity_banner.dart';
import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/presentation/widgets/settings_notifier.dart';
import 'orientation/landscape_pokedex_screen.dart';
import 'orientation/orientation_pokeball_shell.dart';
import 'router/app_router.dart';
import 'startup/startup_sync_gate.dart';
import 'theme/app_theme.dart';

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance =
        ref.watch(appearanceProvider).asData?.value ?? AppAppearance.system;
    return StartupSyncGate(
      child: MaterialApp.router(
        title: 'Pokedex',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: appearance == AppAppearance.ocean
            ? AppTheme.ocean
            : AppTheme.dark,
        themeMode: switch (appearance) {
          AppAppearance.system => ThemeMode.system,
          AppAppearance.light => ThemeMode.light,
          AppAppearance.dark || AppAppearance.ocean => ThemeMode.dark,
        },
        routerConfig: appRouter,

        builder: (context, child) {
          return OrientationPokeballShell(
            portrait: Column(
              children: [
                const ConnectivityBanner(),
                if (child != null)
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: child,
                    ),
                  ),
              ],
            ),
            landscape: Navigator(
              onGenerateRoute: (settings) {
                return MaterialPageRoute<void>(
                  builder: (_) => const LandscapePokedexScreen(),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
