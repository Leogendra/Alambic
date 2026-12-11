import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/sample_group_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/surface_panel.dart';
import '../../application/groups/sample_group_providers.dart';
import '../../data/samples/sample_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'group_detail_screen.dart';
import 'sample_group_sheet.dart';

/// "Templates", pushed by "New": the sample themes written in the language
/// of the cards, one row each, with that language in the title bar.
/// Touching a theme opens its sheet; the group it creates, or the one
/// already named so, replaces this page.
class SampleGroupsScreen extends ConsumerStatefulWidget {
  const SampleGroupsScreen({super.key});

  @override
  ConsumerState<SampleGroupsScreen> createState() => _SampleGroupsScreenState();
}

class _SampleGroupsScreenState extends ConsumerState<SampleGroupsScreen> {
  /// `null` until the user picks one.
  String? _languageCode;

  /// Every language of the catalog, the app's first, then the others by
  /// their name.
  List<String> get _languageCodes {
    final appLanguageCode = Localizations.localeOf(context).languageCode;
    int rank(String code) => code == appLanguageCode ? 0 : 1;
    String name(String code) => languageStrings(code).languageName;
    return {for (final theme in SampleTheme.values) ...theme.languageCodes}
        .toList()
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : name(a).compareTo(name(b));
      });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final languageCodes = _languageCodes;
    final languageCode = _languageCode ?? languageCodes.first;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.sampleGroupsTitle),
        actions: [
          if (languageCodes.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: _LanguagePill(
                  languageCode: languageCode,
                  onTap: () => _pickLanguage(languageCodes, languageCode),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            SurfacePanel(
              children: [
                for (final theme in _themesIn(languageCode))
                  PanelRow(
                    title: strings.sampleThemeName(theme),
                    subtitle: strings.newGroupSampleDetail,
                    onTap: () => _createSampleGroup(theme, languageCode),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static List<SampleTheme> _themesIn(String languageCode) => [
    for (final theme in SampleTheme.values)
      if (theme.languageCodes.contains(languageCode)) theme,
  ];

  Future<void> _pickLanguage(
    List<String> languageCodes,
    String selected,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _LanguageSheet(
        languageCodes: languageCodes,
        selected: selected,
        themeCount: (languageCode) => _themesIn(languageCode).length,
      ),
    );
    if (picked != null) {
      setState(() => _languageCode = picked);
    }
  }

  /// Lets the user pick a sample group of [theme], then creates it, named in
  /// its own language, or finds the one already named so, and opens it in
  /// place of this page.
  Future<void> _createSampleGroup(
    SampleTheme theme,
    String languageCode,
  ) async {
    final edition = await showSampleGroupSheet(
      context,
      theme,
      languageCode: languageCode,
    );
    if (edition == null || !mounted) {
      return;
    }
    final groupId = await ref
        .read(sampleGroupServiceProvider)
        .createOrFind(edition, name: editionGroupName(edition));
    if (mounted) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => GroupDetailScreen(groupId: groupId),
        ),
      );
    }
  }
}

/// The language of the cards in the title bar, named in itself, which opens
/// the choice of another.
class _LanguagePill extends StatelessWidget {
  const _LanguagePill({required this.languageCode, required this.onTap});

  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    final name = languageStrings(languageCode).languageName;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: colors.border),
    );
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).sampleGroupsLanguageOf(name),
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 6, 0),
            child: SizedBox(
              height: 36,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Icon(
                    Icons.expand_more,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet to pick the language of the cards: each language named in
/// itself, with its number of templates. Returns the code picked.
class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({
    required this.languageCodes,
    required this.selected,
    required this.themeCount,
  });

  final List<String> languageCodes;
  final String selected;
  final int Function(String languageCode) themeCount;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(
              strings.sampleGroupsLanguage,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final languageCode in languageCodes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: languageStrings(languageCode).languageName,
                detail: strings.sampleGroupsCount(themeCount(languageCode)),
                isSelected: languageCode == selected,
                onTap: () => Navigator.of(context).pop(languageCode),
              ),
            ),
        ],
      ),
    );
  }
}
