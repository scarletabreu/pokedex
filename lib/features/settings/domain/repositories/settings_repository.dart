import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppAppearance> watchAppearance();
  Future<void> saveAppearance(AppAppearance appearance);
}
