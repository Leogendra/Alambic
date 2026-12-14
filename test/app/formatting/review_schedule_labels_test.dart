import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/app/formatting/review_schedule_labels.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedules.dart';
import 'package:alambic/l10n/generated/app_localizations.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final french = lookupAppLocalizations(const Locale('fr'));

  test('a shipped review schedule reads in the language of the interface', () {
    expect(
      english.reviewScheduleName(BuiltInReviewSchedules.intensive),
      'Intensive',
    );
    expect(
      french.reviewScheduleName(BuiltInReviewSchedules.intensive),
      'Intensif',
    );
  });

  test('a renamed shipped review schedule keeps the name it was given', () {
    final renamed = BuiltInReviewSchedules.intensive.copyWith(name: 'Exam');
    expect(english.reviewScheduleName(renamed), 'Exam');
  });

  test('a review schedule made by the user keeps its name', () {
    final own = BuiltInReviewSchedules.standard.copyWith(
      name: 'Evening review',
      builtInKey: () => null,
    );
    expect(english.reviewScheduleName(own), 'Evening review');
  });
}
