import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokedex_app_bar.dart';
import '../../di/favorites_dependencies.dart';

class FavoriteButton extends ConsumerWidget {
  final int pokemonId;
  final bool inAppBar;

  const FavoriteButton({
    super.key,
    required this.pokemonId,
    this.inAppBar = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      favoriteIdsProvider.select(
        (ids) => ids.asData?.value.contains(pokemonId),
      ),
    );
    if (selected == null) return const SizedBox.shrink();

    final tooltip = selected ? 'Quitar de favoritos' : 'Agregar a favoritos';
    final icon = selected ? Icons.favorite : Icons.favorite_border;

    Future<void> toggle() async {
      try {
        await ref.read(toggleFavoritesProvider)(pokemonId);
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar el favorito.')),
        );
      }
    }

    if (inAppBar) {
      return PokedexIconButton(
        icon: icon,
        tooltip: tooltip,
        onPressed: toggle,
        selected: selected,
      );
    }
    return IconButton(
      tooltip: tooltip,
      isSelected: selected,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(icon, key: ValueKey(selected), size: 19),
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
        foregroundColor: selected
            ? Theme.of(context).colorScheme.onPrimary
            : Theme.of(context).colorScheme.onSurface,
        backgroundColor: selected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surface,
        shape: const CircleBorder(
          side: BorderSide(color: PokedexColors.ink, width: 2),
        ),
      ),
      onPressed: toggle,
    );
  }
}
