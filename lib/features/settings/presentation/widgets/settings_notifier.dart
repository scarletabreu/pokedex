import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/database_providers.dart';
import '../../data/datasources/settings_local_datasource.dart';
import '../../data/repositories/settings_repository_impl.dart';

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepositoryImpl(
    SettingsLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

final appearanceProvider = StreamProvider(
  (ref) => ref.watch(settingsRepositoryProvider).watchAppearance(),
);
