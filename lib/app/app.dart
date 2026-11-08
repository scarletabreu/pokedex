import 'package:material_ui/material_ui.dart';

import '../core/widgets/connectivity_banner.dart'; // nuevo
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'startup/startup_sync_gate.dart';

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
          return Column(
            children: [
              // El banner absorbe la barra de estado...
              const SafeArea(bottom: false, child: ConnectivityBanner()),
              // ...y se la quitamos al contenido para que el AppBar
              // no la sume otra vez.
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
        },
      ),
    );
  }
}