import '../../../../core/database/app_database.dart';

class SettingsLocalDataSource {
  static const _appearance = 'appearance';
  final AppDatabase database;

  const SettingsLocalDataSource(this.database);

  Stream<String?> watchAppearance() =>
      (database.select(database.userPreferences)
            ..where((row) => row.key.equals(_appearance)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  Future<void> saveAppearance(String value) async {
    await database
        .into(database.userPreferences)
        .insertOnConflictUpdate(
          UserPreferencesCompanion.insert(key: _appearance, value: value),
        );
  }
}
