import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/widgets/startup_account_prompt.dart';

void main() {
  testWidgets(
    'personal startup never loads account or minimum-version policy',
    (tester) async {
      var accountLoads = 0;
      var policyLoads = 0;
      final route = ValueNotifier<int>(0);
      addTearDown(route.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: StartupAccountPrompt(
            routeListenable: route,
            loadSession: () async {
              accountLoads++;
              throw StateError('Must not be invoked');
            },
            refreshVersionPolicy: () async {
              policyLoads++;
            },
            child: const Scaffold(body: Text('Ready to chat')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      route.value++;
      await tester.pumpAndSettle();
      expect(find.text('Ready to chat'), findsOneWidget);
      expect(accountLoads, 0);
      expect(policyLoads, 0);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
