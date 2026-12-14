import 'package:material_ui/material_ui.dart';

import '../../data/ready_groups/localized_text.dart';

/// [text] of the ready-group catalog in the language of the app, or else in
/// [languageCode], the language of the cards, which every text is written
/// in.
String readyGroupLabel(
  BuildContext context,
  LocalizedText text,
  String languageCode,
) =>
    text.of(Localizations.localeOf(context).languageCode, orElse: languageCode);
