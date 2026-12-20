/// The pages outside the app that Settings opens, and the address that
/// receives the mails of its users.
abstract final class AppLinks {
  static const contactAddress = 'contact@alambic.gatienh.fr';

  static final repository = Uri.parse('https://github.com/Leogendra/Alambic');

  /// The GitHub page where a new issue starts from a bug report or a feature
  /// request form.
  static final newIssue = Uri.parse(
    'https://github.com/Leogendra/Alambic/issues/new/choose',
  );

  static final privacyPolicy = Uri.parse(
    'https://github.com/Leogendra/Alambic/blob/main/PRIVACY_POLICY.md',
  );

  static final playStore = Uri.parse(
    'https://play.google.com/store/apps/details?id=fr.gatienh.alambic',
  );

  static final kofi = Uri.parse('https://ko-fi.com/leogendra');

  /// A mail to [contactAddress], with the installed [version] at the foot of
  /// its body. The subject and the body are percent-encoded by hand: the
  /// query encoding of [Uri] turns spaces into "+", which mail apps show as
  /// they are.
  static Uri contactEmail(String version) => Uri.parse(
    'mailto:$contactAddress'
    '?subject=Alambic'
    '&body=${Uri.encodeComponent('\n\n--\nAlambic $version')}',
  );
}
