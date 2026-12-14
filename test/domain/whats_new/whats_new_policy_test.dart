import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/whats_new/release_notes.dart';
import 'package:alambic/domain/whats_new/whats_new_policy.dart';

void main() {
  const notes = ReleaseNotes(
    version: '1.3.0',
    pointsByLanguage: {
      'en': ['One'],
      'fr': ['Un'],
    },
  );

  group('the notes to show', () {
    test('are those of the installed version after an update', () {
      expect(
        WhatsNewPolicy.notesToShow(
          installedVersion: '1.3.0',
          lastSeenVersion: '1.2.0',
          installedNotes: notes,
        ),
        notes,
      );
    });

    test('are shown to a user whose version was never recorded', () {
      expect(
        WhatsNewPolicy.notesToShow(
          installedVersion: '1.3.0',
          lastSeenVersion: null,
          installedNotes: notes,
        ),
        notes,
      );
    });

    test('are not shown twice', () {
      expect(
        WhatsNewPolicy.notesToShow(
          installedVersion: '1.3.0',
          lastSeenVersion: '1.3.0',
          installedNotes: notes,
        ),
        isNull,
      );
    });

    test('are nothing for a version without notes', () {
      expect(
        WhatsNewPolicy.notesToShow(
          installedVersion: '1.3.1',
          lastSeenVersion: '1.3.0',
          installedNotes: null,
        ),
        isNull,
      );
    });
  });

  group('a fresh install', () {
    test('has neither the onboarding done nor a version recorded', () {
      expect(
        WhatsNewPolicy.isFreshInstall(
          onboardingDone: false,
          lastSeenVersion: null,
        ),
        isTrue,
      );
    });

    test('is not a user who updates from a release that recorded nothing', () {
      expect(
        WhatsNewPolicy.isFreshInstall(
          onboardingDone: true,
          lastSeenVersion: null,
        ),
        isFalse,
      );
    });

    test('is not a replayed onboarding', () {
      expect(
        WhatsNewPolicy.isFreshInstall(
          onboardingDone: false,
          lastSeenVersion: '1.3.0',
        ),
        isFalse,
      );
    });
  });

  group('the points of a release', () {
    test('come in the language asked', () {
      expect(notes.pointsIn('fr'), ['Un']);
    });

    test('fall back to English for a language without points', () {
      expect(notes.pointsIn('de'), ['One']);
    });
  });
}
