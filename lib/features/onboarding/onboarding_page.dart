import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';

/// Layout shared by the welcome screens: an illustration, a title, a short
/// text and the content of the screen, centred in the height. The position
/// of the screen and its button stay fixed under the screens, in
/// `OnboardingScreen`. The text waits for what it depends on when [body] is
/// `null`.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    required this.title,
    required this.body,
    this.illustration,
    this.child,
    super.key,
  });

  final String title;
  final String? body;
  final Widget? illustration;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32,
            children: [
              ?illustration,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      letterSpacing: -0.68,
                    ),
                  ),
                  if (body case final body?)
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.45,
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
              ?child,
            ],
          ),
        ),
      ),
    );
  }
}

/// The frame of an illustration: a [title] in capitals, the drawing and a
/// [hint] under it.
class IllustrationCard extends StatelessWidget {
  const IllustrationCard({
    required this.title,
    required this.hint,
    required this.child,
    super.key,
  });

  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
              color: colors.textSecondary,
            ),
          ),
          child,
          Text(
            hint,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
