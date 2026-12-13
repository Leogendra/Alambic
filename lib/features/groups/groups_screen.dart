import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/spotlight_route.dart';
import '../../app/widgets/surface_panel.dart';
import '../../app/widgets/text_input_dialog.dart';
import '../../application/cards/card_providers.dart';
import '../../application/groups/group_providers.dart';
import '../../application/onboarding/onboarding_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cards/card_list_tile.dart';
import '../cards/card_navigation.dart';
import '../cards/card_status_formatter_provider.dart';
import 'group_detail_screen.dart';
import 'group_summary_tile.dart';
import 'new_group_dialog.dart';
import 'sample_groups_screen.dart';

/// Groups tab: card search on top, then the groups. Right after the
/// onboarding, "New" is pointed out.
class GroupsScreen extends ConsumerStatefulWidget {
  const GroupsScreen({super.key});

  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen> {
  String _query = '';
  final GlobalKey _newButton = GlobalKey();
  final GlobalKey _newContent = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (ref.read(newGroupTourProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pointOutNew());
    }
  }

  /// Dims the tab but "New"; touching it goes on as "New" does.
  Future<void> _pointOutNew() async {
    if (!mounted || !ref.read(newGroupTourProvider.notifier).take()) {
      return;
    }
    final touched = await showSpotlight(
      context,
      target: _newButton,
      frame: _newContent,
      message: AppLocalizations.of(context).groupsNewTour,
    );
    if (touched && mounted) {
      await _createGroup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        _header(strings),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            hintText: strings.groupsSearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (text) => setState(() => _query = text.trim()),
        ),
        const SizedBox(height: 16),
        if (_query.isEmpty) _groupList(strings) else _searchResults(strings),
      ],
    );
  }

  Widget _header(AppLocalizations strings) => Text(
    strings.groupsTitle,
    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
  );

  /// One row per group, in a single panel, then "New" under the last one.
  Widget _groupList(AppLocalizations strings) {
    final summaries = ref.watch(groupSummariesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summaries.isNotEmpty)
          SurfacePanel(
            children: [
              for (final summary in summaries)
                GroupSummaryTile(
                  summary: summary,
                  onTap: () => _openGroup(summary.groupId),
                ),
            ],
          ),
        const SizedBox(height: 8),
        TextButton(
          key: _newButton,
          onPressed: _createGroup,
          child: Row(
            key: _newContent,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 18),
              const SizedBox(width: 8),
              Text(strings.commonNew),
            ],
          ),
        ),
      ],
    );
  }

  Widget _searchResults(AppLocalizations strings) {
    final results = ref.watch(cardSearchProvider(_query)).value ?? const [];
    final formatter = watchCardStatusFormatter(context, ref);
    if (results.isEmpty || formatter == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          strings.groupsNoResult,
          textAlign: TextAlign.center,
          style: TextStyle(color: AlambicColors.of(context).textSecondary),
        ),
      );
    } else {
      return SurfacePanel(
        children: [
          for (final card in results)
            CardListTile(
              card: card,
              formatter: formatter,
              onTap: () => openCard(context, card.id),
            ),
        ],
      );
    }
  }

  void _openGroup(int groupId) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => GroupDetailScreen(groupId: groupId),
    ),
  );

  Future<void> _createGroup() async {
    final choice = await showNewGroupDialog(context);
    if (!mounted) {
      return;
    }
    switch (choice) {
      case null:
        return;
      case NewGroupChoice.empty:
        await _createEmptyGroup();
      case NewGroupChoice.sample:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const SampleGroupsScreen(),
          ),
        );
    }
  }

  Future<void> _createEmptyGroup() async {
    final strings = AppLocalizations.of(context);
    final name = await showTextInputDialog(
      context,
      title: strings.newGroupTitle,
      label: strings.groupNameLabel,
    );
    if (name != null) {
      await ref.read(groupServiceProvider).create(name);
    }
  }
}
