import 'package:flutter/material.dart';
import 'package:ui/services/personal_app_licenses.dart';
import 'package:flutter/services.dart';
import 'package:ui/core/router/go_router_manager.dart';
import 'package:ui/services/device_service.dart';
import 'package:ui/services/personal_app_policy.dart';
import 'package:ui/theme/theme_context.dart';
import 'package:ui/widgets/kinetix_glass.dart';
import 'package:ui/widgets/kinetix_mark.dart';
import 'package:ui/widgets/settings_ui.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});
  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = 'Version unavailable';

  @override
  void initState() {
    super.initState();
    registerPersonalAppLicenses();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await DeviceService.getAppVersion();
      if (!mounted) return;
      final version = info?['versionName']?.toString();
      setState(
        () => _version = version == null || version.isEmpty
            ? 'Version unavailable'
            : 'Version $version',
      );
    } catch (_) {
      // Device metadata is optional; the page remains usable without a bridge.
    }
  }

  Future<void> _copyIdentity() async {
    try {
      await Clipboard.setData(
        const ClipboardData(text: PersonalAppPolicy.applicationId),
      );
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Application ID copied')));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to access the clipboard. Try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omniPalette;
    return Scaffold(
      appBar: const GlassAppBar(title: 'About Kinetix AI'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 20),
              const Center(child: KinetixMark(size: 80)),
              const SizedBox(height: 20),
              Text(
                'Kinetix AI',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Intelligence in Motion',
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                _version,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 28),
              const GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PERSONAL EDITION',
                      style: TextStyle(
                        color: KinetixColors.cyan,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Your workspace, on your terms.',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'A separate installation with its own private storage. No upstream account, managed cloud assistant, usage reporting, or automatic update service is enabled.',
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Your configured AI providers, web tools, remote bridges, and requested downloads can still use the network. This is not a device-wide offline mode.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OmniSettingsGroup(
                title: 'Your application',
                children: [
                  OmniSettingsTile(
                    icon: Icons.fingerprint,
                    title: 'Application ID',
                    subtitle: PersonalAppPolicy.applicationId,
                    onTap: _copyIdentity,
                  ),
                  OmniSettingsTile(
                    icon: Icons.storage_outlined,
                    title: 'Storage & cleanup',
                    subtitle: 'Review files stored by this app',
                    onTap: () => GoRouterManager.push('/home/storage_usage'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.tune,
                    title: 'Your AI providers',
                    subtitle: 'Use your own endpoints and credentials',
                    onTap: () =>
                        GoRouterManager.push('/home/model_provider_setting'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              OmniSettingsGroup(
                title: 'Local diagnostics',
                children: [
                  OmniSettingsTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Request logs',
                    subtitle: 'Inspect provider requests on this device',
                    onTap: () => GoRouterManager.push('/my/about/request-logs'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.bug_report_outlined,
                    title: 'Runtime logs',
                    subtitle: 'Review and export logs yourself',
                    onTap: () => GoRouterManager.push('/my/about/runtime-logs'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.description_outlined,
                    title: 'Open-source licenses',
                    subtitle: 'Acknowledgements for the software this app uses',
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: PersonalAppPolicy.appName,
                      applicationVersion: _version,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Install updates manually from your own trusted builds. This app does not fetch or install upstream APKs.',
                style: TextStyle(color: palette.textSecondary),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
