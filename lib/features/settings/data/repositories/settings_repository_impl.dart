import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource local;

  const SettingsRepositoryImpl(this.local);

  @override
  Stream<AppAppearance> watchAppearance() => local.watchAppearance().map(
    (value) =>
        AppAppearance.values
            .where((option) => option.name == value)
            .firstOrNull ??
        AppAppearance.system,
  );

  @override
  Future<void> saveAppearance(AppAppearance appearance) =>
      local.saveAppearance(appearance.name);
}
