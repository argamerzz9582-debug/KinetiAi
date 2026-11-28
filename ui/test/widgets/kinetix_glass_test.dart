import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/theme/app_theme.dart';
import 'package:ui/widgets/kinetix_glass.dart';

void main() {
  test('dark theme uses OLED canvas and accessible cyan controls', () {
    final theme = AppTheme.darkTheme;
    expect(theme.scaffoldBackgroundColor, KinetixColors.canvas);
    expect(theme.colorScheme.primary, KinetixColors.cyan);
    final foreground = theme.colorScheme.onPrimary.computeLuminance();
    final background = theme.colorScheme.primary.computeLuminance();
    final ratio = (background + 0.05) / (foreground + 0.05);
    expect(ratio, greaterThanOrEqualTo(7));
  });

  for (final width in [320.0, 1024.0]) {
    testWidgets('shared glass surfaces fit a $width logical-pixel viewport', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            appBar: const GlassAppBar(title: 'Kinetix AI'),
            body: const ListViewWithGlass(),
            bottomNavigationBar: const GlassComposer(
              child: Text('Write a message'),
            ),
          ),
        ),
      );
      expect(find.text('Kinetix AI'), findsOneWidget);
      expect(find.text('Write a message'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

class ListViewWithGlass extends StatelessWidget {
  const ListViewWithGlass({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: const [
      GlassContainer(child: Text('Private by design')),
      SizedBox(height: 16),
      GlassCard(child: Text('Model library')),
    ],
  );
}
