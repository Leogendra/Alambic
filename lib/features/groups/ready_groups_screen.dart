import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/ready_group_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/section_label.dart';
import '../../app/widgets/surface_panel.dart';
import '../../application/groups/ready_group_providers.dart';
import '../../data/ready_groups/ready_group_catalog.dart';
import '../../data/ready_groups/ready_group_category.dart';
import '../../data/ready_groups/ready_group_edition.dart';
import '../../data/ready_groups/ready_group_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'group_detail_screen.dart';
import 'ready_group_sheet.dart';

/// "Ready-to-use groups", pushed by "New": the ready-group themes written in
/// the language of the cards, one row each under their category, with that
/// language in the title bar.
/// Touching a theme opens its sheet; the group it creates, or the one
/// already named so, replaces this page.
class ReadyGroupsScreen extends ConsumerStatefulWidget {
  const ReadyGroupsScreen({super.key});

  @override
  ConsumerState<ReadyGroupsScreen> createState() => _ReadyGroupsScreenState();
}

class _ReadyGroupsScreenState extends ConsumerState<ReadyGroupsScreen> {
  /// `null` until the user picks one.
  String? _languageCode;

  /// Every language of the catalog, the app's first, then the others by
  /// their name.
  List<String> _languageCodes(ReadyGroupCatalog catalog) {
    final appLanguageCode = Localizations.localeOf(context).languageCode;
    int rank(String code) => code == appLanguageCode ? 0 : 1;
    return catalog.languageCodes.toList()..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0
          ? byRank
          : catalog.languageName(a).compareTo(catalog.languageName(b));
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final catalog = ref.watch(readyGroupCatalogProvider);
    final languageCodes = _languageCodes(catalog);
    final languageCode = _languageCode ?? languageCodes.first;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.readyGroupsTitle),
        actions: [
          if (languageCodes.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: _LanguagePill(
                  name: catalog.languageName(languageCode),
                  onTap: () =>
                      _pickLanguage(catalog, languageCodes, languageCode),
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
            for (final (index, section) in _sections(
              catalog,
              languageCode,
            ).indexed) ...[
              if (index > 0) const SizedBox(height: 24),
              SectionLabel(
                readyGroupLabel(context, section.category.names, languageCode),
              ),
              SurfacePanel(
                children: [
                  for (final theme in section.themes)
                    PanelRow(
                      title: readyGroupLabel(
                        context,
                        theme.names,
                        languageCode,
                      ),
                      subtitle: switch (theme.split) {
                        null => null,
                        final split => readyGroupLabel(
                          context,
                          split.summary,
                          languageCode,
                        ),
                      },
                      onTap: () => _createReadyGroup(theme, languageCode),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The categories that have themes written in [languageCode], each with
  /// those themes, in the order of the catalog.
  static List<({ReadyGroupCategory category, List<ReadyGroupTheme> themes})>
  _sections(ReadyGroupCatalog catalog, String languageCode) {
    final themes = catalog.themesIn(languageCode);
    return [
      for (final category in catalog.categories)
        (
          category: category,
          themes: [
            for (final theme in themes)
              if (theme.category == category) theme,
          ],
        ),
    ].where((section) => section.themes.isNotEmpty).toList();
  }

  Future<void> _pickLanguage(
    ReadyGroupCatalog catalog,
    List<String> languageCodes,
    String selected,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _LanguageSheet(
        catalog: catalog,
        languageCodes: languageCodes,
        selected: selected,
      ),
    );
    if (picked != null) {
      setState(() => _languageCode = picked);
    }
  }

  /// Lets the user pick a ready-to-use group of [theme], then creates it, named in
  /// its own language, or finds the one already named so, and opens it in
  /// place of this page.
  Future<void> _createReadyGroup(
    ReadyGroupTheme theme,
    String languageCode,
  ) async {
    final edition = await showReadyGroupSheet(
      context,
      theme,
      languageCode: languageCode,
    );
    if (edition == null || !mounted) {
      return;
    }
    final groupId = await ref
        .read(readyGroupServiceProvider)
        .createOrFind(edition, name: edition.groupName);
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
  const _LanguagePill({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: colors.border),
    );
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).readyGroupsLanguageOf(name),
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
/// itself, with its number of groups. Returns the code picked.
class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({
    required this.catalog,
    required this.languageCodes,
    required this.selected,
  });

  final ReadyGroupCatalog catalog;
  final List<String> languageCodes;
  final String selected;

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
              strings.readyGroupsLanguage,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final languageCode in languageCodes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: catalog.languageName(languageCode),
                detail: strings.readyGroupsCount(
                  catalog.themesIn(languageCode).length,
                ),
                isSelected: languageCode == selected,
                onTap: () => Navigator.of(context).pop(languageCode),
              ),
            ),
        ],
      ),
    );
  }
}
