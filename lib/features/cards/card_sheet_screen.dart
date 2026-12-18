import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/date_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/theme/alambic_theme.dart';
import '../../application/cards/card_providers.dart';
import '../../application/groups/group_providers.dart';
import '../../application/notifications/guard_providers.dart';
import '../../application/review_schedules/review_schedule_providers.dart';
import '../../application/scheduling/scheduling_providers.dart';
import '../../domain/cards/card_face.dart';
import '../../domain/cards/card_side.dart';
import '../../domain/cards/flashcard.dart';
import '../../domain/groups/sequence_end.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../domain/scheduling/clock_time.dart';
import '../../domain/scheduling/step_target.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_launcher.dart';
import 'card_editor_screen.dart';
import 'card_image.dart';
import 'card_progress_panel.dart';
import 'card_status_formatter.dart';
import 'card_status_formatter_provider.dart';
import 'last_answers.dart';
import 'step_sheet.dart';

/// Card sheet: its front, its back once revealed, where it stands with the
/// track of its steps, and its last answers; "Review now" stays at the
/// bottom.
class CardSheetScreen extends ConsumerStatefulWidget {
  const CardSheetScreen({required this.cardId, super.key});

  final int cardId;

  @override
  ConsumerState<CardSheetScreen> createState() => _CardSheetScreenState();
}

class _CardSheetScreenState extends ConsumerState<CardSheetScreen> {
  /// The back shows once asked, until the sheet is left.
  bool _backRevealed = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final card = ref.watch(cardProvider(widget.cardId)).value;
    final catalog = ref.watch(reviewScheduleCatalogProvider).value;
    final formatter = watchCardStatusFormatter(context, ref);
    final dailySlot = ref
        .watch(notificationTimeSettingsProvider)
        .value
        ?.dailySlot;
    if (card == null ||
        catalog == null ||
        formatter == null ||
        dailySlot == null) {
      return Scaffold(appBar: AppBar());
    }
    final group = ref.watch(groupProvider(card.groupId)).value;
    final groupName = group?.name ?? '';
    final reviewSchedule = catalog.reviewScheduleForGroup(card.groupId);
    final end = catalog.sequenceEndForGroup(card.groupId);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          groupName,
          style: TextStyle(
            fontSize: 15,
            color: AlambicColors.of(context).textSecondary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: strings.cardSheetEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (context) => CardEditorScreen(cardId: widget.cardId),
              ),
            ),
          ),
          PopupMenuButton<void>(
            itemBuilder: (context) => [
              PopupMenuItem(
                padding: AlambicTheme.menuItemPadding,
                onTap: _confirmDelete,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      Text(
                        strings.cardSheetDelete,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _FacesPanel(
              card: card,
              side: group?.askedSides.shownSide ?? CardSide.front,
              backRevealed: _backRevealed,
              onReveal: () => setState(() => _backRevealed = true),
            ),
            const SizedBox(height: 14),
            CardProgressPanel(
              card: card,
              reviewSchedule: reviewSchedule,
              end: end,
              formatter: formatter,
              onChangeStep: () =>
                  _changeStep(card, reviewSchedule, end, formatter, dailySlot),
            ),
            const SizedBox(height: 28),
            LastAnswers(cardId: card.id, formatter: formatter),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () =>
                openSession(context, ref, [card.id], closesWhenDone: true),
            icon: const Icon(Icons.play_arrow),
            label: Text(
              strings.cardSheetReviewNow,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }

  /// Offers every step with the date it would give. The queue asks for a
  /// confirmation, since the card loses its progression; any other step
  /// applies at once and tells its date.
  Future<void> _changeStep(
    Flashcard card,
    ReviewSchedule reviewSchedule,
    SequenceEnd end,
    CardStatusFormatter formatter,
    ClockTime dailySlot,
  ) async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final scheduler = ref.read(reviewSchedulerProvider);
    final current = StepTarget.of(card, reviewSchedule);
    final target = await showStepSheet(
      context,
      reviewSchedule: reviewSchedule,
      end: end,
      current: current,
      offersQueue: !card.isPending,
      dueAtOf: (target) => switch (target.reachedIn(reviewSchedule, end)) {
        null => null,
        final reached =>
          scheduler
              .atStep(reached, from: formatter.now, dailySlot: dailySlot)
              .dueAt,
      },
    );
    if (target == null || target == current) {
      return;
    } else if (target is PendingTarget) {
      final confirmed = await _confirm(
        strings.stepSheetPendingConfirmTitle,
        strings.stepSheetPendingConfirmBody,
        strings.stepSheetPendingConfirm,
      );
      if (confirmed) {
        await ref.read(cardServiceProvider).setStep(card.id, target);
      }
    } else {
      final dueAt = await ref
          .read(cardServiceProvider)
          .setStep(card.id, target);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            dueAt == null
                ? strings.nextReviewLearned
                : strings.cardSheetNextReviewIn(strings.dayDateTime(dueAt)),
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final strings = AppLocalizations.of(context);
    final confirmed = await _confirm(
      strings.cardSheetDelete,
      strings.cardSheetDeleteConfirm,
      strings.commonDelete,
      destructive: true,
    );
    if (confirmed && mounted) {
      final navigator = Navigator.of(context);
      await ref.read(cardServiceProvider).delete(widget.cardId);
      navigator.pop();
    }
  }

  /// Asks [title] and [body]; a [destructive] [action] is shown in red.
  Future<bool> _confirm(
    String title,
    String body,
    String action, {
    bool destructive = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppLocalizations.of(context).commonCancel),
            ),
            TextButton(
              style: destructive
                  ? TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    )
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

/// The face the group asks ([side]), then the other one under a divider,
/// hidden behind "Reveal" until [backRevealed].
class _FacesPanel extends StatelessWidget {
  const _FacesPanel({
    required this.card,
    required this.side,
    required this.backRevealed,
    required this.onReveal,
  });

  final Flashcard card;
  final CardSide side;
  final bool backRevealed;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _face(_label(side, strings), card.face(side), colors),
          Divider(height: 1, color: colors.divider),
          if (backRevealed)
            _face(
              _label(side.opposite, strings),
              card.face(side.opposite),
              colors,
            )
          else
            InkWell(
              onTap: onReveal,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    _faceLabel(_label(side.opposite, strings), colors),
                    Row(
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 20,
                          color: colors.accentText,
                        ),
                        Flexible(
                          child: Text(
                            strings.sessionReveal,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colors.accentText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _face(String label, CardFace face, AlambicColors colors) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        _faceLabel(label, colors),
        if (face.hasText)
          Text(
            face.text!,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        if (face.imagePath case final image?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: CardImage.stored(image, height: 140),
          ),
      ],
    ),
  );

  String _label(CardSide side, AppLocalizations strings) => switch (side) {
    CardSide.front => strings.cardFront,
    CardSide.back => strings.cardBack,
  };

  Widget _faceLabel(String label, AlambicColors colors) => Text(
    label.toUpperCase(),
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.7,
      color: colors.textSecondary,
    ),
  );
}
