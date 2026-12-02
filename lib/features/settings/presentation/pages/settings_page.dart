import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';
import '../../../pokemon/di/pokemon_dependencies.dart';
import '../../di/settings_dependencies.dart';
import '../../domain/entities/app_settings.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance =
        ref.watch(appearanceProvider).asData?.value ?? AppAppearance.system;
    const appearanceLabels = {
      AppAppearance.system: 'Sistema',
      AppAppearance.light: 'Claro',
      AppAppearance.dark: 'Oscuro',
      AppAppearance.ocean: 'Azul nocturno',
    };
    final lastSync = ref
        .watch(lastCatalogSyncProvider)
        .asData
        ?.value
        ?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final syncSummary = lastSync == null
        ? 'El catálogo se actualiza al iniciar la aplicación'
        : 'Última verificación · ${localizations.formatShortDate(lastSync)} '
              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(lastSync))}';
    final items = [
      (Icons.palette_outlined, 'Apariencia', 'Tema de la aplicación'),
      (Icons.sync_outlined, 'Sincronización', syncSummary),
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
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
                    child: i == 0
                        ? DropdownButton<AppAppearance>(
                            value: appearance,
                            isExpanded: true,
                            itemHeight: null,
                            hint: const Text('Seleccionar apariencia'),
                            items: [
                              for (final entry in appearanceLabels.entries)
                                DropdownMenuItem(
                                  value: entry.key,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 48,
                                    ),
                                    child: Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: Text(entry.value),
                                    ),
                                  ),
                                ),
                            ],
                            onChanged: (value) async {
                              if (value == null) return;
                              try {
                                await ref
                                    .read(settingsRepositoryProvider)
                                    .saveAppearance(value);
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'No se pudo guardar la apariencia.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          )
                        : Text(subtitle),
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
