import 'package:flutter/material.dart';
import 'package:ui/core/router/go_router_manager.dart';
import 'package:ui/services/storage_service.dart';
import 'package:ui/theme/theme_context.dart';
import 'package:ui/widgets/kinetix_glass.dart';
import 'package:ui/widgets/kinetix_mark.dart';
import 'package:ui/widgets/settings_ui.dart';

/// A device-local profile, not an identity on an upstream account service.
class MyPage extends StatefulWidget {
  const MyPage({super.key});
  @override
  State<MyPage> createState() => MyPageState();
}

class MyPageState extends State<MyPage> {
  String get _name =>
      StorageService.getString('nickname', defaultValue: '')!.trim();
  bool _saving = false;
  String? _error;

  Future<void> _editProfile() async {
    await GoRouterManager.pushForResult<Object?>('/home/edit_profile');
    if (mounted) setState(() {});
  }

  Future<void> _setHaptics(bool enabled) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await StorageService.setBool('app_vibrate', enabled);
      if (!saved) throw StateError('Preferences could not be saved.');
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Unable to save this preference. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omniPalette;
    final name = _name.isEmpty ? 'Your personal workspace' : _name;
    return Scaffold(
      appBar: const GlassAppBar(title: 'Your workspace'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const KinetixMark(size: 52),
                    const SizedBox(height: 20),
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A profile for this device. No sign-in required.',
                      style: TextStyle(color: palette.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _editProfile,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit local profile'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OmniSettingsGroup(
                title: 'Make it yours',
                children: [
                  OmniSettingsTile(
                    icon: Icons.palette_outlined,
                    title: 'Appearance',
                    subtitle: 'OLED dark, glass quality, and chat readability',
                    onTap: () =>
                        GoRouterManager.push('/home/background_setting'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.vibration,
                    title: 'Haptic feedback',
                    subtitle: 'Device feedback while tasks run',
                    trailing: OmniSettingsSwitch(
                      value: StorageService.getBool(
                        'app_vibrate',
                        defaultValue: true,
                      )!,
                      enabled: !_saving,
                      onToggle: _setHaptics,
                    ),
                  ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              OmniSettingsGroup(
                title: 'Models & data',
                children: [
                  OmniSettingsTile(
                    icon: Icons.tune,
                    title: 'Your AI providers',
                    subtitle: 'Choose your own endpoints and models',
                    onTap: () =>
                        GoRouterManager.push('/home/model_provider_setting'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.memory_outlined,
                    title: 'Model library',
                    subtitle: 'Manage GGUF files on this device',
                    onTap: () => GoRouterManager.push('/home/model_library'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.storage_outlined,
                    title: 'Storage & cleanup',
                    subtitle: 'Review what this app stores',
                    onTap: () => GoRouterManager.push('/home/storage_usage'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              OmniSettingsGroup(
                title: 'Personal edition',
                children: [
                  OmniSettingsTile(
                    icon: Icons.info_outline,
                    title: 'About Kinetix AI',
                    subtitle: 'App identity, privacy boundaries, and licenses',
                    onTap: () => GoRouterManager.push('/my/about'),
                  ),
                  OmniSettingsTile(
                    icon: Icons.bug_report_outlined,
                    title: 'Local diagnostics',
                    subtitle:
                        'Inspect logs without sending feedback to a server',
                    onTap: () => GoRouterManager.push('/my/about/runtime-logs'),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Your configured providers and tools may use the network. Chats and settings are separate from other installations.',
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
