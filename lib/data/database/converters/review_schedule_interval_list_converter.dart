import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/review_schedules/review_schedule_interval.dart';

/// Stores a review schedule sequence as a JSON array of `{amount, unit}` objects.
class ReviewScheduleIntervalListConverter
    extends TypeConverter<List<ReviewScheduleInterval>, String> {
  const ReviewScheduleIntervalListConverter();

  @override
  List<ReviewScheduleInterval> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List)
          .cast<Map<String, Object?>>()
          .map(ReviewScheduleInterval.fromJson)
          .toList(growable: false);

  @override
  String toSql(List<ReviewScheduleInterval> value) =>
      jsonEncode(value.map((interval) => interval.toJson()).toList());
}
