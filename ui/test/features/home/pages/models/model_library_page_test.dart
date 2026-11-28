import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/features/home/pages/models/model_library_page.dart';
import 'package:ui/services/gguf_model_library.dart';
import 'package:ui/theme/app_theme.dart';

void main() {
  testWidgets('renders storage failure with an actionable retry', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: ModelLibraryPage(
          openLibrary: () async {
            attempts++;
            throw const FileSystemException('storage unavailable');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Retry storage access'), 200);
    expect(find.text('Retry storage access'), findsOneWidget);
    await tester.tap(find.text('Retry storage access'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'empty library has honest capability notice and no fake load action',
    (tester) async {
      final directory = await Directory.systemTemp.createTemp(
        'kinetix-model-page-',
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await directory.delete(recursive: true);
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: ModelLibraryPage(
            openLibrary: () async => GgufModelLibrary(directory: directory),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'This revision has no native GGUF inference engine.',
        ),
        findsOneWidget,
      );
      expect(find.text('Load model'), findsNothing);
      expect(find.text('Import GGUF'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
