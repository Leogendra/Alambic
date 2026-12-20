/// What the app says about itself: its version, and the pages outside it
/// that Settings opens. The platform plugins are behind this interface so
/// that the screens showing them are tested without a phone.
abstract interface class AppAbout {
  /// The version of the installed app, without its build number ("1.0.0").
  Future<String> version();

  /// Opens [link] in the app of the phone that handles it: the browser, the
  /// Play Store or the mail app. Completes with `false` when no app opens it.
  Future<bool> open(Uri link);
}
