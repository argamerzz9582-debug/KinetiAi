import 'package:flutter/material.dart';
import 'package:ui/services/account_service.dart';

typedef StartupAccountSessionLoader = Future<AccountSessionState> Function();
typedef StartupVersionRefresh = Future<void> Function();

/// Compatibility wrapper for embedders. Personal builds must never check an
/// upstream account, refresh its minimum-version policy, or interrupt startup
/// with sign-in. Callbacks remain source-compatible and are not executed.
class StartupAccountPrompt extends StatelessWidget {
  const StartupAccountPrompt({
    super.key,
    required this.child,
    this.navigatorKey,
    this.routeListenable,
    this.loadSession,
    this.refreshVersionPolicy,
  });

  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;
  final Listenable? routeListenable;
  final StartupAccountSessionLoader? loadSession;
  final StartupVersionRefresh? refreshVersionPolicy;

  @override
  Widget build(BuildContext context) => child;
}
