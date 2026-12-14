import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../app/theme/alambic_theme.dart';
import '../../application/groups/ready_group_providers.dart';
import '../../application/onboarding/onboarding_providers.dart';
import '../../application/preferences/interface_settings_providers.dart';
import '../../data/ready_groups/ready_group_edition.dart';
import '../../l10n/generated/app_localizations.dart';
import 'distillation_page.dart';
import 'permissions_page.dart';
import 'welcome_page.dart';

/// The three welcome screens of the first launch: the principle, the
/// distillation, and the notification permissions with the reminder time.
/// Going through them opens the app for good on the Groups tab, which points
/// out "New". Skipping them from any screen opens the app on Home.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const int pageCount = 3;

  /// The id of the theme of the ready-to-use group whose number of cards the
  /// distillation screen shows: its whole.
  static const String readyGroupThemeId = 'capitals';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;
  bool _isFinishing = false;

  void _next() => setState(() => _page++);

  void _back() => setState(() => _page--);

  /// The ready-to-use group in the language of the app, or in the first language
  /// of its theme when it is not written in that of the app.
  ReadyGroupEdition get _edition {
    final theme = ref
        .read(readyGroupCatalogProvider)
        .theme(OnboardingScreen.readyGroupThemeId);
    final appLanguageCode = Localizations.localeOf(context).languageCode;
    return (
      theme: theme,
      variant: theme.whole,
      languageCode: theme.languageCodes.contains(appLanguageCode)
          ? appLanguageCode
          : theme.languageCodes.first,
    );
  }

  /// Ends the onboarding. When [pointOutNew], the tabs open on Groups with
  /// "New" pointed out.
  Future<void> _finish({required bool pointOutNew}) async {
    setState(() => _isFinishing = true);
    if (pointOutNew) {
      ref.read(newGroupTourProvider.notifier).request();
    }
    await ref.read(interfaceSettingsProvider.notifier).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    // Read from the first screen, so that the next ones show them at once.
    final readyGroupCards = ref.watch(readyGroupProvider(_edition)).value;
    return PopScope(
      // The system back goes to the previous screen, and leaves the app from
      // the first one.
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _back();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(
                onBack: _page == 0 ? null : _back,
                onSkip: _isFinishing ? null : () => _finish(pointOutNew: false),
              ),
              Expanded(
                child: switch (_page) {
                  0 => WelcomePage(onNext: _next),
                  1 => DistillationPage(
                    readyGroupCardCount: readyGroupCards?.cards.length,
                    onNext: _next,
                  ),
                  _ => PermissionsPage(
                    onNext: () => _finish(pointOutNew: true),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Back" to the previous screen, absent on the first one, and "Skip".
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onSkip});

  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 24, 12, 0),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                onPressed: onBack,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                color: colors.textTertiary,
                icon: const Icon(Icons.chevron_left),
              ),
            const Spacer(),
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: colors.textSecondary,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(
                  fontFamily: AlambicTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(AppLocalizations.of(context).onboardingSkip),
            ),
          ],
        ),
      ),
    );
  }
}
