import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/preferences/interface_settings.dart';
import '../../data/preferences/language_choice.dart';
import '../../data/preferences/theme_choice.dart';
import 'interface_settings_providers.dart';

/// The interface preferences in force, saved as soon as they change. They
/// start from the values loaded before the app is shown, so that the first
/// frame already has the right screen, language and theme.
class InterfaceSettingsController extends Notifier<InterfaceSettings> {
  @override
  InterfaceSettings build() => ref.read(initialInterfaceSettingsProvider);

  Future<void> completeOnboarding() =>
      _update(state.copyWith(onboardingDone: true));

  /// Shows the welcome screens again, in place of the tabs.
  Future<void> replayOnboarding() =>
      _update(state.copyWith(onboardingDone: false));

  Future<void> setLanguage(LanguageChoice language) =>
      _update(state.copyWith(language: language));

  Future<void> setTheme(ThemeChoice theme) =>
      _update(state.copyWith(theme: theme));

  Future<void> setAmoledBlack(bool amoledBlack) =>
      _update(state.copyWith(amoledBlack: amoledBlack));

  /// Records that the notes of [version] were shown, so that they come up
  /// only once.
  Future<void> markWhatsNewSeen(String version) =>
      _update(state.copyWith(lastSeenVersion: version));

  /// Makes the app forget that the notes were shown, as after an update: the
  /// notes of the installed version come up at the next launch. For debug
  /// builds, which cannot be updated from an older version at will.
  Future<void> replayWhatsNew() =>
      _update(state.copyWith(lastSeenVersion: _versionBeforeAllReleases));

  /// Differs from every installed version, so that the notes count as unseen.
  static const _versionBeforeAllReleases = '0.0.0';

  Future<void> _update(InterfaceSettings settings) async {
    state = settings;
    await ref.read(interfaceSettingsStoreProvider).save(settings);
  }
}
