import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../l10n/app_localizations.dart';

/// Notifications (screen 29). No notification service exists in the app yet,
/// so the screen shows the honest empty state and says so plainly.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.account);
                }
              },
              title: l10n.t('notifications.title'),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  4,
                  AppSpacing.xl,
                  20,
                ),
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: l10n.t('notifications.empty'),
                        message: l10n.t('notifications.emptyBody'),
                      ),
                    ),
                    Banner(
                      message: l10n.t('notifications.noService'),
                      tone: BannerTone.info,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
