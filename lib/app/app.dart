import 'package:material_ui/material_ui.dart';

import '../core/widgets/connectivity_banner.dart'; // Asegúrate de importar el banner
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
        // Añadido: builder global para montar el banner de conectividad
        builder: (context, child) {
          return Column(
            children: [
              const ConnectivityBanner(),
              if (child != null) Expanded(child: child),
            ],
          );
        },
      ),
    );
  }
}