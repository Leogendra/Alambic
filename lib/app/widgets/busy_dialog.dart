import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Runs [work] behind a spinner that cannot be dismissed, so that nothing
/// else is tapped meanwhile, and closes it when [work] ends or fails.
Future<T> whileBusy<T>(BuildContext context, Future<T> Function() work) async {
  final navigator = Navigator.of(context);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
  );
  try {
    return await work();
  } finally {
    navigator.pop();
  }
}
