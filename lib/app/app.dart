import 'package:material_ui/material_ui.dart';

import '../core/widgets/connectivity_banner.dart';
import 'orientation/landscape_pokedex_screen.dart';
import 'orientation/orientation_pokeball_shell.dart';
import 'router/app_router.dart';
import 'startup/startup_sync_gate.dart';
import 'theme/app_theme.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StartupSyncGate(
      child: MaterialApp.router(
        title: 'Pokedex',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
        builder: (context, child) {
          // Modo vertical: banner global + app. La franja absorbe la barra de
          // estado, así que se la quitamos al contenido para no duplicarla.
          final portraitUi = Column(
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
          );

          return OrientationPokeballShell(
            portrait: portraitUi,
            landscape: const LandscapePokedexScreen(),
          );
        },
      ),
    );
  }
}
