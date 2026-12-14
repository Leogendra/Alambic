import 'package:drift/drift.dart';

import '../../../domain/groups/after_last_step.dart';
import '../../../domain/groups/asked_sides.dart';
import '../../../domain/groups/card_group.dart';
import '../../../domain/groups/remanence_interval.dart';
import 'review_schedules.dart';

@UseRowClass(CardGroup)
class CardGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get reviewScheduleId =>
      integer().references(ReviewSchedules, #id)();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get askedSides =>
      textEnum<AskedSides>().withDefault(Constant(AskedSides.front.name))();
  TextColumn get afterLastStep => textEnum<AfterLastStep>().withDefault(
    Constant(AfterLastStep.acquired.name),
  )();
  TextColumn get remanenceInterval => textEnum<RemanenceInterval>().withDefault(
    Constant(RemanenceInterval.sixMonths.name),
  )();
  BoolColumn get typedAnswer => boolean().withDefault(const Constant(false))();
  BoolColumn get backHidden => boolean().withDefault(const Constant(false))();
}
