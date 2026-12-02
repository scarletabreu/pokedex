import 'package:material_ui/material_ui.dart';

class DetailAvailabilityBanner extends StatelessWidget {
  final bool isRefreshing;
  final String? error;
  final VoidCallback onRetry;

  const DetailAvailabilityBanner({
    super.key,
    required this.isRefreshing,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final message = isRefreshing
        ? 'Consultando PokéAPI y guardando información local...'
        : error ??
              'Información parcial. Algunos datos todavía no '
                  'están disponibles localmente.';

    return Container(
      margin: const EdgeInsets.only(bottom: 18, top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF3B3420),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFFFD54F)),
      ),
      child: Row(
        children: [
          if (isRefreshing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFFFD54F),
              ),
            )
          else
            const Icon(
              Icons.cloud_download_outlined,
              color: Color(0xFFFFD54F),
              size: 21,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
          if (!isRefreshing)
            IconButton(
              tooltip: 'Reintentar descarga del registro',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: Color(0xFFFFD54F)),
            ),
        ],
      ),
    );
  }
}
