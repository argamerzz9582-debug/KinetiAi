import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/features/my/pages/about/about_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const device = MethodChannel('device_info');
  const updater = MethodChannel('cn.com.omnimind.bot/app_update');

  tearDown(() {
    for (final channel in [device, updater]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    }
  });

  testWidgets(
    'About displays actual version and personal identity without updater calls',
    (tester) async {
      var updateCalls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            device,
            (call) async => call.method == 'getAppVersion'
                ? {'versionName': '1.2.3'}
                : null,
          );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(updater, (_) async {
            updateCalls++;
            return null;
          });
      await tester.pumpWidget(const MaterialApp(home: AboutPage()));
      await tester.pumpAndSettle();
      expect(find.text('Version 1.2.3'), findsOneWidget);
      expect(find.text('PERSONAL EDITION'), findsOneWidget);
      expect(updateCalls, 0);
      await tester.scrollUntilVisible(find.text('ai.kinetix.app'), 250);
      expect(find.text('ai.kinetix.app'), findsOneWidget);
      expect(find.text('Check for updates'), findsNothing);
    },
  );

  testWidgets('missing native metadata does not break About', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          device,
          (_) async => throw PlatformException(code: 'unavailable'),
        );
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));
    await tester.pumpAndSettle();
    expect(find.text('Version unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
