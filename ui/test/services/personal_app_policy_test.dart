import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/services/app_update_service.dart';
import 'package:ui/services/personal_app_policy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('personal identity and service boundary are fixed', () {
    expect(PersonalAppPolicy.applicationId, 'ai.kinetix.app');
    expect(PersonalAppPolicy.upstreamServicesEnabled, isFalse);
  });

  test('vendor services and distribution paths are rejected', () {
    for (final url in [
      'https://omnibot.omnimind.com.cn/api/feedback',
      'https://OMNIMIND.AI./v1',
      'https://github.com/omnimind-ai/OmniBot/releases',
      'https://github.com./omnimind-ai/OmniBot',
      'https://api.github.com/repos/omnimind-ai/OmniBot/releases',
      'https://raw.githubusercontent.com/omnimind-ai/OmniBot/main/file',
      'https://codeload.github.com/omnimind-ai/OmniBot/zip/main',
      'https://cnb.cool/o.a/OmniBotSkills',
      'https://omnimind-ai.github.io/',
      'https://omni.1775885.xyz/',
    ]) {
      expect(
        PersonalAppPolicy.isUpstreamUrl(Uri.parse(url)),
        isTrue,
        reason: url,
      );
      expect(
        () => PersonalAppPolicy.requirePersonalEndpoint(url),
        throwsArgumentError,
      );
    }
  });

  test(
    'independent HTTPS providers are allowed without confusing lookalikes',
    () {
      for (final url in [
        'https://api.openai.com/v1',
        'https://huggingface.co/user/model/resolve/main/model.gguf',
        'https://github.com/argamerzz9582-debug/KinetiAi/releases',
        'https://omnimind.ai.example.org/v1',
      ]) {
        expect(
          () => PersonalAppPolicy.requirePersonalEndpoint(url),
          returnsNormally,
        );
      }
      for (final url in [
        'garbage',
        'http://example.org/',
        'https://user:secret@example.org',
      ]) {
        expect(
          () => PersonalAppPolicy.requirePersonalEndpoint(url),
          throwsArgumentError,
        );
      }
    },
  );

  test(
    'updater never invokes native checks, beta enrollment or installation',
    () async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('cn.com.omnimind.bot/app_update');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            throw StateError('No updater channel calls should occur');
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      await AppUpdateService.initialize();
      expect(await AppUpdateService.checkNow(), isNull);
      expect(await AppUpdateService.refreshIfNeeded(), isNull);
      expect(await AppUpdateService.refreshCachedStatus(), isNull);
      expect(await AppUpdateService.setBetaOptIn(true), isFalse);
      final result = await AppUpdateService.installLatestApk();
      expect(result.success, isFalse);
      expect(result.status, 'disabled');
      expect(AppUpdateService.shouldShowBanner(null), isFalse);
      expect(calls, isEmpty);
    },
  );
}
