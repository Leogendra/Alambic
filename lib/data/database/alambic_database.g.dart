// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alambic_database.dart';

// ignore_for_file: type=lint
class $ReviewSchedulesTable extends ReviewSchedules
    with TableInfo<$ReviewSchedulesTable, ReviewSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BuiltInReviewScheduleKey?, String>
  builtInKey =
      GeneratedColumn<String>(
        'built_in_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<BuiltInReviewScheduleKey?>(
        $ReviewSchedulesTable.$converterbuiltInKeyn,
      );
  @override
  late final GeneratedColumnWithTypeConverter<
    List<ReviewScheduleInterval>,
    String
  >
  intervals =
      GeneratedColumn<String>(
        'intervals',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<ReviewScheduleInterval>>(
        $ReviewSchedulesTable.$converterintervals,
      );
  @override
  late final GeneratedColumnWithTypeConverter<FailureBehavior, String>
  failureBehavior =
      GeneratedColumn<String>(
        'failure_behavior',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FailureBehavior>(
        $ReviewSchedulesTable.$converterfailureBehavior,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    builtInKey,
    intervals,
    failureBehavior,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewSchedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      builtInKey: $ReviewSchedulesTable.$converterbuiltInKeyn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}built_in_key'],
        ),
      ),
      intervals: $ReviewSchedulesTable.$converterintervals.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}intervals'],
        )!,
      ),
      failureBehavior: $ReviewSchedulesTable.$converterfailureBehavior.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}failure_behavior'],
        )!,
      ),
    );
  }

  @override
  $ReviewSchedulesTable createAlias(String alias) {
    return $ReviewSchedulesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BuiltInReviewScheduleKey, String, String>
  $converterbuiltInKey = const EnumNameConverter<BuiltInReviewScheduleKey>(
    BuiltInReviewScheduleKey.values,
  );
  static JsonTypeConverter2<BuiltInReviewScheduleKey?, String?, String?>
  $converterbuiltInKeyn = JsonTypeConverter2.asNullable($converterbuiltInKey);
  static TypeConverter<List<ReviewScheduleInterval>, String>
  $converterintervals = const ReviewScheduleIntervalListConverter();
  static JsonTypeConverter2<FailureBehavior, String, String>
  $converterfailureBehavior = const EnumNameConverter<FailureBehavior>(
    FailureBehavior.values,
  );
}

class ReviewSchedulesCompanion extends UpdateCompanion<ReviewSchedule> {
  final Value<int> id;
  final Value<String> name;
  final Value<BuiltInReviewScheduleKey?> builtInKey;
  final Value<List<ReviewScheduleInterval>> intervals;
  final Value<FailureBehavior> failureBehavior;
  const ReviewSchedulesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.builtInKey = const Value.absent(),
    this.intervals = const Value.absent(),
    this.failureBehavior = const Value.absent(),
  });
  ReviewSchedulesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.builtInKey = const Value.absent(),
    required List<ReviewScheduleInterval> intervals,
    required FailureBehavior failureBehavior,
  }) : name = Value(name),
       intervals = Value(intervals),
       failureBehavior = Value(failureBehavior);
  static Insertable<ReviewSchedule> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? builtInKey,
    Expression<String>? intervals,
    Expression<String>? failureBehavior,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (builtInKey != null) 'built_in_key': builtInKey,
      if (intervals != null) 'intervals': intervals,
      if (failureBehavior != null) 'failure_behavior': failureBehavior,
    });
  }

  ReviewSchedulesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<BuiltInReviewScheduleKey?>? builtInKey,
    Value<List<ReviewScheduleInterval>>? intervals,
    Value<FailureBehavior>? failureBehavior,
  }) {
    return ReviewSchedulesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      builtInKey: builtInKey ?? this.builtInKey,
      intervals: intervals ?? this.intervals,
      failureBehavior: failureBehavior ?? this.failureBehavior,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (builtInKey.present) {
      map['built_in_key'] = Variable<String>(
        $ReviewSchedulesTable.$converterbuiltInKeyn.toSql(builtInKey.value),
      );
    }
    if (intervals.present) {
      map['intervals'] = Variable<String>(
        $ReviewSchedulesTable.$converterintervals.toSql(intervals.value),
      );
    }
    if (failureBehavior.present) {
      map['failure_behavior'] = Variable<String>(
        $ReviewSchedulesTable.$converterfailureBehavior.toSql(
          failureBehavior.value,
        ),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('builtInKey: $builtInKey, ')
          ..write('intervals: $intervals, ')
          ..write('failureBehavior: $failureBehavior')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _globalReviewScheduleIdMeta =
      const VerificationMeta('globalReviewScheduleId');
  @override
  late final GeneratedColumn<int> globalReviewScheduleId = GeneratedColumn<int>(
    'global_review_schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES review_schedules (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<NotificationTimeKind, String>
  notificationTimeKind =
      GeneratedColumn<String>(
        'notification_time_kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(NotificationTimeKind.fixedTime.name),
      ).withConverter<NotificationTimeKind>(
        $AppSettingsTable.$converternotificationTimeKind,
      );
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime, int> fixedTime =
      GeneratedColumn<int>(
        'fixed_time',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(12 * 60),
      ).withConverter<ClockTime>($AppSettingsTable.$converterfixedTime);
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime, int> rangeStart =
      GeneratedColumn<int>(
        'range_start',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(9 * 60),
      ).withConverter<ClockTime>($AppSettingsTable.$converterrangeStart);
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime, int> rangeEnd =
      GeneratedColumn<int>(
        'range_end',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(18 * 60),
      ).withConverter<ClockTime>($AppSettingsTable.$converterrangeEnd);
  @override
  late final GeneratedColumnWithTypeConverter<NotificationMode, String>
  notificationMode =
      GeneratedColumn<String>(
        'notification_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(NotificationMode.perCard.name),
      ).withConverter<NotificationMode>(
        $AppSettingsTable.$converternotificationMode,
      );
  static const VerificationMeta _mixGroupsMeta = const VerificationMeta(
    'mixGroups',
  );
  @override
  late final GeneratedColumn<bool> mixGroups = GeneratedColumn<bool>(
    'mix_groups',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mix_groups" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _swipeReminderMinutesMeta =
      const VerificationMeta('swipeReminderMinutes');
  @override
  late final GeneratedColumn<int> swipeReminderMinutes = GeneratedColumn<int>(
    'swipe_reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smoothDueDatesMeta = const VerificationMeta(
    'smoothDueDates',
  );
  @override
  late final GeneratedColumn<bool> smoothDueDates = GeneratedColumn<bool>(
    'smooth_due_dates',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("smooth_due_dates" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quietHoursEnabledMeta = const VerificationMeta(
    'quietHoursEnabled',
  );
  @override
  late final GeneratedColumn<bool> quietHoursEnabled = GeneratedColumn<bool>(
    'quiet_hours_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("quiet_hours_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime, int> quietStart =
      GeneratedColumn<int>(
        'quiet_start',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(22 * 60),
      ).withConverter<ClockTime>($AppSettingsTable.$converterquietStart);
  @override
  late final GeneratedColumnWithTypeConverter<ClockTime, int> quietEnd =
      GeneratedColumn<int>(
        'quiet_end',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(8 * 60),
      ).withConverter<ClockTime>($AppSettingsTable.$converterquietEnd);
  static const VerificationMeta _autoGroupEnabledMeta = const VerificationMeta(
    'autoGroupEnabled',
  );
  @override
  late final GeneratedColumn<bool> autoGroupEnabled = GeneratedColumn<bool>(
    'auto_group_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_group_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _autoGroupThresholdMeta =
      const VerificationMeta('autoGroupThreshold');
  @override
  late final GeneratedColumn<int> autoGroupThreshold = GeneratedColumn<int>(
    'auto_group_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pauseShiftedDayMeta = const VerificationMeta(
    'pauseShiftedDay',
  );
  @override
  late final GeneratedColumn<DateTime> pauseShiftedDay =
      GeneratedColumn<DateTime>(
        'pause_shifted_day',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    globalReviewScheduleId,
    notificationTimeKind,
    fixedTime,
    rangeStart,
    rangeEnd,
    notificationMode,
    mixGroups,
    swipeReminderMinutes,
    smoothDueDates,
    quietHoursEnabled,
    quietStart,
    quietEnd,
    autoGroupEnabled,
    autoGroupThreshold,
    pausedAt,
    pauseShiftedDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('global_review_schedule_id')) {
      context.handle(
        _globalReviewScheduleIdMeta,
        globalReviewScheduleId.isAcceptableOrUnknown(
          data['global_review_schedule_id']!,
          _globalReviewScheduleIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_globalReviewScheduleIdMeta);
    }
    if (data.containsKey('mix_groups')) {
      context.handle(
        _mixGroupsMeta,
        mixGroups.isAcceptableOrUnknown(data['mix_groups']!, _mixGroupsMeta),
      );
    }
    if (data.containsKey('swipe_reminder_minutes')) {
      context.handle(
        _swipeReminderMinutesMeta,
        swipeReminderMinutes.isAcceptableOrUnknown(
          data['swipe_reminder_minutes']!,
          _swipeReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('smooth_due_dates')) {
      context.handle(
        _smoothDueDatesMeta,
        smoothDueDates.isAcceptableOrUnknown(
          data['smooth_due_dates']!,
          _smoothDueDatesMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_enabled')) {
      context.handle(
        _quietHoursEnabledMeta,
        quietHoursEnabled.isAcceptableOrUnknown(
          data['quiet_hours_enabled']!,
          _quietHoursEnabledMeta,
        ),
      );
    }
    if (data.containsKey('auto_group_enabled')) {
      context.handle(
        _autoGroupEnabledMeta,
        autoGroupEnabled.isAcceptableOrUnknown(
          data['auto_group_enabled']!,
          _autoGroupEnabledMeta,
        ),
      );
    }
    if (data.containsKey('auto_group_threshold')) {
      context.handle(
        _autoGroupThresholdMeta,
        autoGroupThreshold.isAcceptableOrUnknown(
          data['auto_group_threshold']!,
          _autoGroupThresholdMeta,
        ),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('pause_shifted_day')) {
      context.handle(
        _pauseShiftedDayMeta,
        pauseShiftedDay.isAcceptableOrUnknown(
          data['pause_shifted_day']!,
          _pauseShiftedDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      globalReviewScheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}global_review_schedule_id'],
      )!,
      notificationTimeKind: $AppSettingsTable.$converternotificationTimeKind
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}notification_time_kind'],
            )!,
          ),
      fixedTime: $AppSettingsTable.$converterfixedTime.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fixed_time'],
        )!,
      ),
      rangeStart: $AppSettingsTable.$converterrangeStart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}range_start'],
        )!,
      ),
      rangeEnd: $AppSettingsTable.$converterrangeEnd.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}range_end'],
        )!,
      ),
      notificationMode: $AppSettingsTable.$converternotificationMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}notification_mode'],
        )!,
      ),
      mixGroups: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mix_groups'],
      )!,
      swipeReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}swipe_reminder_minutes'],
      ),
      smoothDueDates: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}smooth_due_dates'],
      )!,
      quietHoursEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}quiet_hours_enabled'],
      )!,
      quietStart: $AppSettingsTable.$converterquietStart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}quiet_start'],
        )!,
      ),
      quietEnd: $AppSettingsTable.$converterquietEnd.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}quiet_end'],
        )!,
      ),
      autoGroupEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_group_enabled'],
      )!,
      autoGroupThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_group_threshold'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      pauseShiftedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pause_shifted_day'],
      ),
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NotificationTimeKind, String, String>
  $converternotificationTimeKind =
      const EnumNameConverter<NotificationTimeKind>(
        NotificationTimeKind.values,
      );
  static TypeConverter<ClockTime, int> $converterfixedTime =
      const ClockTimeConverter();
  static TypeConverter<ClockTime, int> $converterrangeStart =
      const ClockTimeConverter();
  static TypeConverter<ClockTime, int> $converterrangeEnd =
      const ClockTimeConverter();
  static JsonTypeConverter2<NotificationMode, String, String>
  $converternotificationMode = const EnumNameConverter<NotificationMode>(
    NotificationMode.values,
  );
  static TypeConverter<ClockTime, int> $converterquietStart =
      const ClockTimeConverter();
  static TypeConverter<ClockTime, int> $converterquietEnd =
      const ClockTimeConverter();
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  /// Always 1: the table holds a single row.
  final int id;
  final int globalReviewScheduleId;

  /// Notification time and notification mode of the whole app, see
  /// `NotificationTimeSettings`.
  final NotificationTimeKind notificationTimeKind;
  final ClockTime fixedTime;
  final ClockTime rangeStart;
  final ClockTime rangeEnd;
  final NotificationMode notificationMode;
  final bool mixGroups;

  /// Delay after which a swiped notification comes back, in minutes; `null`
  /// when a swipe puts it off to the next day.
  final int? swipeReminderMinutes;

  /// Notification safeguards, see `NotificationGuards`.
  final bool smoothDueDates;
  final bool quietHoursEnabled;
  final ClockTime quietStart;
  final ClockTime quietEnd;
  final bool autoGroupEnabled;
  final int autoGroupThreshold;

  /// Start of the global pause, `null` when it is off. It holds every
  /// distillation and every notification back.
  final DateTime? pausedAt;

  /// Last scheduling day whose due dates the global pause moved forward,
  /// `null` when it is off.
  final DateTime? pauseShiftedDay;
  const AppSettingsRow({
    required this.id,
    required this.globalReviewScheduleId,
    required this.notificationTimeKind,
    required this.fixedTime,
    required this.rangeStart,
    required this.rangeEnd,
    required this.notificationMode,
    required this.mixGroups,
    this.swipeReminderMinutes,
    required this.smoothDueDates,
    required this.quietHoursEnabled,
    required this.quietStart,
    required this.quietEnd,
    required this.autoGroupEnabled,
    required this.autoGroupThreshold,
    this.pausedAt,
    this.pauseShiftedDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['global_review_schedule_id'] = Variable<int>(globalReviewScheduleId);
    {
      map['notification_time_kind'] = Variable<String>(
        $AppSettingsTable.$converternotificationTimeKind.toSql(
          notificationTimeKind,
        ),
      );
    }
    {
      map['fixed_time'] = Variable<int>(
        $AppSettingsTable.$converterfixedTime.toSql(fixedTime),
      );
    }
    {
      map['range_start'] = Variable<int>(
        $AppSettingsTable.$converterrangeStart.toSql(rangeStart),
      );
    }
    {
      map['range_end'] = Variable<int>(
        $AppSettingsTable.$converterrangeEnd.toSql(rangeEnd),
      );
    }
    {
      map['notification_mode'] = Variable<String>(
        $AppSettingsTable.$converternotificationMode.toSql(notificationMode),
      );
    }
    map['mix_groups'] = Variable<bool>(mixGroups);
    if (!nullToAbsent || swipeReminderMinutes != null) {
      map['swipe_reminder_minutes'] = Variable<int>(swipeReminderMinutes);
    }
    map['smooth_due_dates'] = Variable<bool>(smoothDueDates);
    map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled);
    {
      map['quiet_start'] = Variable<int>(
        $AppSettingsTable.$converterquietStart.toSql(quietStart),
      );
    }
    {
      map['quiet_end'] = Variable<int>(
        $AppSettingsTable.$converterquietEnd.toSql(quietEnd),
      );
    }
    map['auto_group_enabled'] = Variable<bool>(autoGroupEnabled);
    map['auto_group_threshold'] = Variable<int>(autoGroupThreshold);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    if (!nullToAbsent || pauseShiftedDay != null) {
      map['pause_shifted_day'] = Variable<DateTime>(pauseShiftedDay);
    }
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      globalReviewScheduleId: Value(globalReviewScheduleId),
      notificationTimeKind: Value(notificationTimeKind),
      fixedTime: Value(fixedTime),
      rangeStart: Value(rangeStart),
      rangeEnd: Value(rangeEnd),
      notificationMode: Value(notificationMode),
      mixGroups: Value(mixGroups),
      swipeReminderMinutes: swipeReminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(swipeReminderMinutes),
      smoothDueDates: Value(smoothDueDates),
      quietHoursEnabled: Value(quietHoursEnabled),
      quietStart: Value(quietStart),
      quietEnd: Value(quietEnd),
      autoGroupEnabled: Value(autoGroupEnabled),
      autoGroupThreshold: Value(autoGroupThreshold),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      pauseShiftedDay: pauseShiftedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(pauseShiftedDay),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      globalReviewScheduleId: serializer.fromJson<int>(
        json['globalReviewScheduleId'],
      ),
      notificationTimeKind: $AppSettingsTable.$converternotificationTimeKind
          .fromJson(serializer.fromJson<String>(json['notificationTimeKind'])),
      fixedTime: serializer.fromJson<ClockTime>(json['fixedTime']),
      rangeStart: serializer.fromJson<ClockTime>(json['rangeStart']),
      rangeEnd: serializer.fromJson<ClockTime>(json['rangeEnd']),
      notificationMode: $AppSettingsTable.$converternotificationMode.fromJson(
        serializer.fromJson<String>(json['notificationMode']),
      ),
      mixGroups: serializer.fromJson<bool>(json['mixGroups']),
      swipeReminderMinutes: serializer.fromJson<int?>(
        json['swipeReminderMinutes'],
      ),
      smoothDueDates: serializer.fromJson<bool>(json['smoothDueDates']),
      quietHoursEnabled: serializer.fromJson<bool>(json['quietHoursEnabled']),
      quietStart: serializer.fromJson<ClockTime>(json['quietStart']),
      quietEnd: serializer.fromJson<ClockTime>(json['quietEnd']),
      autoGroupEnabled: serializer.fromJson<bool>(json['autoGroupEnabled']),
      autoGroupThreshold: serializer.fromJson<int>(json['autoGroupThreshold']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      pauseShiftedDay: serializer.fromJson<DateTime?>(json['pauseShiftedDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'globalReviewScheduleId': serializer.toJson<int>(globalReviewScheduleId),
      'notificationTimeKind': serializer.toJson<String>(
        $AppSettingsTable.$converternotificationTimeKind.toJson(
          notificationTimeKind,
        ),
      ),
      'fixedTime': serializer.toJson<ClockTime>(fixedTime),
      'rangeStart': serializer.toJson<ClockTime>(rangeStart),
      'rangeEnd': serializer.toJson<ClockTime>(rangeEnd),
      'notificationMode': serializer.toJson<String>(
        $AppSettingsTable.$converternotificationMode.toJson(notificationMode),
      ),
      'mixGroups': serializer.toJson<bool>(mixGroups),
      'swipeReminderMinutes': serializer.toJson<int?>(swipeReminderMinutes),
      'smoothDueDates': serializer.toJson<bool>(smoothDueDates),
      'quietHoursEnabled': serializer.toJson<bool>(quietHoursEnabled),
      'quietStart': serializer.toJson<ClockTime>(quietStart),
      'quietEnd': serializer.toJson<ClockTime>(quietEnd),
      'autoGroupEnabled': serializer.toJson<bool>(autoGroupEnabled),
      'autoGroupThreshold': serializer.toJson<int>(autoGroupThreshold),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'pauseShiftedDay': serializer.toJson<DateTime?>(pauseShiftedDay),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    int? globalReviewScheduleId,
    NotificationTimeKind? notificationTimeKind,
    ClockTime? fixedTime,
    ClockTime? rangeStart,
    ClockTime? rangeEnd,
    NotificationMode? notificationMode,
    bool? mixGroups,
    Value<int?> swipeReminderMinutes = const Value.absent(),
    bool? smoothDueDates,
    bool? quietHoursEnabled,
    ClockTime? quietStart,
    ClockTime? quietEnd,
    bool? autoGroupEnabled,
    int? autoGroupThreshold,
    Value<DateTime?> pausedAt = const Value.absent(),
    Value<DateTime?> pauseShiftedDay = const Value.absent(),
  }) => AppSettingsRow(
    id: id ?? this.id,
    globalReviewScheduleId:
        globalReviewScheduleId ?? this.globalReviewScheduleId,
    notificationTimeKind: notificationTimeKind ?? this.notificationTimeKind,
    fixedTime: fixedTime ?? this.fixedTime,
    rangeStart: rangeStart ?? this.rangeStart,
    rangeEnd: rangeEnd ?? this.rangeEnd,
    notificationMode: notificationMode ?? this.notificationMode,
    mixGroups: mixGroups ?? this.mixGroups,
    swipeReminderMinutes: swipeReminderMinutes.present
        ? swipeReminderMinutes.value
        : this.swipeReminderMinutes,
    smoothDueDates: smoothDueDates ?? this.smoothDueDates,
    quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    autoGroupEnabled: autoGroupEnabled ?? this.autoGroupEnabled,
    autoGroupThreshold: autoGroupThreshold ?? this.autoGroupThreshold,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    pauseShiftedDay: pauseShiftedDay.present
        ? pauseShiftedDay.value
        : this.pauseShiftedDay,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      globalReviewScheduleId: data.globalReviewScheduleId.present
          ? data.globalReviewScheduleId.value
          : this.globalReviewScheduleId,
      notificationTimeKind: data.notificationTimeKind.present
          ? data.notificationTimeKind.value
          : this.notificationTimeKind,
      fixedTime: data.fixedTime.present ? data.fixedTime.value : this.fixedTime,
      rangeStart: data.rangeStart.present
          ? data.rangeStart.value
          : this.rangeStart,
      rangeEnd: data.rangeEnd.present ? data.rangeEnd.value : this.rangeEnd,
      notificationMode: data.notificationMode.present
          ? data.notificationMode.value
          : this.notificationMode,
      mixGroups: data.mixGroups.present ? data.mixGroups.value : this.mixGroups,
      swipeReminderMinutes: data.swipeReminderMinutes.present
          ? data.swipeReminderMinutes.value
          : this.swipeReminderMinutes,
      smoothDueDates: data.smoothDueDates.present
          ? data.smoothDueDates.value
          : this.smoothDueDates,
      quietHoursEnabled: data.quietHoursEnabled.present
          ? data.quietHoursEnabled.value
          : this.quietHoursEnabled,
      quietStart: data.quietStart.present
          ? data.quietStart.value
          : this.quietStart,
      quietEnd: data.quietEnd.present ? data.quietEnd.value : this.quietEnd,
      autoGroupEnabled: data.autoGroupEnabled.present
          ? data.autoGroupEnabled.value
          : this.autoGroupEnabled,
      autoGroupThreshold: data.autoGroupThreshold.present
          ? data.autoGroupThreshold.value
          : this.autoGroupThreshold,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pauseShiftedDay: data.pauseShiftedDay.present
          ? data.pauseShiftedDay.value
          : this.pauseShiftedDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('globalReviewScheduleId: $globalReviewScheduleId, ')
          ..write('notificationTimeKind: $notificationTimeKind, ')
          ..write('fixedTime: $fixedTime, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('notificationMode: $notificationMode, ')
          ..write('mixGroups: $mixGroups, ')
          ..write('swipeReminderMinutes: $swipeReminderMinutes, ')
          ..write('smoothDueDates: $smoothDueDates, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStart: $quietStart, ')
          ..write('quietEnd: $quietEnd, ')
          ..write('autoGroupEnabled: $autoGroupEnabled, ')
          ..write('autoGroupThreshold: $autoGroupThreshold, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pauseShiftedDay: $pauseShiftedDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    globalReviewScheduleId,
    notificationTimeKind,
    fixedTime,
    rangeStart,
    rangeEnd,
    notificationMode,
    mixGroups,
    swipeReminderMinutes,
    smoothDueDates,
    quietHoursEnabled,
    quietStart,
    quietEnd,
    autoGroupEnabled,
    autoGroupThreshold,
    pausedAt,
    pauseShiftedDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.globalReviewScheduleId == this.globalReviewScheduleId &&
          other.notificationTimeKind == this.notificationTimeKind &&
          other.fixedTime == this.fixedTime &&
          other.rangeStart == this.rangeStart &&
          other.rangeEnd == this.rangeEnd &&
          other.notificationMode == this.notificationMode &&
          other.mixGroups == this.mixGroups &&
          other.swipeReminderMinutes == this.swipeReminderMinutes &&
          other.smoothDueDates == this.smoothDueDates &&
          other.quietHoursEnabled == this.quietHoursEnabled &&
          other.quietStart == this.quietStart &&
          other.quietEnd == this.quietEnd &&
          other.autoGroupEnabled == this.autoGroupEnabled &&
          other.autoGroupThreshold == this.autoGroupThreshold &&
          other.pausedAt == this.pausedAt &&
          other.pauseShiftedDay == this.pauseShiftedDay);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<int> globalReviewScheduleId;
  final Value<NotificationTimeKind> notificationTimeKind;
  final Value<ClockTime> fixedTime;
  final Value<ClockTime> rangeStart;
  final Value<ClockTime> rangeEnd;
  final Value<NotificationMode> notificationMode;
  final Value<bool> mixGroups;
  final Value<int?> swipeReminderMinutes;
  final Value<bool> smoothDueDates;
  final Value<bool> quietHoursEnabled;
  final Value<ClockTime> quietStart;
  final Value<ClockTime> quietEnd;
  final Value<bool> autoGroupEnabled;
  final Value<int> autoGroupThreshold;
  final Value<DateTime?> pausedAt;
  final Value<DateTime?> pauseShiftedDay;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.globalReviewScheduleId = const Value.absent(),
    this.notificationTimeKind = const Value.absent(),
    this.fixedTime = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.notificationMode = const Value.absent(),
    this.mixGroups = const Value.absent(),
    this.swipeReminderMinutes = const Value.absent(),
    this.smoothDueDates = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStart = const Value.absent(),
    this.quietEnd = const Value.absent(),
    this.autoGroupEnabled = const Value.absent(),
    this.autoGroupThreshold = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pauseShiftedDay = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    required int globalReviewScheduleId,
    this.notificationTimeKind = const Value.absent(),
    this.fixedTime = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.notificationMode = const Value.absent(),
    this.mixGroups = const Value.absent(),
    this.swipeReminderMinutes = const Value.absent(),
    this.smoothDueDates = const Value.absent(),
    this.quietHoursEnabled = const Value.absent(),
    this.quietStart = const Value.absent(),
    this.quietEnd = const Value.absent(),
    this.autoGroupEnabled = const Value.absent(),
    this.autoGroupThreshold = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pauseShiftedDay = const Value.absent(),
  }) : globalReviewScheduleId = Value(globalReviewScheduleId);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? globalReviewScheduleId,
    Expression<String>? notificationTimeKind,
    Expression<int>? fixedTime,
    Expression<int>? rangeStart,
    Expression<int>? rangeEnd,
    Expression<String>? notificationMode,
    Expression<bool>? mixGroups,
    Expression<int>? swipeReminderMinutes,
    Expression<bool>? smoothDueDates,
    Expression<bool>? quietHoursEnabled,
    Expression<int>? quietStart,
    Expression<int>? quietEnd,
    Expression<bool>? autoGroupEnabled,
    Expression<int>? autoGroupThreshold,
    Expression<DateTime>? pausedAt,
    Expression<DateTime>? pauseShiftedDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (globalReviewScheduleId != null)
        'global_review_schedule_id': globalReviewScheduleId,
      if (notificationTimeKind != null)
        'notification_time_kind': notificationTimeKind,
      if (fixedTime != null) 'fixed_time': fixedTime,
      if (rangeStart != null) 'range_start': rangeStart,
      if (rangeEnd != null) 'range_end': rangeEnd,
      if (notificationMode != null) 'notification_mode': notificationMode,
      if (mixGroups != null) 'mix_groups': mixGroups,
      if (swipeReminderMinutes != null)
        'swipe_reminder_minutes': swipeReminderMinutes,
      if (smoothDueDates != null) 'smooth_due_dates': smoothDueDates,
      if (quietHoursEnabled != null) 'quiet_hours_enabled': quietHoursEnabled,
      if (quietStart != null) 'quiet_start': quietStart,
      if (quietEnd != null) 'quiet_end': quietEnd,
      if (autoGroupEnabled != null) 'auto_group_enabled': autoGroupEnabled,
      if (autoGroupThreshold != null)
        'auto_group_threshold': autoGroupThreshold,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pauseShiftedDay != null) 'pause_shifted_day': pauseShiftedDay,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? globalReviewScheduleId,
    Value<NotificationTimeKind>? notificationTimeKind,
    Value<ClockTime>? fixedTime,
    Value<ClockTime>? rangeStart,
    Value<ClockTime>? rangeEnd,
    Value<NotificationMode>? notificationMode,
    Value<bool>? mixGroups,
    Value<int?>? swipeReminderMinutes,
    Value<bool>? smoothDueDates,
    Value<bool>? quietHoursEnabled,
    Value<ClockTime>? quietStart,
    Value<ClockTime>? quietEnd,
    Value<bool>? autoGroupEnabled,
    Value<int>? autoGroupThreshold,
    Value<DateTime?>? pausedAt,
    Value<DateTime?>? pauseShiftedDay,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      globalReviewScheduleId:
          globalReviewScheduleId ?? this.globalReviewScheduleId,
      notificationTimeKind: notificationTimeKind ?? this.notificationTimeKind,
      fixedTime: fixedTime ?? this.fixedTime,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      notificationMode: notificationMode ?? this.notificationMode,
      mixGroups: mixGroups ?? this.mixGroups,
      swipeReminderMinutes: swipeReminderMinutes ?? this.swipeReminderMinutes,
      smoothDueDates: smoothDueDates ?? this.smoothDueDates,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStart: quietStart ?? this.quietStart,
      quietEnd: quietEnd ?? this.quietEnd,
      autoGroupEnabled: autoGroupEnabled ?? this.autoGroupEnabled,
      autoGroupThreshold: autoGroupThreshold ?? this.autoGroupThreshold,
      pausedAt: pausedAt ?? this.pausedAt,
      pauseShiftedDay: pauseShiftedDay ?? this.pauseShiftedDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (globalReviewScheduleId.present) {
      map['global_review_schedule_id'] = Variable<int>(
        globalReviewScheduleId.value,
      );
    }
    if (notificationTimeKind.present) {
      map['notification_time_kind'] = Variable<String>(
        $AppSettingsTable.$converternotificationTimeKind.toSql(
          notificationTimeKind.value,
        ),
      );
    }
    if (fixedTime.present) {
      map['fixed_time'] = Variable<int>(
        $AppSettingsTable.$converterfixedTime.toSql(fixedTime.value),
      );
    }
    if (rangeStart.present) {
      map['range_start'] = Variable<int>(
        $AppSettingsTable.$converterrangeStart.toSql(rangeStart.value),
      );
    }
    if (rangeEnd.present) {
      map['range_end'] = Variable<int>(
        $AppSettingsTable.$converterrangeEnd.toSql(rangeEnd.value),
      );
    }
    if (notificationMode.present) {
      map['notification_mode'] = Variable<String>(
        $AppSettingsTable.$converternotificationMode.toSql(
          notificationMode.value,
        ),
      );
    }
    if (mixGroups.present) {
      map['mix_groups'] = Variable<bool>(mixGroups.value);
    }
    if (swipeReminderMinutes.present) {
      map['swipe_reminder_minutes'] = Variable<int>(swipeReminderMinutes.value);
    }
    if (smoothDueDates.present) {
      map['smooth_due_dates'] = Variable<bool>(smoothDueDates.value);
    }
    if (quietHoursEnabled.present) {
      map['quiet_hours_enabled'] = Variable<bool>(quietHoursEnabled.value);
    }
    if (quietStart.present) {
      map['quiet_start'] = Variable<int>(
        $AppSettingsTable.$converterquietStart.toSql(quietStart.value),
      );
    }
    if (quietEnd.present) {
      map['quiet_end'] = Variable<int>(
        $AppSettingsTable.$converterquietEnd.toSql(quietEnd.value),
      );
    }
    if (autoGroupEnabled.present) {
      map['auto_group_enabled'] = Variable<bool>(autoGroupEnabled.value);
    }
    if (autoGroupThreshold.present) {
      map['auto_group_threshold'] = Variable<int>(autoGroupThreshold.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (pauseShiftedDay.present) {
      map['pause_shifted_day'] = Variable<DateTime>(pauseShiftedDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('globalReviewScheduleId: $globalReviewScheduleId, ')
          ..write('notificationTimeKind: $notificationTimeKind, ')
          ..write('fixedTime: $fixedTime, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('notificationMode: $notificationMode, ')
          ..write('mixGroups: $mixGroups, ')
          ..write('swipeReminderMinutes: $swipeReminderMinutes, ')
          ..write('smoothDueDates: $smoothDueDates, ')
          ..write('quietHoursEnabled: $quietHoursEnabled, ')
          ..write('quietStart: $quietStart, ')
          ..write('quietEnd: $quietEnd, ')
          ..write('autoGroupEnabled: $autoGroupEnabled, ')
          ..write('autoGroupThreshold: $autoGroupThreshold, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pauseShiftedDay: $pauseShiftedDay')
          ..write(')'))
        .toString();
  }
}

class $CardGroupsTable extends CardGroups
    with TableInfo<$CardGroupsTable, CardGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewScheduleIdMeta = const VerificationMeta(
    'reviewScheduleId',
  );
  @override
  late final GeneratedColumn<int> reviewScheduleId = GeneratedColumn<int>(
    'review_schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES review_schedules (id)',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AskedSides, String> askedSides =
      GeneratedColumn<String>(
        'asked_sides',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(AskedSides.front.name),
      ).withConverter<AskedSides>($CardGroupsTable.$converteraskedSides);
  @override
  late final GeneratedColumnWithTypeConverter<AfterLastStep, String>
  afterLastStep = GeneratedColumn<String>(
    'after_last_step',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(AfterLastStep.acquired.name),
  ).withConverter<AfterLastStep>($CardGroupsTable.$converterafterLastStep);
  @override
  late final GeneratedColumnWithTypeConverter<RemanenceInterval, String>
  remanenceInterval =
      GeneratedColumn<String>(
        'remanence_interval',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(RemanenceInterval.sixMonths.name),
      ).withConverter<RemanenceInterval>(
        $CardGroupsTable.$converterremanenceInterval,
      );
  static const VerificationMeta _typedAnswerMeta = const VerificationMeta(
    'typedAnswer',
  );
  @override
  late final GeneratedColumn<bool> typedAnswer = GeneratedColumn<bool>(
    'typed_answer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("typed_answer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _backHiddenMeta = const VerificationMeta(
    'backHidden',
  );
  @override
  late final GeneratedColumn<bool> backHidden = GeneratedColumn<bool>(
    'back_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("back_hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    reviewScheduleId,
    createdAt,
    askedSides,
    afterLastStep,
    remanenceInterval,
    typedAnswer,
    backHidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('review_schedule_id')) {
      context.handle(
        _reviewScheduleIdMeta,
        reviewScheduleId.isAcceptableOrUnknown(
          data['review_schedule_id']!,
          _reviewScheduleIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewScheduleIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('typed_answer')) {
      context.handle(
        _typedAnswerMeta,
        typedAnswer.isAcceptableOrUnknown(
          data['typed_answer']!,
          _typedAnswerMeta,
        ),
      );
    }
    if (data.containsKey('back_hidden')) {
      context.handle(
        _backHiddenMeta,
        backHidden.isAcceptableOrUnknown(data['back_hidden']!, _backHiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      reviewScheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_schedule_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      askedSides: $CardGroupsTable.$converteraskedSides.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}asked_sides'],
        )!,
      ),
      afterLastStep: $CardGroupsTable.$converterafterLastStep.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}after_last_step'],
        )!,
      ),
      remanenceInterval: $CardGroupsTable.$converterremanenceInterval.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}remanence_interval'],
        )!,
      ),
      typedAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}typed_answer'],
      )!,
      backHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}back_hidden'],
      )!,
    );
  }

  @override
  $CardGroupsTable createAlias(String alias) {
    return $CardGroupsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AskedSides, String, String> $converteraskedSides =
      const EnumNameConverter<AskedSides>(AskedSides.values);
  static JsonTypeConverter2<AfterLastStep, String, String>
  $converterafterLastStep = const EnumNameConverter<AfterLastStep>(
    AfterLastStep.values,
  );
  static JsonTypeConverter2<RemanenceInterval, String, String>
  $converterremanenceInterval = const EnumNameConverter<RemanenceInterval>(
    RemanenceInterval.values,
  );
}

class CardGroupsCompanion extends UpdateCompanion<CardGroup> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> reviewScheduleId;
  final Value<DateTime> createdAt;
  final Value<AskedSides> askedSides;
  final Value<AfterLastStep> afterLastStep;
  final Value<RemanenceInterval> remanenceInterval;
  final Value<bool> typedAnswer;
  final Value<bool> backHidden;
  const CardGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.reviewScheduleId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.askedSides = const Value.absent(),
    this.afterLastStep = const Value.absent(),
    this.remanenceInterval = const Value.absent(),
    this.typedAnswer = const Value.absent(),
    this.backHidden = const Value.absent(),
  });
  CardGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int reviewScheduleId,
    required DateTime createdAt,
    this.askedSides = const Value.absent(),
    this.afterLastStep = const Value.absent(),
    this.remanenceInterval = const Value.absent(),
    this.typedAnswer = const Value.absent(),
    this.backHidden = const Value.absent(),
  }) : name = Value(name),
       reviewScheduleId = Value(reviewScheduleId),
       createdAt = Value(createdAt);
  static Insertable<CardGroup> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? reviewScheduleId,
    Expression<DateTime>? createdAt,
    Expression<String>? askedSides,
    Expression<String>? afterLastStep,
    Expression<String>? remanenceInterval,
    Expression<bool>? typedAnswer,
    Expression<bool>? backHidden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (reviewScheduleId != null) 'review_schedule_id': reviewScheduleId,
      if (createdAt != null) 'created_at': createdAt,
      if (askedSides != null) 'asked_sides': askedSides,
      if (afterLastStep != null) 'after_last_step': afterLastStep,
      if (remanenceInterval != null) 'remanence_interval': remanenceInterval,
      if (typedAnswer != null) 'typed_answer': typedAnswer,
      if (backHidden != null) 'back_hidden': backHidden,
    });
  }

  CardGroupsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? reviewScheduleId,
    Value<DateTime>? createdAt,
    Value<AskedSides>? askedSides,
    Value<AfterLastStep>? afterLastStep,
    Value<RemanenceInterval>? remanenceInterval,
    Value<bool>? typedAnswer,
    Value<bool>? backHidden,
  }) {
    return CardGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      reviewScheduleId: reviewScheduleId ?? this.reviewScheduleId,
      createdAt: createdAt ?? this.createdAt,
      askedSides: askedSides ?? this.askedSides,
      afterLastStep: afterLastStep ?? this.afterLastStep,
      remanenceInterval: remanenceInterval ?? this.remanenceInterval,
      typedAnswer: typedAnswer ?? this.typedAnswer,
      backHidden: backHidden ?? this.backHidden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (reviewScheduleId.present) {
      map['review_schedule_id'] = Variable<int>(reviewScheduleId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (askedSides.present) {
      map['asked_sides'] = Variable<String>(
        $CardGroupsTable.$converteraskedSides.toSql(askedSides.value),
      );
    }
    if (afterLastStep.present) {
      map['after_last_step'] = Variable<String>(
        $CardGroupsTable.$converterafterLastStep.toSql(afterLastStep.value),
      );
    }
    if (remanenceInterval.present) {
      map['remanence_interval'] = Variable<String>(
        $CardGroupsTable.$converterremanenceInterval.toSql(
          remanenceInterval.value,
        ),
      );
    }
    if (typedAnswer.present) {
      map['typed_answer'] = Variable<bool>(typedAnswer.value);
    }
    if (backHidden.present) {
      map['back_hidden'] = Variable<bool>(backHidden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('reviewScheduleId: $reviewScheduleId, ')
          ..write('createdAt: $createdAt, ')
          ..write('askedSides: $askedSides, ')
          ..write('afterLastStep: $afterLastStep, ')
          ..write('remanenceInterval: $remanenceInterval, ')
          ..write('typedAnswer: $typedAnswer, ')
          ..write('backHidden: $backHidden')
          ..write(')'))
        .toString();
  }
}

class $DistillationsTable extends Distillations
    with TableInfo<$DistillationsTable, Distillation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DistillationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES card_groups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _cardsPerBatchMeta = const VerificationMeta(
    'cardsPerBatch',
  );
  @override
  late final GeneratedColumn<int> cardsPerBatch = GeneratedColumn<int>(
    'cards_per_batch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prioritizeReviewsMeta = const VerificationMeta(
    'prioritizeReviews',
  );
  @override
  late final GeneratedColumn<bool> prioritizeReviews = GeneratedColumn<bool>(
    'prioritize_reviews',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prioritize_reviews" IN (0, 1))',
    ),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastBatchDayMeta = const VerificationMeta(
    'lastBatchDay',
  );
  @override
  late final GeneratedColumn<DateTime> lastBatchDay = GeneratedColumn<DateTime>(
    'last_batch_day',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAdvancedDayMeta = const VerificationMeta(
    'lastAdvancedDay',
  );
  @override
  late final GeneratedColumn<DateTime> lastAdvancedDay =
      GeneratedColumn<DateTime>(
        'last_advanced_day',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    groupId,
    cardsPerBatch,
    prioritizeReviews,
    pausedAt,
    startedAt,
    lastBatchDay,
    lastAdvancedDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'distillations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Distillation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('cards_per_batch')) {
      context.handle(
        _cardsPerBatchMeta,
        cardsPerBatch.isAcceptableOrUnknown(
          data['cards_per_batch']!,
          _cardsPerBatchMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cardsPerBatchMeta);
    }
    if (data.containsKey('prioritize_reviews')) {
      context.handle(
        _prioritizeReviewsMeta,
        prioritizeReviews.isAcceptableOrUnknown(
          data['prioritize_reviews']!,
          _prioritizeReviewsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prioritizeReviewsMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('last_batch_day')) {
      context.handle(
        _lastBatchDayMeta,
        lastBatchDay.isAcceptableOrUnknown(
          data['last_batch_day']!,
          _lastBatchDayMeta,
        ),
      );
    }
    if (data.containsKey('last_advanced_day')) {
      context.handle(
        _lastAdvancedDayMeta,
        lastAdvancedDay.isAcceptableOrUnknown(
          data['last_advanced_day']!,
          _lastAdvancedDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId};
  @override
  Distillation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Distillation(
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      cardsPerBatch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cards_per_batch'],
      )!,
      prioritizeReviews: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prioritize_reviews'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      lastBatchDay: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_batch_day'],
      ),
      lastAdvancedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_advanced_day'],
      ),
    );
  }

  @override
  $DistillationsTable createAlias(String alias) {
    return $DistillationsTable(attachedDatabase, alias);
  }
}

class DistillationsCompanion extends UpdateCompanion<Distillation> {
  final Value<int> groupId;
  final Value<int> cardsPerBatch;
  final Value<bool> prioritizeReviews;
  final Value<DateTime?> pausedAt;
  final Value<DateTime> startedAt;
  final Value<DateTime?> lastBatchDay;
  final Value<DateTime?> lastAdvancedDay;
  const DistillationsCompanion({
    this.groupId = const Value.absent(),
    this.cardsPerBatch = const Value.absent(),
    this.prioritizeReviews = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.lastBatchDay = const Value.absent(),
    this.lastAdvancedDay = const Value.absent(),
  });
  DistillationsCompanion.insert({
    this.groupId = const Value.absent(),
    required int cardsPerBatch,
    required bool prioritizeReviews,
    this.pausedAt = const Value.absent(),
    required DateTime startedAt,
    this.lastBatchDay = const Value.absent(),
    this.lastAdvancedDay = const Value.absent(),
  }) : cardsPerBatch = Value(cardsPerBatch),
       prioritizeReviews = Value(prioritizeReviews),
       startedAt = Value(startedAt);
  static Insertable<Distillation> custom({
    Expression<int>? groupId,
    Expression<int>? cardsPerBatch,
    Expression<bool>? prioritizeReviews,
    Expression<DateTime>? pausedAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? lastBatchDay,
    Expression<DateTime>? lastAdvancedDay,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (cardsPerBatch != null) 'cards_per_batch': cardsPerBatch,
      if (prioritizeReviews != null) 'prioritize_reviews': prioritizeReviews,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (startedAt != null) 'started_at': startedAt,
      if (lastBatchDay != null) 'last_batch_day': lastBatchDay,
      if (lastAdvancedDay != null) 'last_advanced_day': lastAdvancedDay,
    });
  }

  DistillationsCompanion copyWith({
    Value<int>? groupId,
    Value<int>? cardsPerBatch,
    Value<bool>? prioritizeReviews,
    Value<DateTime?>? pausedAt,
    Value<DateTime>? startedAt,
    Value<DateTime?>? lastBatchDay,
    Value<DateTime?>? lastAdvancedDay,
  }) {
    return DistillationsCompanion(
      groupId: groupId ?? this.groupId,
      cardsPerBatch: cardsPerBatch ?? this.cardsPerBatch,
      prioritizeReviews: prioritizeReviews ?? this.prioritizeReviews,
      pausedAt: pausedAt ?? this.pausedAt,
      startedAt: startedAt ?? this.startedAt,
      lastBatchDay: lastBatchDay ?? this.lastBatchDay,
      lastAdvancedDay: lastAdvancedDay ?? this.lastAdvancedDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (cardsPerBatch.present) {
      map['cards_per_batch'] = Variable<int>(cardsPerBatch.value);
    }
    if (prioritizeReviews.present) {
      map['prioritize_reviews'] = Variable<bool>(prioritizeReviews.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (lastBatchDay.present) {
      map['last_batch_day'] = Variable<DateTime>(lastBatchDay.value);
    }
    if (lastAdvancedDay.present) {
      map['last_advanced_day'] = Variable<DateTime>(lastAdvancedDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DistillationsCompanion(')
          ..write('groupId: $groupId, ')
          ..write('cardsPerBatch: $cardsPerBatch, ')
          ..write('prioritizeReviews: $prioritizeReviews, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastBatchDay: $lastBatchDay, ')
          ..write('lastAdvancedDay: $lastAdvancedDay')
          ..write(')'))
        .toString();
  }
}

class $FlashcardsTable extends Flashcards
    with TableInfo<$FlashcardsTable, Flashcard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlashcardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES card_groups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _frontTextMeta = const VerificationMeta(
    'frontText',
  );
  @override
  late final GeneratedColumn<String> frontText = GeneratedColumn<String>(
    'front_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frontImagePathMeta = const VerificationMeta(
    'frontImagePath',
  );
  @override
  late final GeneratedColumn<String> frontImagePath = GeneratedColumn<String>(
    'front_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backTextMeta = const VerificationMeta(
    'backText',
  );
  @override
  late final GeneratedColumn<String> backText = GeneratedColumn<String>(
    'back_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backImagePathMeta = const VerificationMeta(
    'backImagePath',
  );
  @override
  late final GeneratedColumn<String> backImagePath = GeneratedColumn<String>(
    'back_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardState>($FlashcardsTable.$converterstate);
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta(
    'notifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> notifiedAt = GeneratedColumn<DateTime>(
    'notified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindAtMeta = const VerificationMeta(
    'remindAt',
  );
  @override
  late final GeneratedColumn<DateTime> remindAt = GeneratedColumn<DateTime>(
    'remind_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _queuePositionMeta = const VerificationMeta(
    'queuePosition',
  );
  @override
  late final GeneratedColumn<int> queuePosition = GeneratedColumn<int>(
    'queue_position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    frontText,
    frontImagePath,
    backText,
    backImagePath,
    createdAt,
    state,
    step,
    dueAt,
    lastReviewedAt,
    notifiedAt,
    remindAt,
    queuePosition,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flashcards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Flashcard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('front_text')) {
      context.handle(
        _frontTextMeta,
        frontText.isAcceptableOrUnknown(data['front_text']!, _frontTextMeta),
      );
    }
    if (data.containsKey('front_image_path')) {
      context.handle(
        _frontImagePathMeta,
        frontImagePath.isAcceptableOrUnknown(
          data['front_image_path']!,
          _frontImagePathMeta,
        ),
      );
    }
    if (data.containsKey('back_text')) {
      context.handle(
        _backTextMeta,
        backText.isAcceptableOrUnknown(data['back_text']!, _backTextMeta),
      );
    }
    if (data.containsKey('back_image_path')) {
      context.handle(
        _backImagePathMeta,
        backImagePath.isAcceptableOrUnknown(
          data['back_image_path']!,
          _backImagePathMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('notified_at')) {
      context.handle(
        _notifiedAtMeta,
        notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta),
      );
    }
    if (data.containsKey('remind_at')) {
      context.handle(
        _remindAtMeta,
        remindAt.isAcceptableOrUnknown(data['remind_at']!, _remindAtMeta),
      );
    }
    if (data.containsKey('queue_position')) {
      context.handle(
        _queuePositionMeta,
        queuePosition.isAcceptableOrUnknown(
          data['queue_position']!,
          _queuePositionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Flashcard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Flashcard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      frontText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_text'],
      ),
      frontImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_image_path'],
      ),
      backText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back_text'],
      ),
      backImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back_image_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      state: $FlashcardsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      notifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}notified_at'],
      ),
      remindAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}remind_at'],
      ),
      queuePosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_position'],
      ),
    );
  }

  @override
  $FlashcardsTable createAlias(String alias) {
    return $FlashcardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardState, String, String> $converterstate =
      const EnumNameConverter<CardState>(CardState.values);
}

class FlashcardsCompanion extends UpdateCompanion<Flashcard> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<String?> frontText;
  final Value<String?> frontImagePath;
  final Value<String?> backText;
  final Value<String?> backImagePath;
  final Value<DateTime> createdAt;
  final Value<CardState> state;
  final Value<int?> step;
  final Value<DateTime?> dueAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime?> notifiedAt;
  final Value<DateTime?> remindAt;
  final Value<int?> queuePosition;
  const FlashcardsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.frontText = const Value.absent(),
    this.frontImagePath = const Value.absent(),
    this.backText = const Value.absent(),
    this.backImagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.state = const Value.absent(),
    this.step = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.remindAt = const Value.absent(),
    this.queuePosition = const Value.absent(),
  });
  FlashcardsCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    this.frontText = const Value.absent(),
    this.frontImagePath = const Value.absent(),
    this.backText = const Value.absent(),
    this.backImagePath = const Value.absent(),
    required DateTime createdAt,
    required CardState state,
    this.step = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.remindAt = const Value.absent(),
    this.queuePosition = const Value.absent(),
  }) : groupId = Value(groupId),
       createdAt = Value(createdAt),
       state = Value(state);
  static Insertable<Flashcard> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<String>? frontText,
    Expression<String>? frontImagePath,
    Expression<String>? backText,
    Expression<String>? backImagePath,
    Expression<DateTime>? createdAt,
    Expression<String>? state,
    Expression<int>? step,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? notifiedAt,
    Expression<DateTime>? remindAt,
    Expression<int>? queuePosition,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (frontText != null) 'front_text': frontText,
      if (frontImagePath != null) 'front_image_path': frontImagePath,
      if (backText != null) 'back_text': backText,
      if (backImagePath != null) 'back_image_path': backImagePath,
      if (createdAt != null) 'created_at': createdAt,
      if (state != null) 'state': state,
      if (step != null) 'step': step,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (remindAt != null) 'remind_at': remindAt,
      if (queuePosition != null) 'queue_position': queuePosition,
    });
  }

  FlashcardsCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<String?>? frontText,
    Value<String?>? frontImagePath,
    Value<String?>? backText,
    Value<String?>? backImagePath,
    Value<DateTime>? createdAt,
    Value<CardState>? state,
    Value<int?>? step,
    Value<DateTime?>? dueAt,
    Value<DateTime?>? lastReviewedAt,
    Value<DateTime?>? notifiedAt,
    Value<DateTime?>? remindAt,
    Value<int?>? queuePosition,
  }) {
    return FlashcardsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      frontText: frontText ?? this.frontText,
      frontImagePath: frontImagePath ?? this.frontImagePath,
      backText: backText ?? this.backText,
      backImagePath: backImagePath ?? this.backImagePath,
      createdAt: createdAt ?? this.createdAt,
      state: state ?? this.state,
      step: step ?? this.step,
      dueAt: dueAt ?? this.dueAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      remindAt: remindAt ?? this.remindAt,
      queuePosition: queuePosition ?? this.queuePosition,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (frontText.present) {
      map['front_text'] = Variable<String>(frontText.value);
    }
    if (frontImagePath.present) {
      map['front_image_path'] = Variable<String>(frontImagePath.value);
    }
    if (backText.present) {
      map['back_text'] = Variable<String>(backText.value);
    }
    if (backImagePath.present) {
      map['back_image_path'] = Variable<String>(backImagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $FlashcardsTable.$converterstate.toSql(state.value),
      );
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<DateTime>(notifiedAt.value);
    }
    if (remindAt.present) {
      map['remind_at'] = Variable<DateTime>(remindAt.value);
    }
    if (queuePosition.present) {
      map['queue_position'] = Variable<int>(queuePosition.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('frontText: $frontText, ')
          ..write('frontImagePath: $frontImagePath, ')
          ..write('backText: $backText, ')
          ..write('backImagePath: $backImagePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('step: $step, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('remindAt: $remindAt, ')
          ..write('queuePosition: $queuePosition')
          ..write(')'))
        .toString();
  }
}

class $ReviewRecordsTable extends ReviewRecords
    with TableInfo<$ReviewRecordsTable, ReviewRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES flashcards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReviewOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReviewOutcome>($ReviewRecordsTable.$converteroutcome);
  static const VerificationMeta _isBonusMeta = const VerificationMeta(
    'isBonus',
  );
  @override
  late final GeneratedColumn<bool> isBonus = GeneratedColumn<bool>(
    'is_bonus',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bonus" IN (0, 1))',
    ),
  );
  static const VerificationMeta _stepBeforeMeta = const VerificationMeta(
    'stepBefore',
  );
  @override
  late final GeneratedColumn<int> stepBefore = GeneratedColumn<int>(
    'step_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepAfterMeta = const VerificationMeta(
    'stepAfter',
  );
  @override
  late final GeneratedColumn<int> stepAfter = GeneratedColumn<int>(
    'step_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardState?, String> stateAfter =
      GeneratedColumn<String>(
        'state_after',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<CardState?>($ReviewRecordsTable.$converterstateAftern);
  static const VerificationMeta _dueAtAfterMeta = const VerificationMeta(
    'dueAtAfter',
  );
  @override
  late final GeneratedColumn<DateTime> dueAtAfter = GeneratedColumn<DateTime>(
    'due_at_after',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReviewSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReviewSource>($ReviewRecordsTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    reviewedAt,
    outcome,
    isBonus,
    stepBefore,
    stepAfter,
    stateAfter,
    dueAtAfter,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('is_bonus')) {
      context.handle(
        _isBonusMeta,
        isBonus.isAcceptableOrUnknown(data['is_bonus']!, _isBonusMeta),
      );
    } else if (isInserting) {
      context.missing(_isBonusMeta);
    }
    if (data.containsKey('step_before')) {
      context.handle(
        _stepBeforeMeta,
        stepBefore.isAcceptableOrUnknown(data['step_before']!, _stepBeforeMeta),
      );
    }
    if (data.containsKey('step_after')) {
      context.handle(
        _stepAfterMeta,
        stepAfter.isAcceptableOrUnknown(data['step_after']!, _stepAfterMeta),
      );
    }
    if (data.containsKey('due_at_after')) {
      context.handle(
        _dueAtAfterMeta,
        dueAtAfter.isAcceptableOrUnknown(
          data['due_at_after']!,
          _dueAtAfterMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      outcome: $ReviewRecordsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      isBonus: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bonus'],
      )!,
      stepBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_before'],
      ),
      stepAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_after'],
      ),
      stateAfter: $ReviewRecordsTable.$converterstateAftern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state_after'],
        ),
      ),
      dueAtAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at_after'],
      ),
      source: $ReviewRecordsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
    );
  }

  @override
  $ReviewRecordsTable createAlias(String alias) {
    return $ReviewRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReviewOutcome, String, String> $converteroutcome =
      const EnumNameConverter<ReviewOutcome>(ReviewOutcome.values);
  static JsonTypeConverter2<CardState, String, String> $converterstateAfter =
      const EnumNameConverter<CardState>(CardState.values);
  static JsonTypeConverter2<CardState?, String?, String?>
  $converterstateAftern = JsonTypeConverter2.asNullable($converterstateAfter);
  static JsonTypeConverter2<ReviewSource, String, String> $convertersource =
      const EnumNameConverter<ReviewSource>(ReviewSource.values);
}

class ReviewRecordsCompanion extends UpdateCompanion<ReviewRecord> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<DateTime> reviewedAt;
  final Value<ReviewOutcome> outcome;
  final Value<bool> isBonus;
  final Value<int?> stepBefore;
  final Value<int?> stepAfter;
  final Value<CardState?> stateAfter;
  final Value<DateTime?> dueAtAfter;
  final Value<ReviewSource> source;
  const ReviewRecordsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.isBonus = const Value.absent(),
    this.stepBefore = const Value.absent(),
    this.stepAfter = const Value.absent(),
    this.stateAfter = const Value.absent(),
    this.dueAtAfter = const Value.absent(),
    this.source = const Value.absent(),
  });
  ReviewRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required DateTime reviewedAt,
    required ReviewOutcome outcome,
    required bool isBonus,
    this.stepBefore = const Value.absent(),
    this.stepAfter = const Value.absent(),
    this.stateAfter = const Value.absent(),
    this.dueAtAfter = const Value.absent(),
    required ReviewSource source,
  }) : cardId = Value(cardId),
       reviewedAt = Value(reviewedAt),
       outcome = Value(outcome),
       isBonus = Value(isBonus),
       source = Value(source);
  static Insertable<ReviewRecord> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<DateTime>? reviewedAt,
    Expression<String>? outcome,
    Expression<bool>? isBonus,
    Expression<int>? stepBefore,
    Expression<int>? stepAfter,
    Expression<String>? stateAfter,
    Expression<DateTime>? dueAtAfter,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (outcome != null) 'outcome': outcome,
      if (isBonus != null) 'is_bonus': isBonus,
      if (stepBefore != null) 'step_before': stepBefore,
      if (stepAfter != null) 'step_after': stepAfter,
      if (stateAfter != null) 'state_after': stateAfter,
      if (dueAtAfter != null) 'due_at_after': dueAtAfter,
      if (source != null) 'source': source,
    });
  }

  ReviewRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<DateTime>? reviewedAt,
    Value<ReviewOutcome>? outcome,
    Value<bool>? isBonus,
    Value<int?>? stepBefore,
    Value<int?>? stepAfter,
    Value<CardState?>? stateAfter,
    Value<DateTime?>? dueAtAfter,
    Value<ReviewSource>? source,
  }) {
    return ReviewRecordsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      outcome: outcome ?? this.outcome,
      isBonus: isBonus ?? this.isBonus,
      stepBefore: stepBefore ?? this.stepBefore,
      stepAfter: stepAfter ?? this.stepAfter,
      stateAfter: stateAfter ?? this.stateAfter,
      dueAtAfter: dueAtAfter ?? this.dueAtAfter,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $ReviewRecordsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (isBonus.present) {
      map['is_bonus'] = Variable<bool>(isBonus.value);
    }
    if (stepBefore.present) {
      map['step_before'] = Variable<int>(stepBefore.value);
    }
    if (stepAfter.present) {
      map['step_after'] = Variable<int>(stepAfter.value);
    }
    if (stateAfter.present) {
      map['state_after'] = Variable<String>(
        $ReviewRecordsTable.$converterstateAftern.toSql(stateAfter.value),
      );
    }
    if (dueAtAfter.present) {
      map['due_at_after'] = Variable<DateTime>(dueAtAfter.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ReviewRecordsTable.$convertersource.toSql(source.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRecordsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('outcome: $outcome, ')
          ..write('isBonus: $isBonus, ')
          ..write('stepBefore: $stepBefore, ')
          ..write('stepAfter: $stepAfter, ')
          ..write('stateAfter: $stateAfter, ')
          ..write('dueAtAfter: $dueAtAfter, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

abstract class _$AlambicDatabase extends GeneratedDatabase {
  _$AlambicDatabase(QueryExecutor e) : super(e);
  $AlambicDatabaseManager get managers => $AlambicDatabaseManager(this);
  late final $ReviewSchedulesTable reviewSchedules = $ReviewSchedulesTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $CardGroupsTable cardGroups = $CardGroupsTable(this);
  late final $DistillationsTable distillations = $DistillationsTable(this);
  late final $FlashcardsTable flashcards = $FlashcardsTable(this);
  late final $ReviewRecordsTable reviewRecords = $ReviewRecordsTable(this);
  late final Index flashcardsDueAt = Index(
    'flashcards_due_at',
    'CREATE INDEX flashcards_due_at ON flashcards (due_at)',
  );
  late final Index reviewRecordsReviewedAt = Index(
    'review_records_reviewed_at',
    'CREATE INDEX review_records_reviewed_at ON review_records (reviewed_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    reviewSchedules,
    appSettings,
    cardGroups,
    distillations,
    flashcards,
    reviewRecords,
    flashcardsDueAt,
    reviewRecordsReviewedAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'card_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('distillations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'card_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('flashcards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'flashcards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ReviewSchedulesTableCreateCompanionBuilder =
    ReviewSchedulesCompanion Function({
      Value<int> id,
      required String name,
      Value<BuiltInReviewScheduleKey?> builtInKey,
      required List<ReviewScheduleInterval> intervals,
      required FailureBehavior failureBehavior,
    });
typedef $$ReviewSchedulesTableUpdateCompanionBuilder =
    ReviewSchedulesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<BuiltInReviewScheduleKey?> builtInKey,
      Value<List<ReviewScheduleInterval>> intervals,
      Value<FailureBehavior> failureBehavior,
    });

final class $$ReviewSchedulesTableReferences
    extends
        BaseReferences<
          _$AlambicDatabase,
          $ReviewSchedulesTable,
          ReviewSchedule
        > {
  $$ReviewSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$AppSettingsTable, List<AppSettingsRow>>
  _appSettingsRefsTable(_$AlambicDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettings,
    aliasName: 'review_schedules__id__app_settings__global_review_schedule_id',
  );

  $$AppSettingsTableProcessedTableManager get appSettingsRefs {
    final manager = $$AppSettingsTableTableManager($_db, $_db.appSettings)
        .filter(
          (f) =>
              f.globalReviewScheduleId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_appSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardGroupsTable, List<CardGroup>>
  _cardGroupsRefsTable(_$AlambicDatabase db) => MultiTypedResultKey.fromTable(
    db.cardGroups,
    aliasName: 'review_schedules__id__card_groups__review_schedule_id',
  );

  $$CardGroupsTableProcessedTableManager get cardGroupsRefs {
    final manager = $$CardGroupsTableTableManager(
      $_db,
      $_db.cardGroups,
    ).filter((f) => f.reviewScheduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReviewSchedulesTableFilterComposer
    extends Composer<_$AlambicDatabase, $ReviewSchedulesTable> {
  $$ReviewSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    BuiltInReviewScheduleKey?,
    BuiltInReviewScheduleKey,
    String
  >
  get builtInKey => $composableBuilder(
    column: $table.builtInKey,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<ReviewScheduleInterval>,
    List<ReviewScheduleInterval>,
    String
  >
  get intervals => $composableBuilder(
    column: $table.intervals,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<FailureBehavior, FailureBehavior, String>
  get failureBehavior => $composableBuilder(
    column: $table.failureBehavior,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> appSettingsRefs(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.globalReviewScheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardGroupsRefs(
    Expression<bool> Function($$CardGroupsTableFilterComposer f) f,
  ) {
    final $$CardGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.reviewScheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableFilterComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReviewSchedulesTableOrderingComposer
    extends Composer<_$AlambicDatabase, $ReviewSchedulesTable> {
  $$ReviewSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get builtInKey => $composableBuilder(
    column: $table.builtInKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervals => $composableBuilder(
    column: $table.intervals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureBehavior => $composableBuilder(
    column: $table.failureBehavior,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewSchedulesTableAnnotationComposer
    extends Composer<_$AlambicDatabase, $ReviewSchedulesTable> {
  $$ReviewSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BuiltInReviewScheduleKey?, String>
  get builtInKey => $composableBuilder(
    column: $table.builtInKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<ReviewScheduleInterval>, String>
  get intervals =>
      $composableBuilder(column: $table.intervals, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FailureBehavior, String>
  get failureBehavior => $composableBuilder(
    column: $table.failureBehavior,
    builder: (column) => column,
  );

  Expression<T> appSettingsRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.globalReviewScheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardGroupsRefs<T extends Object>(
    Expression<T> Function($$CardGroupsTableAnnotationComposer a) f,
  ) {
    final $$CardGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.reviewScheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReviewSchedulesTableTableManager
    extends
        RootTableManager<
          _$AlambicDatabase,
          $ReviewSchedulesTable,
          ReviewSchedule,
          $$ReviewSchedulesTableFilterComposer,
          $$ReviewSchedulesTableOrderingComposer,
          $$ReviewSchedulesTableAnnotationComposer,
          $$ReviewSchedulesTableCreateCompanionBuilder,
          $$ReviewSchedulesTableUpdateCompanionBuilder,
          (ReviewSchedule, $$ReviewSchedulesTableReferences),
          ReviewSchedule,
          PrefetchHooks Function({bool appSettingsRefs, bool cardGroupsRefs})
        > {
  $$ReviewSchedulesTableTableManager(
    _$AlambicDatabase db,
    $ReviewSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<BuiltInReviewScheduleKey?> builtInKey =
                    const Value.absent(),
                Value<List<ReviewScheduleInterval>> intervals =
                    const Value.absent(),
                Value<FailureBehavior> failureBehavior = const Value.absent(),
              }) => ReviewSchedulesCompanion(
                id: id,
                name: name,
                builtInKey: builtInKey,
                intervals: intervals,
                failureBehavior: failureBehavior,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<BuiltInReviewScheduleKey?> builtInKey =
                    const Value.absent(),
                required List<ReviewScheduleInterval> intervals,
                required FailureBehavior failureBehavior,
              }) => ReviewSchedulesCompanion.insert(
                id: id,
                name: name,
                builtInKey: builtInKey,
                intervals: intervals,
                failureBehavior: failureBehavior,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewSchedulesTable, ReviewSchedule>(table),
                  $$ReviewSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({appSettingsRefs = false, cardGroupsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (appSettingsRefs) db.appSettings,
                    if (cardGroupsRefs) db.cardGroups,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (appSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReviewSchedule,
                          $ReviewSchedulesTable,
                          AppSettingsRow,
                          $AppSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReviewSchedulesTableReferences
                              ._appSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReviewSchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'global_review_schedule_id',
                          typedResults: items,
                        ),
                      if (cardGroupsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReviewSchedule,
                          $ReviewSchedulesTable,
                          CardGroup,
                          $CardGroupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReviewSchedulesTableReferences
                              ._cardGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReviewSchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).cardGroupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'review_schedule_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ReviewSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AlambicDatabase,
      $ReviewSchedulesTable,
      ReviewSchedule,
      $$ReviewSchedulesTableFilterComposer,
      $$ReviewSchedulesTableOrderingComposer,
      $$ReviewSchedulesTableAnnotationComposer,
      $$ReviewSchedulesTableCreateCompanionBuilder,
      $$ReviewSchedulesTableUpdateCompanionBuilder,
      (ReviewSchedule, $$ReviewSchedulesTableReferences),
      ReviewSchedule,
      PrefetchHooks Function({bool appSettingsRefs, bool cardGroupsRefs})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      required int globalReviewScheduleId,
      Value<NotificationTimeKind> notificationTimeKind,
      Value<ClockTime> fixedTime,
      Value<ClockTime> rangeStart,
      Value<ClockTime> rangeEnd,
      Value<NotificationMode> notificationMode,
      Value<bool> mixGroups,
      Value<int?> swipeReminderMinutes,
      Value<bool> smoothDueDates,
      Value<bool> quietHoursEnabled,
      Value<ClockTime> quietStart,
      Value<ClockTime> quietEnd,
      Value<bool> autoGroupEnabled,
      Value<int> autoGroupThreshold,
      Value<DateTime?> pausedAt,
      Value<DateTime?> pauseShiftedDay,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> globalReviewScheduleId,
      Value<NotificationTimeKind> notificationTimeKind,
      Value<ClockTime> fixedTime,
      Value<ClockTime> rangeStart,
      Value<ClockTime> rangeEnd,
      Value<NotificationMode> notificationMode,
      Value<bool> mixGroups,
      Value<int?> swipeReminderMinutes,
      Value<bool> smoothDueDates,
      Value<bool> quietHoursEnabled,
      Value<ClockTime> quietStart,
      Value<ClockTime> quietEnd,
      Value<bool> autoGroupEnabled,
      Value<int> autoGroupThreshold,
      Value<DateTime?> pausedAt,
      Value<DateTime?> pauseShiftedDay,
    });

final class $$AppSettingsTableReferences
    extends
        BaseReferences<_$AlambicDatabase, $AppSettingsTable, AppSettingsRow> {
  $$AppSettingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReviewSchedulesTable _globalReviewScheduleIdTable(
    _$AlambicDatabase db,
  ) => db.reviewSchedules.createAlias(
    'app_settings__global_review_schedule_id__review_schedules__id',
  );

  $$ReviewSchedulesTableProcessedTableManager get globalReviewScheduleId {
    final $_column = $_itemColumn<int>('global_review_schedule_id')!;

    final manager = $$ReviewSchedulesTableTableManager(
      $_db,
      $_db.reviewSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _globalReviewScheduleIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppSettingsTableFilterComposer
    extends Composer<_$AlambicDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    NotificationTimeKind,
    NotificationTimeKind,
    String
  >
  get notificationTimeKind => $composableBuilder(
    column: $table.notificationTimeKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ClockTime, ClockTime, int> get fixedTime =>
      $composableBuilder(
        column: $table.fixedTime,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ClockTime, ClockTime, int> get rangeStart =>
      $composableBuilder(
        column: $table.rangeStart,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ClockTime, ClockTime, int> get rangeEnd =>
      $composableBuilder(
        column: $table.rangeEnd,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<NotificationMode, NotificationMode, String>
  get notificationMode => $composableBuilder(
    column: $table.notificationMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get mixGroups => $composableBuilder(
    column: $table.mixGroups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get swipeReminderMinutes => $composableBuilder(
    column: $table.swipeReminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smoothDueDates => $composableBuilder(
    column: $table.smoothDueDates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ClockTime, ClockTime, int> get quietStart =>
      $composableBuilder(
        column: $table.quietStart,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ClockTime, ClockTime, int> get quietEnd =>
      $composableBuilder(
        column: $table.quietEnd,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get autoGroupEnabled => $composableBuilder(
    column: $table.autoGroupEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoGroupThreshold => $composableBuilder(
    column: $table.autoGroupThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pauseShiftedDay => $composableBuilder(
    column: $table.pauseShiftedDay,
    builder: (column) => ColumnFilters(column),
  );

  $$ReviewSchedulesTableFilterComposer get globalReviewScheduleId {
    final $$ReviewSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.globalReviewScheduleId,
      referencedTable: $db.reviewSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.reviewSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AlambicDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationTimeKind => $composableBuilder(
    column: $table.notificationTimeKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedTime => $composableBuilder(
    column: $table.fixedTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationMode => $composableBuilder(
    column: $table.notificationMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mixGroups => $composableBuilder(
    column: $table.mixGroups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get swipeReminderMinutes => $composableBuilder(
    column: $table.swipeReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smoothDueDates => $composableBuilder(
    column: $table.smoothDueDates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietStart => $composableBuilder(
    column: $table.quietStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quietEnd => $composableBuilder(
    column: $table.quietEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoGroupEnabled => $composableBuilder(
    column: $table.autoGroupEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoGroupThreshold => $composableBuilder(
    column: $table.autoGroupThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pauseShiftedDay => $composableBuilder(
    column: $table.pauseShiftedDay,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReviewSchedulesTableOrderingComposer get globalReviewScheduleId {
    final $$ReviewSchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.globalReviewScheduleId,
      referencedTable: $db.reviewSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewSchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.reviewSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AlambicDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NotificationTimeKind, String>
  get notificationTimeKind => $composableBuilder(
    column: $table.notificationTimeKind,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ClockTime, int> get fixedTime =>
      $composableBuilder(column: $table.fixedTime, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ClockTime, int> get rangeStart =>
      $composableBuilder(
        column: $table.rangeStart,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ClockTime, int> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NotificationMode, String>
  get notificationMode => $composableBuilder(
    column: $table.notificationMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get mixGroups =>
      $composableBuilder(column: $table.mixGroups, builder: (column) => column);

  GeneratedColumn<int> get swipeReminderMinutes => $composableBuilder(
    column: $table.swipeReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smoothDueDates => $composableBuilder(
    column: $table.smoothDueDates,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get quietHoursEnabled => $composableBuilder(
    column: $table.quietHoursEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ClockTime, int> get quietStart =>
      $composableBuilder(
        column: $table.quietStart,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ClockTime, int> get quietEnd =>
      $composableBuilder(column: $table.quietEnd, builder: (column) => column);

  GeneratedColumn<bool> get autoGroupEnabled => $composableBuilder(
    column: $table.autoGroupEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoGroupThreshold => $composableBuilder(
    column: $table.autoGroupThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pauseShiftedDay => $composableBuilder(
    column: $table.pauseShiftedDay,
    builder: (column) => column,
  );

  $$ReviewSchedulesTableAnnotationComposer get globalReviewScheduleId {
    final $$ReviewSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.globalReviewScheduleId,
      referencedTable: $db.reviewSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AlambicDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (AppSettingsRow, $$AppSettingsTableReferences),
          AppSettingsRow,
          PrefetchHooks Function({bool globalReviewScheduleId})
        > {
  $$AppSettingsTableTableManager(_$AlambicDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> globalReviewScheduleId = const Value.absent(),
                Value<NotificationTimeKind> notificationTimeKind =
                    const Value.absent(),
                Value<ClockTime> fixedTime = const Value.absent(),
                Value<ClockTime> rangeStart = const Value.absent(),
                Value<ClockTime> rangeEnd = const Value.absent(),
                Value<NotificationMode> notificationMode = const Value.absent(),
                Value<bool> mixGroups = const Value.absent(),
                Value<int?> swipeReminderMinutes = const Value.absent(),
                Value<bool> smoothDueDates = const Value.absent(),
                Value<bool> quietHoursEnabled = const Value.absent(),
                Value<ClockTime> quietStart = const Value.absent(),
                Value<ClockTime> quietEnd = const Value.absent(),
                Value<bool> autoGroupEnabled = const Value.absent(),
                Value<int> autoGroupThreshold = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime?> pauseShiftedDay = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                globalReviewScheduleId: globalReviewScheduleId,
                notificationTimeKind: notificationTimeKind,
                fixedTime: fixedTime,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                notificationMode: notificationMode,
                mixGroups: mixGroups,
                swipeReminderMinutes: swipeReminderMinutes,
                smoothDueDates: smoothDueDates,
                quietHoursEnabled: quietHoursEnabled,
                quietStart: quietStart,
                quietEnd: quietEnd,
                autoGroupEnabled: autoGroupEnabled,
                autoGroupThreshold: autoGroupThreshold,
                pausedAt: pausedAt,
                pauseShiftedDay: pauseShiftedDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int globalReviewScheduleId,
                Value<NotificationTimeKind> notificationTimeKind =
                    const Value.absent(),
                Value<ClockTime> fixedTime = const Value.absent(),
                Value<ClockTime> rangeStart = const Value.absent(),
                Value<ClockTime> rangeEnd = const Value.absent(),
                Value<NotificationMode> notificationMode = const Value.absent(),
                Value<bool> mixGroups = const Value.absent(),
                Value<int?> swipeReminderMinutes = const Value.absent(),
                Value<bool> smoothDueDates = const Value.absent(),
                Value<bool> quietHoursEnabled = const Value.absent(),
                Value<ClockTime> quietStart = const Value.absent(),
                Value<ClockTime> quietEnd = const Value.absent(),
                Value<bool> autoGroupEnabled = const Value.absent(),
                Value<int> autoGroupThreshold = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime?> pauseShiftedDay = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                globalReviewScheduleId: globalReviewScheduleId,
                notificationTimeKind: notificationTimeKind,
                fixedTime: fixedTime,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                notificationMode: notificationMode,
                mixGroups: mixGroups,
                swipeReminderMinutes: swipeReminderMinutes,
                smoothDueDates: smoothDueDates,
                quietHoursEnabled: quietHoursEnabled,
                quietStart: quietStart,
                quietEnd: quietEnd,
                autoGroupEnabled: autoGroupEnabled,
                autoGroupThreshold: autoGroupThreshold,
                pausedAt: pausedAt,
                pauseShiftedDay: pauseShiftedDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingsRow>(table),
                  $$AppSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({globalReviewScheduleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (globalReviewScheduleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.globalReviewScheduleId,
                        referencedTable: $$AppSettingsTableReferences
                            ._globalReviewScheduleIdTable(db),
                        referencedColumn: $$AppSettingsTableReferences
                            ._globalReviewScheduleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlambicDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (AppSettingsRow, $$AppSettingsTableReferences),
      AppSettingsRow,
      PrefetchHooks Function({bool globalReviewScheduleId})
    >;
typedef $$CardGroupsTableCreateCompanionBuilder = CardGroupsCompanion Function({
  Value<int> id,
  required String name,
  required int reviewScheduleId,
  required DateTime createdAt,
  Value<AskedSides> askedSides,
  Value<AfterLastStep> afterLastStep,
  Value<RemanenceInterval> remanenceInterval,
  Value<bool> typedAnswer,
  Value<bool> backHidden,
});
typedef $$CardGroupsTableUpdateCompanionBuilder = CardGroupsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> reviewScheduleId,
  Value<DateTime> createdAt,
  Value<AskedSides> askedSides,
  Value<AfterLastStep> afterLastStep,
  Value<RemanenceInterval> remanenceInterval,
  Value<bool> typedAnswer,
  Value<bool> backHidden,
});

final class $$CardGroupsTableReferences
    extends BaseReferences<_$AlambicDatabase, $CardGroupsTable, CardGroup> {
  $$CardGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReviewSchedulesTable _reviewScheduleIdTable(_$AlambicDatabase db) =>
      db.reviewSchedules.createAlias(
        'card_groups__review_schedule_id__review_schedules__id',
      );

  $$ReviewSchedulesTableProcessedTableManager get reviewScheduleId {
    final $_column = $_itemColumn<int>('review_schedule_id')!;

    final manager = $$ReviewSchedulesTableTableManager(
      $_db,
      $_db.reviewSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reviewScheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DistillationsTable, List<Distillation>>
  _distillationsRefsTable(_$AlambicDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.distillations,
        aliasName: 'card_groups__id__distillations__group_id',
      );

  $$DistillationsTableProcessedTableManager get distillationsRefs {
    final manager = $$DistillationsTableTableManager(
      $_db,
      $_db.distillations,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_distillationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FlashcardsTable, List<Flashcard>>
  _flashcardsRefsTable(_$AlambicDatabase db) => MultiTypedResultKey.fromTable(
    db.flashcards,
    aliasName: 'card_groups__id__flashcards__group_id',
  );

  $$FlashcardsTableProcessedTableManager get flashcardsRefs {
    final manager = $$FlashcardsTableTableManager(
      $_db,
      $_db.flashcards,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_flashcardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardGroupsTableFilterComposer
    extends Composer<_$AlambicDatabase, $CardGroupsTable> {
  $$CardGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AskedSides, AskedSides, String>
  get askedSides => $composableBuilder(
    column: $table.askedSides,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<AfterLastStep, AfterLastStep, String>
  get afterLastStep => $composableBuilder(
    column: $table.afterLastStep,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<RemanenceInterval, RemanenceInterval, String>
  get remanenceInterval => $composableBuilder(
    column: $table.remanenceInterval,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get typedAnswer => $composableBuilder(
    column: $table.typedAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get backHidden => $composableBuilder(
    column: $table.backHidden,
    builder: (column) => ColumnFilters(column),
  );

  $$ReviewSchedulesTableFilterComposer get reviewScheduleId {
    final $$ReviewSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewScheduleId,
      referencedTable: $db.reviewSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.reviewSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> distillationsRefs(
    Expression<bool> Function($$DistillationsTableFilterComposer f) f,
  ) {
    final $$DistillationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.distillations,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DistillationsTableFilterComposer(
            $db: $db,
            $table: $db.distillations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> flashcardsRefs(
    Expression<bool> Function($$FlashcardsTableFilterComposer f) f,
  ) {
    final $$FlashcardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableFilterComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardGroupsTableOrderingComposer
    extends Composer<_$AlambicDatabase, $CardGroupsTable> {
  $$CardGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get askedSides => $composableBuilder(
    column: $table.askedSides,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterLastStep => $composableBuilder(
    column: $table.afterLastStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remanenceInterval => $composableBuilder(
    column: $table.remanenceInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get typedAnswer => $composableBuilder(
    column: $table.typedAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get backHidden => $composableBuilder(
    column: $table.backHidden,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReviewSchedulesTableOrderingComposer get reviewScheduleId {
    final $$ReviewSchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewScheduleId,
      referencedTable: $db.reviewSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewSchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.reviewSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardGroupsTableAnnotationComposer
    extends Composer<_$AlambicDatabase, $CardGroupsTable> {
  $$CardGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AskedSides, String> get askedSides =>
      $composableBuilder(
        column: $table.askedSides,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<AfterLastStep, String> get afterLastStep =>
      $composableBuilder(
        column: $table.afterLastStep,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<RemanenceInterval, String>
  get remanenceInterval => $composableBuilder(
    column: $table.remanenceInterval,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get typedAnswer => $composableBuilder(
    column: $table.typedAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get backHidden => $composableBuilder(
    column: $table.backHidden,
    builder: (column) => column,
  );

  $$ReviewSchedulesTableAnnotationComposer get reviewScheduleId {
    final $$ReviewSchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reviewScheduleId,
      referencedTable: $db.reviewSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewSchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> distillationsRefs<T extends Object>(
    Expression<T> Function($$DistillationsTableAnnotationComposer a) f,
  ) {
    final $$DistillationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.distillations,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DistillationsTableAnnotationComposer(
            $db: $db,
            $table: $db.distillations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> flashcardsRefs<T extends Object>(
    Expression<T> Function($$FlashcardsTableAnnotationComposer a) f,
  ) {
    final $$FlashcardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableAnnotationComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardGroupsTableTableManager
    extends
        RootTableManager<
          _$AlambicDatabase,
          $CardGroupsTable,
          CardGroup,
          $$CardGroupsTableFilterComposer,
          $$CardGroupsTableOrderingComposer,
          $$CardGroupsTableAnnotationComposer,
          $$CardGroupsTableCreateCompanionBuilder,
          $$CardGroupsTableUpdateCompanionBuilder,
          (CardGroup, $$CardGroupsTableReferences),
          CardGroup,
          PrefetchHooks Function({
            bool reviewScheduleId,
            bool distillationsRefs,
            bool flashcardsRefs,
          })
        > {
  $$CardGroupsTableTableManager(_$AlambicDatabase db, $CardGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> reviewScheduleId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<AskedSides> askedSides = const Value.absent(),
                Value<AfterLastStep> afterLastStep = const Value.absent(),
                Value<RemanenceInterval> remanenceInterval =
                    const Value.absent(),
                Value<bool> typedAnswer = const Value.absent(),
                Value<bool> backHidden = const Value.absent(),
              }) => CardGroupsCompanion(
                id: id,
                name: name,
                reviewScheduleId: reviewScheduleId,
                createdAt: createdAt,
                askedSides: askedSides,
                afterLastStep: afterLastStep,
                remanenceInterval: remanenceInterval,
                typedAnswer: typedAnswer,
                backHidden: backHidden,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int reviewScheduleId,
                required DateTime createdAt,
                Value<AskedSides> askedSides = const Value.absent(),
                Value<AfterLastStep> afterLastStep = const Value.absent(),
                Value<RemanenceInterval> remanenceInterval =
                    const Value.absent(),
                Value<bool> typedAnswer = const Value.absent(),
                Value<bool> backHidden = const Value.absent(),
              }) => CardGroupsCompanion.insert(
                id: id,
                name: name,
                reviewScheduleId: reviewScheduleId,
                createdAt: createdAt,
                askedSides: askedSides,
                afterLastStep: afterLastStep,
                remanenceInterval: remanenceInterval,
                typedAnswer: typedAnswer,
                backHidden: backHidden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardGroupsTable, CardGroup>(table),
                  $$CardGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                reviewScheduleId = false,
                distillationsRefs = false,
                flashcardsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (distillationsRefs) db.distillations,
                    if (flashcardsRefs) db.flashcards,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (reviewScheduleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.reviewScheduleId,
                            referencedTable: $$CardGroupsTableReferences
                                ._reviewScheduleIdTable(db),
                            referencedColumn: $$CardGroupsTableReferences
                                ._reviewScheduleIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (distillationsRefs)
                        await $_getPrefetchedDataByColumns<
                          CardGroup,
                          $CardGroupsTable,
                          Distillation,
                          $DistillationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CardGroupsTableReferences
                              ._distillationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).distillationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (flashcardsRefs)
                        await $_getPrefetchedDataByColumns<
                          CardGroup,
                          $CardGroupsTable,
                          Flashcard,
                          $FlashcardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CardGroupsTableReferences
                              ._flashcardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).flashcardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CardGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlambicDatabase,
      $CardGroupsTable,
      CardGroup,
      $$CardGroupsTableFilterComposer,
      $$CardGroupsTableOrderingComposer,
      $$CardGroupsTableAnnotationComposer,
      $$CardGroupsTableCreateCompanionBuilder,
      $$CardGroupsTableUpdateCompanionBuilder,
      (CardGroup, $$CardGroupsTableReferences),
      CardGroup,
      PrefetchHooks Function({
        bool reviewScheduleId,
        bool distillationsRefs,
        bool flashcardsRefs,
      })
    >;
typedef $$DistillationsTableCreateCompanionBuilder =
    DistillationsCompanion Function({
      Value<int> groupId,
      required int cardsPerBatch,
      required bool prioritizeReviews,
      Value<DateTime?> pausedAt,
      required DateTime startedAt,
      Value<DateTime?> lastBatchDay,
      Value<DateTime?> lastAdvancedDay,
    });
typedef $$DistillationsTableUpdateCompanionBuilder =
    DistillationsCompanion Function({
      Value<int> groupId,
      Value<int> cardsPerBatch,
      Value<bool> prioritizeReviews,
      Value<DateTime?> pausedAt,
      Value<DateTime> startedAt,
      Value<DateTime?> lastBatchDay,
      Value<DateTime?> lastAdvancedDay,
    });

final class $$DistillationsTableReferences
    extends
        BaseReferences<_$AlambicDatabase, $DistillationsTable, Distillation> {
  $$DistillationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CardGroupsTable _groupIdTable(_$AlambicDatabase db) =>
      db.cardGroups.createAlias('distillations__group_id__card_groups__id');

  $$CardGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$CardGroupsTableTableManager(
      $_db,
      $_db.cardGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DistillationsTableFilterComposer
    extends Composer<_$AlambicDatabase, $DistillationsTable> {
  $$DistillationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get cardsPerBatch => $composableBuilder(
    column: $table.cardsPerBatch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get prioritizeReviews => $composableBuilder(
    column: $table.prioritizeReviews,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBatchDay => $composableBuilder(
    column: $table.lastBatchDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAdvancedDay => $composableBuilder(
    column: $table.lastAdvancedDay,
    builder: (column) => ColumnFilters(column),
  );

  $$CardGroupsTableFilterComposer get groupId {
    final $$CardGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableFilterComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DistillationsTableOrderingComposer
    extends Composer<_$AlambicDatabase, $DistillationsTable> {
  $$DistillationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get cardsPerBatch => $composableBuilder(
    column: $table.cardsPerBatch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get prioritizeReviews => $composableBuilder(
    column: $table.prioritizeReviews,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBatchDay => $composableBuilder(
    column: $table.lastBatchDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAdvancedDay => $composableBuilder(
    column: $table.lastAdvancedDay,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardGroupsTableOrderingComposer get groupId {
    final $$CardGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DistillationsTableAnnotationComposer
    extends Composer<_$AlambicDatabase, $DistillationsTable> {
  $$DistillationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get cardsPerBatch => $composableBuilder(
    column: $table.cardsPerBatch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get prioritizeReviews => $composableBuilder(
    column: $table.prioritizeReviews,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBatchDay => $composableBuilder(
    column: $table.lastBatchDay,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAdvancedDay => $composableBuilder(
    column: $table.lastAdvancedDay,
    builder: (column) => column,
  );

  $$CardGroupsTableAnnotationComposer get groupId {
    final $$CardGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DistillationsTableTableManager
    extends
        RootTableManager<
          _$AlambicDatabase,
          $DistillationsTable,
          Distillation,
          $$DistillationsTableFilterComposer,
          $$DistillationsTableOrderingComposer,
          $$DistillationsTableAnnotationComposer,
          $$DistillationsTableCreateCompanionBuilder,
          $$DistillationsTableUpdateCompanionBuilder,
          (Distillation, $$DistillationsTableReferences),
          Distillation,
          PrefetchHooks Function({bool groupId})
        > {
  $$DistillationsTableTableManager(
    _$AlambicDatabase db,
    $DistillationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DistillationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DistillationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DistillationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> groupId = const Value.absent(),
                Value<int> cardsPerBatch = const Value.absent(),
                Value<bool> prioritizeReviews = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> lastBatchDay = const Value.absent(),
                Value<DateTime?> lastAdvancedDay = const Value.absent(),
              }) => DistillationsCompanion(
                groupId: groupId,
                cardsPerBatch: cardsPerBatch,
                prioritizeReviews: prioritizeReviews,
                pausedAt: pausedAt,
                startedAt: startedAt,
                lastBatchDay: lastBatchDay,
                lastAdvancedDay: lastAdvancedDay,
              ),
          createCompanionCallback:
              ({
                Value<int> groupId = const Value.absent(),
                required int cardsPerBatch,
                required bool prioritizeReviews,
                Value<DateTime?> pausedAt = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> lastBatchDay = const Value.absent(),
                Value<DateTime?> lastAdvancedDay = const Value.absent(),
              }) => DistillationsCompanion.insert(
                groupId: groupId,
                cardsPerBatch: cardsPerBatch,
                prioritizeReviews: prioritizeReviews,
                pausedAt: pausedAt,
                startedAt: startedAt,
                lastBatchDay: lastBatchDay,
                lastAdvancedDay: lastAdvancedDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DistillationsTable, Distillation>(table),
                  $$DistillationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$DistillationsTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$DistillationsTableReferences
                            ._groupIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DistillationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlambicDatabase,
      $DistillationsTable,
      Distillation,
      $$DistillationsTableFilterComposer,
      $$DistillationsTableOrderingComposer,
      $$DistillationsTableAnnotationComposer,
      $$DistillationsTableCreateCompanionBuilder,
      $$DistillationsTableUpdateCompanionBuilder,
      (Distillation, $$DistillationsTableReferences),
      Distillation,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$FlashcardsTableCreateCompanionBuilder = FlashcardsCompanion Function({
  Value<int> id,
  required int groupId,
  Value<String?> frontText,
  Value<String?> frontImagePath,
  Value<String?> backText,
  Value<String?> backImagePath,
  required DateTime createdAt,
  required CardState state,
  Value<int?> step,
  Value<DateTime?> dueAt,
  Value<DateTime?> lastReviewedAt,
  Value<DateTime?> notifiedAt,
  Value<DateTime?> remindAt,
  Value<int?> queuePosition,
});
typedef $$FlashcardsTableUpdateCompanionBuilder = FlashcardsCompanion Function({
  Value<int> id,
  Value<int> groupId,
  Value<String?> frontText,
  Value<String?> frontImagePath,
  Value<String?> backText,
  Value<String?> backImagePath,
  Value<DateTime> createdAt,
  Value<CardState> state,
  Value<int?> step,
  Value<DateTime?> dueAt,
  Value<DateTime?> lastReviewedAt,
  Value<DateTime?> notifiedAt,
  Value<DateTime?> remindAt,
  Value<int?> queuePosition,
});

final class $$FlashcardsTableReferences
    extends BaseReferences<_$AlambicDatabase, $FlashcardsTable, Flashcard> {
  $$FlashcardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardGroupsTable _groupIdTable(_$AlambicDatabase db) =>
      db.cardGroups.createAlias('flashcards__group_id__card_groups__id');

  $$CardGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$CardGroupsTableTableManager(
      $_db,
      $_db.cardGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewRecordsTable, List<ReviewRecord>>
  _reviewRecordsRefsTable(_$AlambicDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reviewRecords,
        aliasName: 'flashcards__id__review_records__card_id',
      );

  $$ReviewRecordsTableProcessedTableManager get reviewRecordsRefs {
    final manager = $$ReviewRecordsTableTableManager(
      $_db,
      $_db.reviewRecords,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FlashcardsTableFilterComposer
    extends Composer<_$AlambicDatabase, $FlashcardsTable> {
  $$FlashcardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontText => $composableBuilder(
    column: $table.frontText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontImagePath => $composableBuilder(
    column: $table.frontImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backText => $composableBuilder(
    column: $table.backText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backImagePath => $composableBuilder(
    column: $table.backImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardState, CardState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remindAt => $composableBuilder(
    column: $table.remindAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => ColumnFilters(column),
  );

  $$CardGroupsTableFilterComposer get groupId {
    final $$CardGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableFilterComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewRecordsRefs(
    Expression<bool> Function($$ReviewRecordsTableFilterComposer f) f,
  ) {
    final $$ReviewRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewRecords,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewRecordsTableFilterComposer(
            $db: $db,
            $table: $db.reviewRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FlashcardsTableOrderingComposer
    extends Composer<_$AlambicDatabase, $FlashcardsTable> {
  $$FlashcardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontText => $composableBuilder(
    column: $table.frontText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontImagePath => $composableBuilder(
    column: $table.frontImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backText => $composableBuilder(
    column: $table.backText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backImagePath => $composableBuilder(
    column: $table.backImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remindAt => $composableBuilder(
    column: $table.remindAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardGroupsTableOrderingComposer get groupId {
    final $$CardGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FlashcardsTableAnnotationComposer
    extends Composer<_$AlambicDatabase, $FlashcardsTable> {
  $$FlashcardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get frontText =>
      $composableBuilder(column: $table.frontText, builder: (column) => column);

  GeneratedColumn<String> get frontImagePath => $composableBuilder(
    column: $table.frontImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backText =>
      $composableBuilder(column: $table.backText, builder: (column) => column);

  GeneratedColumn<String> get backImagePath => $composableBuilder(
    column: $table.backImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get remindAt =>
      $composableBuilder(column: $table.remindAt, builder: (column) => column);

  GeneratedColumn<int> get queuePosition => $composableBuilder(
    column: $table.queuePosition,
    builder: (column) => column,
  );

  $$CardGroupsTableAnnotationComposer get groupId {
    final $$CardGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.cardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewRecordsRefs<T extends Object>(
    Expression<T> Function($$ReviewRecordsTableAnnotationComposer a) f,
  ) {
    final $$ReviewRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewRecords,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FlashcardsTableTableManager
    extends
        RootTableManager<
          _$AlambicDatabase,
          $FlashcardsTable,
          Flashcard,
          $$FlashcardsTableFilterComposer,
          $$FlashcardsTableOrderingComposer,
          $$FlashcardsTableAnnotationComposer,
          $$FlashcardsTableCreateCompanionBuilder,
          $$FlashcardsTableUpdateCompanionBuilder,
          (Flashcard, $$FlashcardsTableReferences),
          Flashcard,
          PrefetchHooks Function({bool groupId, bool reviewRecordsRefs})
        > {
  $$FlashcardsTableTableManager(_$AlambicDatabase db, $FlashcardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlashcardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlashcardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlashcardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String?> frontText = const Value.absent(),
                Value<String?> frontImagePath = const Value.absent(),
                Value<String?> backText = const Value.absent(),
                Value<String?> backImagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<CardState> state = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime?> notifiedAt = const Value.absent(),
                Value<DateTime?> remindAt = const Value.absent(),
                Value<int?> queuePosition = const Value.absent(),
              }) => FlashcardsCompanion(
                id: id,
                groupId: groupId,
                frontText: frontText,
                frontImagePath: frontImagePath,
                backText: backText,
                backImagePath: backImagePath,
                createdAt: createdAt,
                state: state,
                step: step,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                notifiedAt: notifiedAt,
                remindAt: remindAt,
                queuePosition: queuePosition,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                Value<String?> frontText = const Value.absent(),
                Value<String?> frontImagePath = const Value.absent(),
                Value<String?> backText = const Value.absent(),
                Value<String?> backImagePath = const Value.absent(),
                required DateTime createdAt,
                required CardState state,
                Value<int?> step = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime?> notifiedAt = const Value.absent(),
                Value<DateTime?> remindAt = const Value.absent(),
                Value<int?> queuePosition = const Value.absent(),
              }) => FlashcardsCompanion.insert(
                id: id,
                groupId: groupId,
                frontText: frontText,
                frontImagePath: frontImagePath,
                backText: backText,
                backImagePath: backImagePath,
                createdAt: createdAt,
                state: state,
                step: step,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                notifiedAt: notifiedAt,
                remindAt: remindAt,
                queuePosition: queuePosition,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FlashcardsTable, Flashcard>(table),
                  $$FlashcardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({groupId = false, reviewRecordsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reviewRecordsRefs) db.reviewRecords,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $$FlashcardsTableReferences
                                ._groupIdTable(db),
                            referencedColumn: $$FlashcardsTableReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reviewRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Flashcard,
                          $FlashcardsTable,
                          ReviewRecord,
                          $ReviewRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FlashcardsTableReferences
                              ._reviewRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FlashcardsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FlashcardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlambicDatabase,
      $FlashcardsTable,
      Flashcard,
      $$FlashcardsTableFilterComposer,
      $$FlashcardsTableOrderingComposer,
      $$FlashcardsTableAnnotationComposer,
      $$FlashcardsTableCreateCompanionBuilder,
      $$FlashcardsTableUpdateCompanionBuilder,
      (Flashcard, $$FlashcardsTableReferences),
      Flashcard,
      PrefetchHooks Function({bool groupId, bool reviewRecordsRefs})
    >;
typedef $$ReviewRecordsTableCreateCompanionBuilder =
    ReviewRecordsCompanion Function({
      Value<int> id,
      required int cardId,
      required DateTime reviewedAt,
      required ReviewOutcome outcome,
      required bool isBonus,
      Value<int?> stepBefore,
      Value<int?> stepAfter,
      Value<CardState?> stateAfter,
      Value<DateTime?> dueAtAfter,
      required ReviewSource source,
    });
typedef $$ReviewRecordsTableUpdateCompanionBuilder =
    ReviewRecordsCompanion Function({
      Value<int> id,
      Value<int> cardId,
      Value<DateTime> reviewedAt,
      Value<ReviewOutcome> outcome,
      Value<bool> isBonus,
      Value<int?> stepBefore,
      Value<int?> stepAfter,
      Value<CardState?> stateAfter,
      Value<DateTime?> dueAtAfter,
      Value<ReviewSource> source,
    });

final class $$ReviewRecordsTableReferences
    extends
        BaseReferences<_$AlambicDatabase, $ReviewRecordsTable, ReviewRecord> {
  $$ReviewRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FlashcardsTable _cardIdTable(_$AlambicDatabase db) =>
      db.flashcards.createAlias('review_records__card_id__flashcards__id');

  $$FlashcardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$FlashcardsTableTableManager(
      $_db,
      $_db.flashcards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewRecordsTableFilterComposer
    extends Composer<_$AlambicDatabase, $ReviewRecordsTable> {
  $$ReviewRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReviewOutcome, ReviewOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isBonus => $composableBuilder(
    column: $table.isBonus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepBefore => $composableBuilder(
    column: $table.stepBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepAfter => $composableBuilder(
    column: $table.stepAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardState?, CardState, String>
  get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get dueAtAfter => $composableBuilder(
    column: $table.dueAtAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReviewSource, ReviewSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$FlashcardsTableFilterComposer get cardId {
    final $$FlashcardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableFilterComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewRecordsTableOrderingComposer
    extends Composer<_$AlambicDatabase, $ReviewRecordsTable> {
  $$ReviewRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBonus => $composableBuilder(
    column: $table.isBonus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepBefore => $composableBuilder(
    column: $table.stepBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepAfter => $composableBuilder(
    column: $table.stepAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAtAfter => $composableBuilder(
    column: $table.dueAtAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$FlashcardsTableOrderingComposer get cardId {
    final $$FlashcardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableOrderingComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewRecordsTableAnnotationComposer
    extends Composer<_$AlambicDatabase, $ReviewRecordsTable> {
  $$ReviewRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ReviewOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<bool> get isBonus =>
      $composableBuilder(column: $table.isBonus, builder: (column) => column);

  GeneratedColumn<int> get stepBefore => $composableBuilder(
    column: $table.stepBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepAfter =>
      $composableBuilder(column: $table.stepAfter, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardState?, String> get stateAfter =>
      $composableBuilder(
        column: $table.stateAfter,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get dueAtAfter => $composableBuilder(
    column: $table.dueAtAfter,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ReviewSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$FlashcardsTableAnnotationComposer get cardId {
    final $$FlashcardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableAnnotationComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewRecordsTableTableManager
    extends
        RootTableManager<
          _$AlambicDatabase,
          $ReviewRecordsTable,
          ReviewRecord,
          $$ReviewRecordsTableFilterComposer,
          $$ReviewRecordsTableOrderingComposer,
          $$ReviewRecordsTableAnnotationComposer,
          $$ReviewRecordsTableCreateCompanionBuilder,
          $$ReviewRecordsTableUpdateCompanionBuilder,
          (ReviewRecord, $$ReviewRecordsTableReferences),
          ReviewRecord,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewRecordsTableTableManager(
    _$AlambicDatabase db,
    $ReviewRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<ReviewOutcome> outcome = const Value.absent(),
                Value<bool> isBonus = const Value.absent(),
                Value<int?> stepBefore = const Value.absent(),
                Value<int?> stepAfter = const Value.absent(),
                Value<CardState?> stateAfter = const Value.absent(),
                Value<DateTime?> dueAtAfter = const Value.absent(),
                Value<ReviewSource> source = const Value.absent(),
              }) => ReviewRecordsCompanion(
                id: id,
                cardId: cardId,
                reviewedAt: reviewedAt,
                outcome: outcome,
                isBonus: isBonus,
                stepBefore: stepBefore,
                stepAfter: stepAfter,
                stateAfter: stateAfter,
                dueAtAfter: dueAtAfter,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                required DateTime reviewedAt,
                required ReviewOutcome outcome,
                required bool isBonus,
                Value<int?> stepBefore = const Value.absent(),
                Value<int?> stepAfter = const Value.absent(),
                Value<CardState?> stateAfter = const Value.absent(),
                Value<DateTime?> dueAtAfter = const Value.absent(),
                required ReviewSource source,
              }) => ReviewRecordsCompanion.insert(
                id: id,
                cardId: cardId,
                reviewedAt: reviewedAt,
                outcome: outcome,
                isBonus: isBonus,
                stepBefore: stepBefore,
                stepAfter: stepAfter,
                stateAfter: stateAfter,
                dueAtAfter: dueAtAfter,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewRecordsTable, ReviewRecord>(table),
                  $$ReviewRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ReviewRecordsTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$ReviewRecordsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlambicDatabase,
      $ReviewRecordsTable,
      ReviewRecord,
      $$ReviewRecordsTableFilterComposer,
      $$ReviewRecordsTableOrderingComposer,
      $$ReviewRecordsTableAnnotationComposer,
      $$ReviewRecordsTableCreateCompanionBuilder,
      $$ReviewRecordsTableUpdateCompanionBuilder,
      (ReviewRecord, $$ReviewRecordsTableReferences),
      ReviewRecord,
      PrefetchHooks Function({bool cardId})
    >;

class $AlambicDatabaseManager {
  final _$AlambicDatabase _db;
  $AlambicDatabaseManager(this._db);
  $$ReviewSchedulesTableTableManager get reviewSchedules =>
      $$ReviewSchedulesTableTableManager(_db, _db.reviewSchedules);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$CardGroupsTableTableManager get cardGroups =>
      $$CardGroupsTableTableManager(_db, _db.cardGroups);
  $$DistillationsTableTableManager get distillations =>
      $$DistillationsTableTableManager(_db, _db.distillations);
  $$FlashcardsTableTableManager get flashcards =>
      $$FlashcardsTableTableManager(_db, _db.flashcards);
  $$ReviewRecordsTableTableManager get reviewRecords =>
      $$ReviewRecordsTableTableManager(_db, _db.reviewRecords);
}
