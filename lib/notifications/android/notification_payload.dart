import 'dart:convert';

import '../../application/notifications/group_reminder.dart';
import '../../application/notifications/group_reminder_key.dart';
import '../../application/notifications/notification_target.dart';
import '../../application/notifications/review_notification_key.dart';
import '../../domain/cards/card_side.dart';

/// The key of a notification, carried in its payload so that a pressed
/// button knows what it answers: a card and the face it asks, possibly
/// chained in a grouped reminder, or the count of a grouped reminder, of a
/// group or of every group.
abstract final class NotificationPayload {
  static String encode(
    ReviewNotificationKey key, {
    required bool isPrompt,
    required CardSide askedSide,
  }) {
    final chain = key.chain;
    return jsonEncode({
      'card': key.cardId,
      'side': askedSide.name,
      'prompt': isPrompt,
      if (chain != null) ...{'chained': true, ..._reminderFields(chain)},
    });
  }

  static String encodeGroup(GroupReminder reminder) => jsonEncode({
    'summary': true,
    ..._reminderFields(reminder.key),
    'count': reminder.count,
  });

  /// The test notification, tied to no card nor group: every other decoder
  /// ignores it, so a touch on it opens no session.
  static String encodeTest() => jsonEncode({'test': true});

  static bool isTest(String? payload) => _fields(payload)?['test'] == true;

  /// `null` for a payload that is not a card notification.
  static ReviewNotificationKey? decode(String? payload) {
    final fields = _fields(payload);
    return fields == null || fields['card'] is! int ? null : _key(fields);
  }

  /// The face asked by a card notification; the front when the payload does
  /// not say.
  static CardSide askedSide(String? payload) =>
      CardSide.values
          .where((side) => side.name == _fields(payload)?['side'])
          .firstOrNull ??
      CardSide.front;

  /// Like [decode], but only for cards not answered yet.
  static ReviewNotificationKey? decodePrompt(String? payload) {
    final fields = _fields(payload);
    return fields != null && fields['card'] is int && fields['prompt'] == true
        ? _key(fields)
        : null;
  }

  /// `null` for a payload that is not the count of a grouped reminder. The
  /// notification gathering a busy moment, shown by earlier versions, is
  /// read as the reminder of every group, which took its place.
  static GroupReminderKey? decodeGroup(String? payload) {
    final fields = _fields(payload);
    if (fields != null && fields['summary'] == true) {
      return _reminderKey(fields);
    } else if (fields != null && fields['digest'] == true) {
      return const GroupReminderKey.all();
    } else {
      return null;
    }
  }

  /// The count shown by a grouped reminder, `0` for any other notification.
  static int decodeGroupCount(String? payload) =>
      _fields(payload)?['count'] as int? ?? 0;

  /// What the session opened by touching the notification starts with: its
  /// card while unanswered, else the group of its reminder, else every due
  /// card; `null` for a payload that is not a notification of the app.
  static NotificationTarget? target(String? payload) {
    final fields = _fields(payload);
    final group = fields?['group'] as int?;
    if (fields == null) {
      return null;
    } else if (fields['card'] is int && fields['prompt'] == true) {
      return NotificationTarget.card(
        fields['card'] as int,
        askedSide(payload),
        groupId: group,
      );
    } else if (group != null) {
      return NotificationTarget.group(group);
    } else if (fields['all'] == true ||
        fields['digest'] == true ||
        fields['card'] is int) {
      return const NotificationTarget.allDue();
    } else {
      return null;
    }
  }

  static Map<String, dynamic>? _fields(String? payload) {
    if (payload == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static ReviewNotificationKey _key(Map<String, dynamic> fields) =>
      ReviewNotificationKey(
        cardId: fields['card'] as int,
        chain: fields['chained'] == true ? _reminderKey(fields) : null,
      );

  static Map<String, Object> _reminderFields(GroupReminderKey key) =>
      switch (key.groupId) {
        null => {'all': true},
        final groupId => {'group': groupId},
      };

  static GroupReminderKey _reminderKey(Map<String, dynamic> fields) =>
      fields['all'] == true
      ? const GroupReminderKey.all()
      : GroupReminderKey(fields['group'] as int);
}
