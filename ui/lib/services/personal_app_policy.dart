/// Installation identity and product boundaries, independent of native class
/// namespaces and private channel names. None of these constants are secrets.
abstract final class PersonalAppPolicy {
  static const applicationId = 'ai.kinetix.app';
  static const appName = 'Kinetix AI';
  static const upstreamServicesEnabled = false;

  static bool isUpstreamUrl(Uri uri) {
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'\.+$'), '');
    if (host == 'omnimind.com.cn' ||
        host.endsWith('.omnimind.com.cn') ||
        host == 'omnimind.ai' ||
        host.endsWith('.omnimind.ai') ||
        host == 'omnimind-ai.github.io' ||
        host == 'omni.1775885.xyz')
      return true;
    final path = uri.path.toLowerCase();
    return switch (host) {
      'github.com' || 'raw.githubusercontent.com' || 'codeload.github.com' =>
        path == '/omnimind-ai' || path.startsWith('/omnimind-ai/'),
      'api.github.com' =>
        path == '/repos/omnimind-ai' || path.startsWith('/repos/omnimind-ai/'),
      'cnb.cool' => path == '/o.a' || path.startsWith('/o.a/'),
      _ => false,
    };
  }

  static void requirePersonalEndpoint(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        isUpstreamUrl(uri)) {
      throw ArgumentError(
        'Choose a valid HTTPS endpoint that is not an upstream vendor service.',
      );
    }
  }
}
