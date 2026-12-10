import 'package:material_ui/material_ui.dart';

import '../../data/samples/sample_edition.dart';
import '../../data/samples/sample_theme.dart';
import '../../data/samples/sample_variant.dart';
import '../../l10n/generated/app_localizations.dart';

/// Names of the sample themes and of their variants.
extension SampleGroupLabels on AppLocalizations {
  String sampleThemeName(SampleTheme theme) => switch (theme) {
    SampleTheme.capitals => sampleThemeCapitals,
  };

  String sampleVariantName(SampleVariant variant) => switch (variant) {
    SampleVariant.world => sampleVariantWorld,
    SampleVariant.africa => sampleVariantAfrica,
    SampleVariant.americas => sampleVariantAmericas,
    SampleVariant.asia => sampleVariantAsia,
    SampleVariant.europe => sampleVariantEurope,
    SampleVariant.oceania => sampleVariantOceania,
  };
}

/// The texts of [languageCode], whatever the language of the app: a sample
/// group is named in the language of its cards.
AppLocalizations languageStrings(String languageCode) =>
    lookupAppLocalizations(Locale(languageCode));

/// The name of the group of [edition], in its own language: "Capitales ·
/// Europe" for the French capitals of Europe.
String editionGroupName(SampleEdition edition) {
  final strings = languageStrings(edition.languageCode);
  return strings.sampleGroupName(
    strings.sampleThemeName(edition.theme),
    strings.sampleVariantName(edition.variant),
  );
}
