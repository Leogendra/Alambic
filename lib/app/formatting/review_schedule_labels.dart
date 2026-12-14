import '../../domain/review_schedules/built_in_review_schedule_key.dart';
import '../../domain/review_schedules/built_in_review_schedules.dart';
import '../../domain/review_schedules/failure_behavior.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../l10n/generated/app_localizations.dart';
import 'interval_labels.dart';

/// Names and one-line descriptions of a review schedule.
extension ReviewScheduleLabels on AppLocalizations {
  /// The name shown for [reviewSchedule]. A shipped review schedule never renamed reads in the
  /// language of the interface; any other review schedule keeps the name it was given.
  String reviewScheduleName(ReviewSchedule reviewSchedule) {
    final key = reviewSchedule.builtInKey;
    if (key != null &&
        reviewSchedule.name == BuiltInReviewSchedules.of(key).name) {
      return builtInReviewScheduleName(key);
    } else {
      return reviewSchedule.name;
    }
  }

  String builtInReviewScheduleName(BuiltInReviewScheduleKey key) =>
      switch (key) {
        BuiltInReviewScheduleKey.standard => reviewScheduleNameStandard,
        BuiltInReviewScheduleKey.intensive => reviewScheduleNameIntensive,
      };

  /// The steps of the sequence: "1 d · 2 d · 1 wk".
  String reviewScheduleStepsSummary(ReviewSchedule reviewSchedule) =>
      reviewSchedule.intervals.map(intervalLabel).join(' · ');

  /// The failure behaviour in a few words, for a review schedule tile: "one step
  /// back".
  String failureSummary(FailureBehavior behavior) => switch (behavior) {
    FailureBehavior.stepBack => reviewScheduleFailureStepBackShort,
    FailureBehavior.restart => reviewScheduleFailureRestartShort,
    FailureBehavior.stay => reviewScheduleFailureStayShort,
  };

  /// The name of a failure behaviour: "One step back".
  String failureLabel(FailureBehavior behavior) => switch (behavior) {
    FailureBehavior.stepBack => reviewScheduleFailureStepBack,
    FailureBehavior.restart => reviewScheduleFailureRestart,
    FailureBehavior.stay => reviewScheduleFailureStay,
  };

  /// What a missed card does: "A missed card goes back to the previous step."
  String failureEffect(FailureBehavior behavior) => switch (behavior) {
    FailureBehavior.stepBack => reviewScheduleFailureStepBackEffect,
    FailureBehavior.restart => reviewScheduleFailureRestartEffect,
    FailureBehavior.stay => reviewScheduleFailureStayEffect,
  };
}
