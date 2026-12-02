import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class PokemonImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  const PokemonImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();

    if (url == null || url.isEmpty) {
      return _placeholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 250),
        placeholder: (context, url) => _placeholder(context),
        errorWidget: (context, url, error) => _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      // width/height pueden ser double.infinity (tarjetas del catálogo), así
      // que el tamaño del ícono se calcula con el espacio real disponible.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = [
            constraints.maxWidth,
            constraints.maxHeight,
          ].where((value) => value.isFinite);

          final iconSize = available.isEmpty
              ? 48.0
              : (available.reduce((a, b) => a < b ? a : b) * 0.45).clamp(
                  16.0,
                  96.0,
                );

          return Center(
            child: Icon(
              Icons.catching_pokemon,
              size: iconSize,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
            ),
          );
        },
      ),
    );
  }
}
