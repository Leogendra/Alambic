import 'package:material_ui/material_ui.dart';

import '../../app/layout/bottom_action_area.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/section_label.dart';
import '../../app/widgets/surface_panel.dart';
import '../../app/widgets/text_input_dialog.dart';
import '../../data/group_file/group_file.dart';
import '../../data/group_import/csv/csv_layout.dart';
import '../../data/group_import/csv/csv_separator.dart';
import '../../data/group_import/csv/csv_source.dart';
import '../../data/group_import/csv/csv_table.dart';
import '../../data/group_import/imported_group.dart';
import '../../l10n/generated/app_localizations.dart';

/// "Import a CSV file": how the file is split and which columns make the
/// cards, guessed at first, with the first cards it gives. Pops with the group
/// to create, or with `null` when the user goes back.
class ImportCsvScreen extends StatefulWidget {
  const ImportCsvScreen({required this.source, super.key});

  final CsvSource source;

  @override
  State<ImportCsvScreen> createState() => _ImportCsvScreenState();
}

class _ImportCsvScreenState extends State<ImportCsvScreen> {
  static const int _shownCards = 3;

  late String _name = widget.source.name;
  late CsvSeparator _separator = widget.source.separator;
  late CsvTable _table = widget.source.table;
  late CsvLayout _layout = widget.source.layout;
  late ImportedGroup _group = _read();

  ImportedGroup _read() => _layout.groupOf(_table, name: _name);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final cards = _group.cards;
    return Scaffold(
      appBar: AppBar(title: Text(strings.csvImportTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              children: [
                _layoutPanel(strings),
                const SizedBox(height: 20),
                SectionLabel(strings.bulkReady(cards.length)),
                if (_group.skippedCards > 0) _skippedRows(strings),
                if (cards.isNotEmpty)
                  SurfacePanel(
                    children: [
                      for (final card in cards.take(_shownCards))
                        _CardPreview(card),
                    ],
                  ),
              ],
            ),
          ),
          BottomActionArea(
            child: FilledButton(
              onPressed: cards.isEmpty ? null : _import,
              child: Text(strings.csvImportButton(cards.length)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _layoutPanel(AppLocalizations strings) => SurfacePanel(
    children: [
      PanelRow(
        title: strings.groupNameLabel,
        value: _name,
        onTap: () => _rename(strings),
      ),
      PanelRow(
        title: strings.bulkSeparator,
        value: _separatorName(strings, _separator),
        onTap: () => _chooseSeparator(strings),
      ),
      PanelRow(
        title: strings.csvTitleRow,
        trailing: Switch(
          value: _layout.hasTitles,
          onChanged: (hasTitles) =>
              _setLayout(_layout.withTitles(hasTitles: hasTitles)),
        ),
      ),
      PanelRow(
        title: strings.cardFront,
        value: _columnName(strings, _layout.frontColumn),
        onTap: () async {
          final column = await _chooseColumn(
            strings.cardFront,
            _layout.frontColumn,
          );
          if (column != null) {
            _setLayout(_layout.withFront(column));
          }
        },
      ),
      PanelRow(
        title: strings.cardBack,
        value: _columnName(strings, _layout.backColumn),
        onTap: () async {
          final column = await _chooseColumn(
            strings.cardBack,
            _layout.backColumn,
          );
          if (column != null) {
            _setLayout(_layout.withBack(column));
          }
        },
      ),
    ],
  );

  Widget _skippedRows(AppLocalizations strings) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
    child: Text(
      strings.csvSkippedRows(_group.skippedCards),
      style: TextStyle(
        fontSize: 13,
        color: AlambicColors.of(context).againForeground,
      ),
    ),
  );

  void _setLayout(CsvLayout layout) => setState(() {
    _layout = layout;
    _group = _read();
  });

  Future<void> _rename(AppLocalizations strings) async {
    final name = await showTextInputDialog(
      context,
      title: strings.groupNameLabel,
      label: strings.groupNameLabel,
      initialText: _name,
    );
    if (name != null) {
      setState(() => _name = name);
    }
  }

  /// The columns change with the separator, so the faces go back to the first
  /// two.
  Future<void> _chooseSeparator(AppLocalizations strings) async {
    final separator = await _choose(
      title: strings.bulkSeparator,
      selected: _separator,
      options: [
        for (final separator in CsvSeparator.values)
          (
            value: separator,
            label: _separatorName(strings, separator),
            detail: null,
          ),
      ],
    );
    if (separator != null && separator != _separator) {
      _separator = separator;
      _table = widget.source.tableWith(separator);
      _setLayout(CsvLayout(hasTitles: _layout.hasTitles));
    }
  }

  Future<int?> _chooseColumn(String title, int selected) {
    final strings = AppLocalizations.of(context);
    return _choose(
      title: title,
      selected: selected,
      options: [
        for (var column = 0; column < _table.columnCount; column++)
          (
            value: column,
            label: _columnName(strings, column),
            detail: _layout.exampleOf(_table, column),
          ),
      ],
    );
  }

  /// A bottom sheet with one tile per option. `null` when it is dismissed.
  Future<T?> _choose<T>({
    required String title,
    required T selected,
    required List<({T value, String label, String? detail})> options,
  }) => showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final (:value, :label, :detail) in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: label,
                detail: detail,
                isSelected: value == selected,
                onTap: () => Navigator.of(context).pop(value),
              ),
            ),
        ],
      ),
    ),
  );

  String _columnName(AppLocalizations strings, int column) =>
      _layout.titleOf(_table, column) ?? strings.csvColumn(column + 1);

  String _separatorName(AppLocalizations strings, CsvSeparator separator) =>
      switch (separator) {
        CsvSeparator.comma => strings.csvSeparatorComma,
        CsvSeparator.semicolon => strings.csvSeparatorSemicolon,
        CsvSeparator.tab => strings.csvSeparatorTab,
        CsvSeparator.verticalBar => strings.csvSeparatorVerticalBar,
      };

  void _import() => Navigator.of(context).pop(_read());
}

/// A card as it will be created: its front, then its back under it.
class _CardPreview extends StatelessWidget {
  const _CardPreview(this.card);

  static const int _maxLines = 3;

  final GroupFileCard card;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          card.frontText!,
          maxLines: _maxLines,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Text(
          card.backText!,
          maxLines: _maxLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            color: AlambicColors.of(context).textSecondary,
          ),
        ),
      ],
    ),
  );
}
