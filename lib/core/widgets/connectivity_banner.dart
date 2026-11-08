
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/core_providers.dart';
import '../connectivity/connection_status.dart';

class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(connectionStatusProvider);

    return statusAsync.when(
      data: (status) {
        final colors = Theme.of(context).colorScheme;

        switch (status) {
          case ConnectionStatus.online:
            return _buildBanner(
              context,
              icon: Icons.wifi,
              message: 'En línea',
              background: colors.primaryContainer,
              foreground: colors.onPrimaryContainer,
            );

          case ConnectionStatus.syncing:
            return _buildBanner(
              context,
              icon: Icons.sync,
              message: 'Sincronizando…',
              background: colors.secondaryContainer,
              foreground: colors.onSecondaryContainer,
            );

          case ConnectionStatus.offline:
            return _buildBanner(
              context,
              icon: Icons.wifi_off,
              message: 'Sin conexión — mostrando datos guardados',
              background: colors.errorContainer,
              foreground: colors.onErrorContainer,
            );

          case ConnectionStatus.serviceUnavailable:
            return _buildBanner(
              context,
              icon: Icons.cloud_off,
              message: 'Servicio no disponible — usando datos locales',
              background: colors.errorContainer,
              foreground: colors.onErrorContainer,
            );
        }
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }

  Widget _buildBanner(
      BuildContext context, {
        required IconData icon,
        required String message,
        required Color background,
        required Color foreground,
      }) {
    return Material(
      color: background,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: foreground, size: 16),
              const SizedBox(width: 8),
              Text(message, style: TextStyle(color: foreground, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
