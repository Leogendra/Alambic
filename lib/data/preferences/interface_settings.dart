import 'language_choice.dart';
import 'theme_choice.dart';

/// Preferences of the interface on this phone. They are not part of the
/// review data: they stay out of the export.
class InterfaceSettings {
  const InterfaceSettings({
    this.onboardingDone = false,
    this.language = LanguageChoice.system,
    this.theme = ThemeChoice.system,
    this.amoledBlack = false,
  });

  /// Whether the welcome screens were gone through once.
  final bool onboardingDone;
  final LanguageChoice language;
  final ThemeChoice theme;

  /// Whether the dark theme, whenever it applies, draws on a pure black page.
  final bool amoledBlack;

  InterfaceSettings copyWith({
    bool? onboardingDone,
    LanguageChoice? language,
    ThemeChoice? theme,
    bool? amoledBlack,
  }) => InterfaceSettings(
    onboardingDone: onboardingDone ?? this.onboardingDone,
    language: language ?? this.language,
    theme: theme ?? this.theme,
    amoledBlack: amoledBlack ?? this.amoledBlack,
  );
}
