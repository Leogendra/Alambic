import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../domain/review_schedules/review_schedule_catalog.dart';
import '../scheduling/scheduling_providers.dart';
import 'review_schedule_service.dart';

final reviewSchedulesProvider = StreamProvider<List<ReviewSchedule>>(
  (ref) => ref.watch(reviewScheduleRepositoryProvider).watchAll(),
);

final reviewScheduleCatalogProvider = StreamProvider<ReviewScheduleCatalog>(
  (ref) => ref.watch(reviewScheduleRepositoryProvider).watchCatalog(),
);

final reviewScheduleServiceProvider = Provider(
  (ref) => ReviewScheduleService(
    ref.watch(reviewScheduleRepositoryProvider),
    ref.watch(groupRepositoryProvider),
    ref.watch(scheduleChangeListenerProvider),
  ),
);
