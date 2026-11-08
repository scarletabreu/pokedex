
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
        switch (status) {
          case ConnectionStatus.online:
          case ConnectionStatus.syncing:
            return const SizedBox.shrink();

          case ConnectionStatus.offline:
            return _buildBanner(
              context,
              icon: Icons.wifi_off,
              message: 'Sin conexión — mostrando datos guardados',
            );

          case ConnectionStatus.serviceUnavailable:
            return _buildBanner(
              context,
              icon: Icons.cloud_off,
              message: 'Servicio no disponible — usando datos locales',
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
      }) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.errorContainer,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 16,
          ),
          child: Row(
            children: [
              Icon(icon, color: colors.onErrorContainer, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onErrorContainer,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
