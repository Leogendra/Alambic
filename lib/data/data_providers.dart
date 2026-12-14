import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/alambic_database.dart';
import 'images/image_store.dart';
import 'repositories/card_repository.dart';
import 'repositories/distillation_repository.dart';
import 'repositories/group_repository.dart';
import 'repositories/notification_settings_repository.dart';
import 'repositories/pause_repository.dart';
import 'repositories/review_schedule_repository.dart';

/// The open database. Always overridden: by the app entry point with the
/// database file, by tests with an in-memory database.
final databaseProvider = Provider<AlambicDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// The folder of the card images. Always overridden, like [databaseProvider].
final imageStoreProvider = Provider<ImageStore>(
  (ref) => throw UnimplementedError('imageStoreProvider must be overridden'),
);

final reviewScheduleRepositoryProvider = Provider(
  (ref) => ReviewScheduleRepository(ref.watch(databaseProvider)),
);

final groupRepositoryProvider = Provider(
  (ref) => GroupRepository(ref.watch(databaseProvider)),
);

final cardRepositoryProvider = Provider(
  (ref) => CardRepository(ref.watch(databaseProvider)),
);

final distillationRepositoryProvider = Provider(
  (ref) => DistillationRepository(ref.watch(databaseProvider)),
);

final notificationSettingsRepositoryProvider = Provider(
  (ref) => NotificationSettingsRepository(ref.watch(databaseProvider)),
);

final pauseRepositoryProvider = Provider(
  (ref) => PauseRepository(ref.watch(databaseProvider)),
);
