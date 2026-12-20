import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../app/theme/alambic_theme.dart';
import '../../application/groups/ready_group_providers.dart';
import '../../application/notifications/notification_providers.dart';
import '../../application/onboarding/onboarding_providers.dart';
import '../../application/preferences/interface_settings_providers.dart';
import '../../data/ready_groups/ready_group_edition.dart';
import '../../l10n/generated/app_localizations.dart';
import 'distillation_page.dart';
import 'permissions_page.dart';
import 'welcome_page.dart';

/// The three welcome screens of the first launch: the principle, the
/// distillation, and the notification permissions with the reminder time.
/// The screens slide under a fixed bottom: the position of the screen and its
/// button. Going through them opens the app for good on the Groups tab, which
/// points out "New". Skipping them from any screen opens the app on Home.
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
  static const _slideDuration = Duration(milliseconds: 300);

  final _pages = PageController();
  int _page = 0;
  bool _isAsking = false;
  bool _isFinishing = false;

  bool get _isLastPage => _page == OnboardingScreen.pageCount - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Slides to [page], or shows it at once when the system asks for no
  /// animation.
  void _goTo(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: _slideDuration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _next() => _goTo(_page + 1);

  void _back() => _goTo(_page - 1);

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

  /// Asks for the right to post notifications, then for exact alarms while
  /// they are refused, and ends the onboarding without waiting for the user
  /// to come back from the system page of exact alarms.
  Future<void> _allowNotifications() async {
    setState(() => _isAsking = true);
    await ref.read(notificationPresenterProvider).requestPermission();
    final alarms = ref.read(alarmSchedulerProvider);
    if (!await alarms.canScheduleExact()) {
      await alarms.requestExactPermission();
    }
    if (mounted) {
      await _finish(pointOutNew: true);
    }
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
    final strings = AppLocalizations.of(context);
    // Read from the first screen, so that the next ones show them at once.
    final readyGroupCards = ref.watch(readyGroupProvider(_edition)).value;
    final isLocked = _isAsking || _isFinishing;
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
                child: PageView(
                  controller: _pages,
                  // No sliding away while the permissions are asked.
                  physics: isLocked
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    const WelcomePage(),
                    DistillationPage(
                      readyGroupCardCount: readyGroupCards?.cards.length,
                    ),
                    const PermissionsPage(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    _PageDots(current: _page),
                    if (_isLastPage)
                      FilledButton(
                        onPressed: isLocked ? null : _allowNotifications,
                        child: Text(strings.onboardingAllowNotifications),
                      )
                    else
                      FilledButton(
                        onPressed: _next,
                        child: Text(strings.onboardingNext),
                      ),
                  ],
                ),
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

/// The position of the current screen among the welcome screens.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        for (var index = 0; index < OnboardingScreen.pageCount; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: index == current ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: index == current ? colors.accent : colors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
