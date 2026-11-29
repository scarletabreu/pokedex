import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../connectivity/connection_status.dart';
import '../di/core_providers.dart';

/// Franja global de estado de conexión (siempre visible, con icono y texto).
class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(connectionStatusProvider);
    final lastSync = ref.watch(lastCatalogSyncProvider).asData?.value;
    final localizations = MaterialLocalizations.of(context);
    final date = lastSync?.toLocal();
    final freshness = date == null
        ? 'Catálogo local'
        : 'Catálogo local · ${localizations.formatShortDate(date)} '
              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';

    final _StripData data = statusAsync.when(
      data: (status) => switch (status) {
        ConnectionStatus.online => const _StripData(
          Icons.wifi,
          'EN LÍNEA',
          Color(0xFF69F0AE),
          false,
        ),
        ConnectionStatus.syncing => const _StripData(
          Icons.sync,
          'SINCRONIZANDO…',
          Color(0xFF40C4FF),
          true,
        ),
        ConnectionStatus.offline => const _StripData(
          Icons.wifi_off,
          'SIN CONEXIÓN',
          Color(0xFFFF5252),
          true,
        ),
        ConnectionStatus.serviceUnavailable => const _StripData(
          Icons.cloud_off,
          'SERVICIO NO DISPONIBLE',
          Color(0xFFFFAB40),
          true,
        ),
      },
      loading: () => const _StripData(
        Icons.hourglass_empty,
        'VERIFICANDO CONEXIÓN…',
        Colors.white54,
        true,
      ),
      error: (_, _) => const _StripData(
        Icons.help_outline,
        'CONEXIÓN DESCONOCIDA',
        Colors.white54,
        false,
      ),
    );

    return Material(
      color: const Color(0xFF101114),
      child: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: 300.ms,
          child: _Strip(
            key: ValueKey(data.label),
            data: data,
            freshness: freshness,
          ),
        ),
      ),
    );
  }
}

class _StripData {
  final IconData icon;
  final String label;
  final Color color;
  final bool blink;

  const _StripData(this.icon, this.label, this.color, this.blink);
}

class _Strip extends StatelessWidget {
  final _StripData data;

  final String freshness;

  const _Strip({super.key, required this.data, required this.freshness});

  @override
  Widget build(BuildContext context) {
    Widget led = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: data.color,
        boxShadow: [BoxShadow(color: data.color, blurRadius: 6)],
      ),
    );

    if (data.blink) {
      led = led
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fade(begin: 0.3, end: 1, duration: 700.ms);
    }

    return Semantics(
      liveRegion: true,
      label: 'Estado de conexión: ${data.label}. $freshness',
      child: SizedBox(
        height: 26,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              led,
              const SizedBox(width: 8),
              Icon(data.icon, size: 14, color: data.color),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    data.label,
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 8,
                      color: data.color,
                    ),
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
