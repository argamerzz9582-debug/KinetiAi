import 'package:ui/services/device_service.dart';

class PermissionGuideStep {
  final String title;
  final String description;
  final String? imageAssetPath;

  const PermissionGuideStep({
    required this.title,
    required this.description,
    this.imageAssetPath,
  });
}

class PermissionGuideBrandInfo {
  final String id;
  final String name;
  final String osLabel;
  final List<String> aliases;

  const PermissionGuideBrandInfo({
    required this.id,
    required this.name,
    required this.osLabel,
    required this.aliases,
  });
}

class PermissionGuideTopicInfo {
  final String id;
  final String title;
  final String subtitle;
  final String iconPath;
  final String openMethod;
  final Set<String>? supportedBrands;
  final Map<String, List<PermissionGuideStep>> brandSteps;

  const PermissionGuideTopicInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.openMethod,
    required this.brandSteps,
    this.supportedBrands,
  });

  bool supportsBrand(String brandId) {
    return supportedBrands == null || supportedBrands!.contains(brandId);
  }

  List<PermissionGuideStep> stepsFor(String brandId) {
    return brandSteps[brandId] ?? brandSteps['other'] ?? const [];
  }
}

class PermissionGuideRepository {
  PermissionGuideRepository._();

  static const List<PermissionGuideBrandInfo> brands = [
    PermissionGuideBrandInfo(
      id: 'huawei',
      name: 'Huawei',
      osLabel: 'HarmonyOS 4.0',
      aliases: ['huawei'],
    ),
    PermissionGuideBrandInfo(
      id: 'honor',
      name: 'Honor',
      osLabel: 'MagicOS 8.0',
      aliases: ['honor', 'honour'],
    ),
    PermissionGuideBrandInfo(
      id: 'xiaomi',
      name: 'Xiaomi',
      osLabel: 'HyperOS 2.0',
      aliases: ['xiaomi', 'redmi'],
    ),
    PermissionGuideBrandInfo(
      id: 'oppo',
      name: 'OPPO / OnePlus / realme',
      osLabel: 'ColorOS 16',
      aliases: ['oppo', 'oneplus', 'realme'],
    ),
    PermissionGuideBrandInfo(
      id: 'vivo',
      name: 'vivo / iQOO',
      osLabel: 'OriginOS 4',
      aliases: ['vivo', 'iqoo'],
    ),
    PermissionGuideBrandInfo(
      id: 'meizu',
      name: 'Meizu',
      osLabel: 'Flyme 10',
      aliases: ['meizu', '魅族'],
    ),
    PermissionGuideBrandInfo(
      id: 'other',
      name: 'Other brands',
      osLabel: 'Android',
      aliases: [],
    ),
  ];

  static const List<PermissionGuideTopicInfo> _topics = [
    PermissionGuideTopicInfo(
      id: 'overlay',
      title: 'Overlay Permission',
      subtitle: 'Allow Kinetix AI to appear over other apps for quick access.',
      iconPath: 'assets/welcome/permission_overlay.svg',
      openMethod: 'openOverlaySettings',
      brandSteps: {
        'oppo': [
          PermissionGuideStep(
            title: 'Open the overlay permission settings',
            description:
                'Tap this permission in Kinetix AI to open the corresponding Android settings.',
          ),
          PermissionGuideStep(
            title: 'Select Kinetix AI',
            description: 'Find Kinetix AI in the Display over other apps list.',
          ),
          PermissionGuideStep(
            title: 'Enable Display over other apps',
            description:
                'This allows the floating assistant to appear above other apps.',
          ),
        ],
        'huawei': [
          PermissionGuideStep(
            title: 'Open the overlay permission settings',
            description:
                'Tap this permission in Kinetix AI to open the corresponding Android settings.',
          ),
          PermissionGuideStep(
            title: 'Find Kinetix AI',
            description:
                'Find Kinetix AI in the floating-window manager and allow access.',
          ),
        ],
        'honor': [
          PermissionGuideStep(
            title: 'Open the overlay permission settings',
            description:
                'Tap this permission in Kinetix AI to open Android settings.',
          ),
          PermissionGuideStep(
            title: 'Allow overlay access',
            description: 'Find Kinetix AI and enable floating windows.',
          ),
        ],
        'xiaomi': [
          PermissionGuideStep(
            title: 'Open the overlay permission settings',
            description:
                'Tap this permission in Kinetix AI to open Android settings.',
          ),
          PermissionGuideStep(
            title: 'Allow overlay access',
            description: 'Find Kinetix AI and enable Show floating windows.',
          ),
        ],
        'vivo': [
          PermissionGuideStep(
            title: 'Open the overlay permission settings',
            description:
                'Tap this permission in Kinetix AI to open Android settings.',
          ),
          PermissionGuideStep(
            title: 'Allow display over other apps',
            description: 'Find Kinetix AI and allow overlay access.',
          ),
        ],
        'other': [
          PermissionGuideStep(
            title: 'Open Android settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Open app management',
            description: 'Look for Apps or App management.',
          ),
          PermissionGuideStep(
            title: 'Allow overlay access',
            description:
                'Select Kinetix AI, then allow Floating windows or Display over other apps.',
          ),
        ],
      },
    ),
    PermissionGuideTopicInfo(
      id: 'battery',
      title: 'Background activity & battery optimization',
      subtitle:
          'Review power restrictions if background tasks stop unexpectedly. Allowing background activity can increase battery use.',
      iconPath: 'assets/welcome/permission_battery.svg',
      openMethod: 'openBatteryOptimizationSettings',
      supportedBrands: {'oppo', 'xiaomi', 'vivo', 'meizu', 'other'},
      brandSteps: {
        'oppo': [
          PermissionGuideStep(
            title: 'Open Settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Open Battery settings',
            description: 'Find and tap Battery in Android settings.',
          ),
          PermissionGuideStep(
            title: 'Open More battery settings',
            description: 'Scroll to More battery settings.',
          ),
          PermissionGuideStep(
            title: 'Open app battery optimization',
            description: 'Open Optimize battery use to see the app list.',
          ),
          PermissionGuideStep(
            title: 'Set Kinetix AI to Not optimized',
            description:
                'Select Kinetix AI and choose Not optimized to reduce background restrictions.',
          ),
        ],
        'xiaomi': [
          PermissionGuideStep(
            title: 'Open Settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Open app settings',
            description: 'Tap App settings, then Manage apps.',
          ),
          PermissionGuideStep(
            title: 'Find Kinetix AI',
            description: 'Find and select Kinetix AI in the app list.',
          ),
          PermissionGuideStep(
            title: 'Review Battery saver',
            description:
                'Tap Battery saver and choose No restrictions if background access is needed.',
          ),
        ],
        'vivo': [
          PermissionGuideStep(
            title: 'Open Settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Open Battery settings',
            description:
                'Tap Battery, then Background power consumption management.',
          ),
          PermissionGuideStep(
            title: 'Allow background power use for Kinetix AI',
            description:
                'Find Kinetix AI and allow background activity. This may increase battery use.',
          ),
        ],
        'other': [
          PermissionGuideStep(
            title: 'Open Android settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Find battery or power management',
            description:
                'Look for Battery, Power management, or Background activity.',
          ),
          PermissionGuideStep(
            title: 'Allow background running',
            description:
                'Find Kinetix AI and allow background activity or remove optimization. Review autostart permissions too.',
          ),
        ],
      },
    ),
    PermissionGuideTopicInfo(
      id: 'appLaunch',
      title: 'App launch management',
      subtitle:
          'Huawei and Honor devices may also restrict app launches. Review these settings if background tasks are interrupted.',
      iconPath: 'assets/welcome/permission_autostart.svg',
      openMethod: 'openAutoStartSettings',
      supportedBrands: {'huawei', 'honor'},
      brandSteps: {
        'huawei': [
          PermissionGuideStep(
            title: 'Open Settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Search for App launch management',
            description:
                'Search for App launch management or look under Apps & services.',
          ),
          PermissionGuideStep(
            title: 'Manage Kinetix AI manually',
            description:
                'Disable automatic management, then allow autostart, secondary launch, and background activity as needed.',
          ),
        ],
        'honor': [
          PermissionGuideStep(
            title: 'Open Settings',
            description: 'Open the Settings app on your phone.',
          ),
          PermissionGuideStep(
            title: 'Search for App launch management',
            description:
                'Search for App launch management in Android settings.',
          ),
          PermissionGuideStep(
            title: 'Review manual launch permissions',
            description:
                'Select Kinetix AI, disable automatic management, and allow the background activity required by your tasks.',
          ),
        ],
      },
    ),
  ];

  static PermissionGuideBrandInfo brandInfo(String brandId) {
    final normalized = normalizeBrandId(brandId);
    for (final brand in brands) {
      if (brand.id == normalized) {
        return brand;
      }
    }
    return brands.last;
  }

  static List<PermissionGuideBrandInfo> selectableBrands() {
    return brands;
  }

  static String normalizeBrandId(String? rawBrand) {
    final raw = (rawBrand ?? '').trim().toLowerCase();
    if (raw.isEmpty) {
      return 'other';
    }

    for (final brand in brands) {
      if (brand.id == raw) {
        return brand.id;
      }
      for (final alias in brand.aliases) {
        if (raw.contains(alias)) {
          return brand.id;
        }
      }
    }
    return 'other';
  }

  static String normalizeDeviceBrand(Map<String, dynamic>? deviceInfo) {
    if (deviceInfo == null) {
      return 'other';
    }
    final joined = [
      deviceInfo['manufacturer'],
      deviceInfo['brand'],
      deviceInfo['model'],
    ].whereType<String>().join(' ').toLowerCase();
    return normalizeBrandId(joined);
  }

  static Future<String> detectCurrentBrand() async {
    try {
      final info = await DeviceService.getDeviceInfo();
      return normalizeDeviceBrand(info);
    } catch (_) {
      return 'other';
    }
  }

  static List<PermissionGuideTopicInfo> topicsForBrand(String brandId) {
    final normalized = normalizeBrandId(brandId);
    final topics = <PermissionGuideTopicInfo>[];
    for (final topic in _topics) {
      if (topic.supportsBrand(normalized)) {
        topics.add(topic);
      }
    }
    return topics;
  }

  static PermissionGuideTopicInfo? topicById(String topicId) {
    for (final topic in _topics) {
      if (topic.id == topicId) {
        return topic;
      }
    }
    return null;
  }
}
