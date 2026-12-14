import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../application/notifications/answer_confirmation.dart';
import '../../application/notifications/group_reminder.dart';
import '../../application/notifications/group_reminder_key.dart';
import '../../application/notifications/notification_action.dart';
import '../../application/notifications/notification_presenter.dart';
import '../../application/notifications/review_notification_key.dart';
import '../../application/notifications/review_prompt.dart';
import '../../application/notifications/typed_answer_verdict.dart';
import '../../data/images/image_store.dart';
import '../../domain/cards/card_side.dart';
import '../../domain/reviews/review_outcome.dart';
import '../review_texts.dart';
import 'notification_payload.dart';
import 'shown_payload_store.dart';

/// Review notifications on Android: the group in the header, the asked face
/// as title, the answer as text once revealed, and the answer buttons
/// handled in the background without opening the app. A face with an image
/// shows it once the notification is expanded.
class AndroidNotificationPresenter implements NotificationPresenter {
  AndroidNotificationPresenter(
    this._plugin,
    this._texts,
    this._images,
    this._payloads,
  );

  static const String channelId = 'reviews';

  /// The reminder of every group is a single notification, above any card
  /// id. It replaces the notification that gathered a busy moment in
  /// earlier versions, which used the same id.
  static const int _allGroupsId = 2000000000;

  /// The test notification of the onboarding is a single one too.
  static const int _testId = 2000000001;

  /// Long enough to read the answer, short enough not to pile up in the
  /// shade.
  static const Duration _confirmationLifetime = Duration(seconds: 5);

  final AndroidFlutterLocalNotificationsPlugin _plugin;
  final ReviewTexts _texts;
  final ImageStore _images;
  final ShownPayloadStore _payloads;

  @override
  Future<bool> requestPermission() async =>
      await _plugin.requestNotificationsPermission() ?? false;

  @override
  Future<bool> canNotify() async =>
      await _plugin.areNotificationsEnabled() ?? false;

  @override
  Future<void> openSystemSettings() => _plugin.openAppNotificationSettings();

  @override
  Future<void> showPrompt(ReviewPrompt prompt) {
    final face = _textOf(prompt.prompt);
    final answer = _textOf(prompt.answer);
    final title = _texts.promptTitle(
      prompt.prompt,
      isRevealed: prompt.isRevealed,
      imageShown: _pathOf(prompt.image) != null,
    );
    return _show(
      id: _idOf(prompt.key),
      title: title,
      body: prompt.isRevealed ? answer : null,
      payload: NotificationPayload.encode(
        prompt.key,
        isPrompt: true,
        askedSide: prompt.askedSide,
      ),
      header: _texts.promptHeader(prompt),
      style: prompt.isRevealed
          ? _answerStyle(answer, prompt.answerImage, title: face)
          // Empty rather than absent for an image alone: Android would
          // reuse the title, which only asks to expand.
          : _picture(prompt.image, title: face ?? ''),
      // A chained card follows the answer of the previous one, and a card
      // whose answer is shown or hidden replaces itself without a sound.
      onlyAlertOnce: !prompt.alert || prompt.key.chain != null,
      silent: !prompt.alert,
      actions: _cardActions(
        isRevealed: prompt.isRevealed,
        typedAnswer: prompt.typedAnswer,
      ),
      reportsSwipe: true,
    );
  }

  /// "Again", "Reveal", "Correct"; "Again", "Reveal", "Answer" for a typed
  /// answer; "Again", "Hide", "Correct" once revealed. Each button keeps its
  /// place.
  List<AndroidNotificationAction> _cardActions({
    required bool isRevealed,
    required bool typedAnswer,
  }) {
    final strings = _texts.strings;
    // Kept on screen: what the answer did, the verdict, the answer or the
    // next chained card replaces the notification in place.
    AndroidNotificationAction action(
      NotificationAction action,
      String label, {
      List<AndroidNotificationActionInput> inputs = const [],
    }) => AndroidNotificationAction(
      action.name,
      label,
      cancelNotification: false,
      inputs: inputs,
    );
    final again = action(NotificationAction.again, strings.reviewAgain);
    final correct = action(NotificationAction.correct, strings.reviewCorrect);
    if (isRevealed) {
      return [
        again,
        action(NotificationAction.hide, strings.notificationHide),
        correct,
      ];
    }
    final reveal = action(
      NotificationAction.reveal,
      strings.notificationReveal,
    );
    if (typedAnswer) {
      return [
        again,
        reveal,
        action(
          NotificationAction.answer,
          strings.notificationAnswerButton,
          inputs: [
            AndroidNotificationActionInput(label: strings.typedAnswerField),
          ],
        ),
      ];
    } else {
      return [again, reveal, correct];
    }
  }

  @override
  Future<void> showVerdict(TypedAnswerVerdict verdict) {
    final chained = verdict.key.chain != null;
    final title = _texts.verdict(verdict);
    final answer = _textOf(verdict.answer);
    return _show(
      id: _idOf(verdict.key),
      title: title,
      body: answer,
      // Not a prompt: the planner leaves it alone.
      payload: NotificationPayload.encode(
        verdict.key,
        isPrompt: false,
        askedSide: CardSide.front,
      ),
      header: verdict.groupName,
      style: _answerStyle(answer, verdict.answerImage, title: title),
      onlyAlertOnce: true,
      silent: true,
      // A chained card waits for "OK" to move on, nothing else would.
      timeout: chained ? null : _confirmationLifetime,
      actions: [
        if (chained)
          AndroidNotificationAction(
            NotificationAction.acknowledge.name,
            _texts.strings.commonOk,
            cancelNotification: false,
          ),
      ],
    );
  }

  @override
  Future<void> showConfirmation(AnswerConfirmation confirmation) {
    final title = _texts.confirmation(confirmation);
    final answer = _textOf(confirmation.answer);
    return _show(
      id: _idOf(confirmation.key),
      title: title,
      body: answer,
      // Not a prompt: the planner leaves it alone, and it closes by itself.
      payload: NotificationPayload.encode(
        confirmation.key,
        isPrompt: false,
        askedSide: CardSide.front,
      ),
      header: confirmation.groupName,
      style: _answerStyle(answer, confirmation.answerImage, title: title),
      onlyAlertOnce: true,
      silent: true,
      timeout: _confirmationLifetime,
      actions: const [],
    );
  }

  @override
  Future<void> showTestPrompt({bool isRevealed = false, bool alert = true}) {
    final answer = _texts.testAnswer;
    return _show(
      id: _testId,
      title: _texts.testQuestion,
      body: isRevealed ? answer : null,
      payload: NotificationPayload.encodeTest(),
      header: _texts.testGroupName,
      style: isRevealed ? BigTextStyleInformation(answer) : null,
      onlyAlertOnce: !alert,
      silent: !alert,
      actions: _cardActions(isRevealed: isRevealed, typedAnswer: false),
    );
  }

  @override
  Future<void> showTestConfirmation(
    ReviewOutcome outcome, {
    required DateTime dueAt,
    required DateTime answeredAt,
  }) {
    final answer = _texts.testAnswer;
    return _show(
      id: _testId,
      title: _texts.answered(outcome, dueAt: dueAt, answeredAt: answeredAt),
      body: answer,
      payload: NotificationPayload.encodeTest(),
      header: _texts.testGroupName,
      style: BigTextStyleInformation(answer),
      onlyAlertOnce: true,
      silent: true,
      timeout: _confirmationLifetime,
      actions: const [],
    );
  }

  @override
  Future<void> dismiss(ReviewNotificationKey key) => _cancel(_idOf(key));

  /// Only the recorded payload changes, so nothing moves on screen.
  @override
  Future<void> markAnswered(ReviewNotificationKey key) => _payloads.replace(
    _idOf(key),
    NotificationPayload.encode(key, isPrompt: false, askedSide: CardSide.front),
  );

  @override
  Future<List<ReviewNotificationKey>> shownPrompts() async => [
    for (final payload in await _shownPayloads())
      ?NotificationPayload.decodePrompt(payload),
  ];

  @override
  Future<void> showGroupReminder(GroupReminder reminder) => _show(
    id: _groupIdOf(reminder.key),
    title: _texts.groupReminderTitle(reminder),
    body: _texts.groupReminderDetail(reminder),
    payload: NotificationPayload.encodeGroup(reminder),
    onlyAlertOnce: !reminder.alert,
    silent: !reminder.alert,
    reportsSwipe: true,
    actions: [
      AndroidNotificationAction(
        NotificationAction.open.name,
        _texts.strings.notificationOpenApp,
        showsUserInterface: true,
      ),
      // Kept on screen: the notification is replaced by the first card.
      AndroidNotificationAction(
        NotificationAction.start.name,
        _texts.strings.notificationStartHere,
        cancelNotification: false,
      ),
    ],
  );

  @override
  Future<void> dismissGroupReminder(GroupReminderKey key) =>
      _cancel(_groupIdOf(key));

  @override
  Future<Map<GroupReminderKey, int>> shownGroupReminders() async => {
    for (final payload in await _shownPayloads())
      ?NotificationPayload.decodeGroup(payload):
          NotificationPayload.decodeGroupCount(payload),
  };

  /// Records the payload before showing: a notification without one is
  /// invisible to the planner, a payload without a notification is dropped
  /// by the next [_shownPayloads].
  ///
  /// The shade sorts notifications by their `when`, the most recent first,
  /// and Android sets it to the time of each update unless given. A
  /// notification that alerts only once replaces one on screen, so it keeps
  /// the moment that one was first shown, and with it its place; one that
  /// alerts comes on top. The moment is the system time: a `when` in the
  /// future would be ignored.
  ///
  /// A notification that [reportsSwipe] tells a background isolate when it
  /// is swiped away, never when the app closes it.
  Future<void> _show({
    required int id,
    String? title,
    String? body,
    required String payload,
    String? header,
    StyleInformation? style,
    bool onlyAlertOnce = false,
    bool silent = false,
    Duration? timeout,
    bool reportsSwipe = false,
    required List<AndroidNotificationAction> actions,
  }) async {
    final shownAt =
        (onlyAlertOnce ? await _payloads.shownAt(id) : null) ?? DateTime.now();
    await _payloads.put(id, payload, shownAt: shownAt);
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: AndroidNotificationDetails(
        channelId,
        _texts.strings.notificationChannelName,
        channelDescription: _texts.strings.notificationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        when: shownAt.millisecondsSinceEpoch,
        subText: header,
        // The image of a picture style, as a thumbnail when collapsed.
        largeIcon: style is BigPictureStyleInformation
            ? style.bigPicture
            : null,
        styleInformation: style,
        onlyAlertOnce: onlyAlertOnce,
        silent: silent,
        timeoutAfter: timeout?.inMilliseconds,
        dismissIsolate: reportsSwipe
            ? NotificationDismissedIsolate.background
            : null,
        actions: actions,
      ),
    );
  }

  Future<void> _cancel(int id) async {
    await _plugin.cancel(id: id);
    await _payloads.remove(id);
  }

  /// The payloads of the notifications on screen. Android lists them
  /// without payload, so they come from the store, which forgets the ones
  /// closed meanwhile, by the user or after their timeout.
  Future<List<String>> _shownPayloads() async {
    final ids = {
      for (final notification in await _plugin.getActiveNotifications())
        ?notification.id,
    };
    await _payloads.retain(ids);
    final payloads = await _payloads.load();
    return [for (final id in ids) ?payloads[id]];
  }

  /// A card chained in a grouped reminder takes the place of the reminder.
  static int _idOf(ReviewNotificationKey key) {
    final chain = key.chain;
    return chain == null ? key.cardId : _groupIdOf(chain);
  }

  /// The reminders of a group use negative ids, which no card uses.
  static int _groupIdOf(GroupReminderKey key) => switch (key.groupId) {
    null => _allGroupsId,
    final groupId => -1 - groupId,
  };

  /// The text of a face, `null` for a face that is an image alone: the image
  /// speaks for itself.
  static String? _textOf(String face) => face.isEmpty ? null : face;

  /// The answer in the expanded notification: its image under [title] when
  /// it has one, else [answer] as long text.
  StyleInformation _answerStyle(
    String? answer,
    String? image, {
    required String? title,
  }) =>
      _picture(image, title: title, summary: answer) ??
      BigTextStyleInformation(answer ?? '');

  /// The image named [image] in the expanded notification, with [title] and
  /// [summary] in place of the title and text (`_show` also makes it the
  /// thumbnail of the collapsed view); `null` without an image, or when its
  /// file is gone.
  StyleInformation? _picture(
    String? image, {
    required String? title,
    String? summary,
  }) {
    final path = _pathOf(image);
    if (path == null) {
      return null;
    }
    return BigPictureStyleInformation(
      FilePathAndroidBitmap(path),
      // The thumbnail of the collapsed view would repeat the image.
      hideExpandedLargeIcon: true,
      contentTitle: title,
      summaryText: summary,
    );
  }

  /// The file of the image named [image], `null` when it has none or the
  /// file is gone.
  String? _pathOf(String? image) {
    final path = image == null ? null : _images.pathOf(image);
    return path != null && File(path).existsSync() ? path : null;
  }
}
