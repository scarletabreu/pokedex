import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        Icons.palette_outlined,
        'Apariencia',
        'Preferencias de tema próximamente',
      ),
      (
        Icons.sync_outlined,
        'Sincronización',
        'El catálogo se actualiza al iniciar la aplicación',
      ),
      (
        Icons.info_outline,
        'Acerca de Pokédex',
        'Pokédex Offline-First desarrollada con Flutter',
      ),
    ];

    return PokedexScaffold(
      title: 'Ajustes',
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final (icon, title, subtitle) = items[i];

          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PokedexColors.ink, width: 2.5),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: PokedexColors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: PokedexColors.ink, width: 2),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              title: Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(subtitle),
              ),
            ),
          )
              .animate(delay: (i * 90).ms)
              .fadeIn(duration: 350.ms)
              .slideX(begin: 0.12, curve: Curves.easeOutCubic);
        },
      ),
    );
  }
}
