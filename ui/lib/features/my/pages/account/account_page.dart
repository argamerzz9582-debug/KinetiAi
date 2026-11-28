import 'package:flutter/material.dart';
import 'package:ui/core/router/go_router_manager.dart';
import 'package:ui/features/my/pages/my/my_page.dart';

/// Retained for source compatibility with older integrations. Personal builds
/// have no server quota; callers should not display a quota countdown.
String formatWeeklyQuotaResetCountdown(DateTime now, {required bool english}) {
  final startOfToday = DateTime(now.year, now.month, now.day);
  final nextMonday = startOfToday.add(Duration(days: 8 - now.weekday));
  final totalHours = (nextMonday.difference(now).inMinutes / 60).ceil();
  return '${totalHours ~/ 24}d ${totalHours % 24}h';
}

/// Compatibility destination for old account links. No credentials or session
/// are created and onAuthenticated is deliberately never invoked.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key})
    : authOnly = false,
      onAuthenticated = null,
      showAuthHeading = true,
      fitAuthContent = false;

  const AccountPage.authOnly({
    super.key,
    this.onAuthenticated,
    this.showAuthHeading = true,
    this.fitAuthContent = false,
  }) : authOnly = true;

  final bool authOnly;
  final VoidCallback? onAuthenticated;
  final bool showAuthHeading;
  final bool fitAuthContent;

  @override
  Widget build(BuildContext context) {
    if (!authOnly) return const MyPage();
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showAuthHeading) ...[
            Text(
              'No account required',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
          ],
          const Text(
            'Kinetix AI does not connect to the upstream account service. Configure your own model provider to use AI services.',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () =>
                GoRouterManager.push('/home/model_provider_setting'),
            icon: const Icon(Icons.tune),
            label: const Text('Configure your provider'),
          ),
        ],
      ),
    );
  }
}
