import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui/features/my/pages/account/account_page.dart';
import 'package:ui/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('cn.com.omnimind.bot/account');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  test('compatibility countdown is English for every legacy locale', () {
    expect(
      formatWeeklyQuotaResetCountdown(
        DateTime(2026, 8, 13, 12),
        english: false,
      ),
      '3d 12h',
    );
    expect(
      formatWeeklyQuotaResetCountdown(DateTime(2026, 8, 17), english: true),
      '7d 0h',
    );
  });

  testWidgets(
    'old auth sheets explain personal providers without creating a session',
    (tester) async {
      var accountCalls = 0;
      var authenticated = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async {
            accountCalls++;
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AccountPage.authOnly(
              onAuthenticated: () => authenticated = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No account required'), findsOneWidget);
      expect(find.text('Configure your provider'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(accountCalls, 0);
      expect(authenticated, isFalse);
    },
  );

  testWidgets('old account destination shows the local workspace', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AccountPage()));
    await tester.pumpAndSettle();
    expect(find.text('Your workspace'), findsOneWidget);
    expect(find.text('Edit local profile'), findsOneWidget);
    expect(
      find.text('A profile for this device. No sign-in required.'),
      findsOneWidget,
    );
  });
}
