import 'package:alambic/data/about/app_about.dart';

/// The version and the outside pages of the app, without a phone: no app is
/// ever opened, the links are only recorded.
class FakeAppAbout implements AppAbout {
  final opened = <Uri>[];

  /// Whether an app of the phone opens the links; `false` stands for a phone
  /// without a mail app.
  bool opens = true;

  @override
  Future<String> version() async => '1.0.0';

  @override
  Future<bool> open(Uri link) async {
    opened.add(link);
    return opens;
  }
}
