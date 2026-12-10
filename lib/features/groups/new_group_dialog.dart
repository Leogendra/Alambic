import 'package:material_ui/material_ui.dart';

import '../../app/formatting/sample_group_labels.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/section_label.dart';
import '../../data/samples/sample_theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// What "New" creates: an empty group, named afterwards, or a sample group of
/// a theme, picked afterwards.
sealed class NewGroupChoice {
  const NewGroupChoice();
}

final class EmptyGroupChoice extends NewGroupChoice {
  const EmptyGroupChoice();
}

final class SampleThemeChoice extends NewGroupChoice {
  const SampleThemeChoice(this.theme);

  final SampleTheme theme;
}

/// Asks what "New" creates: an empty group, or a sample group of one of the
/// themes. Returns `null` when the dialog is dismissed.
Future<NewGroupChoice?> showNewGroupDialog(BuildContext context) =>
    showDialog<NewGroupChoice>(
      context: context,
      builder: (context) => const _NewGroupDialog(),
    );

class _NewGroupDialog extends StatelessWidget {
  const _NewGroupDialog();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(strings.newGroupTitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        ChoiceTile(
          label: strings.newGroupEmpty,
          detail: strings.newGroupEmptyHint,
          isSelected: false,
          onTap: () => Navigator.of(context).pop(const EmptyGroupChoice()),
        ),
        const SizedBox(height: 20),
        SectionLabel(strings.newGroupFromExample),
        for (final theme in SampleTheme.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChoiceTile(
              label: strings.sampleThemeName(theme),
              detail: strings.newGroupSampleDetail,
              isSelected: false,
              onTap: () => Navigator.of(context).pop(SampleThemeChoice(theme)),
            ),
          ),
      ],
    );
  }
}
