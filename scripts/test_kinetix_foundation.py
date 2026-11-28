#!/usr/bin/env python3
"""Runnable repository checks; these do NOT replace Flutter/Gradle tests."""
import json
from pathlib import Path
import re
import unittest
import xml.etree.ElementTree as ET

import audit_kinetix_localization as audit

ROOT = Path(__file__).resolve().parents[1]


class KinetixFoundationTests(unittest.TestCase):
    def test_authoritative_english_resources_have_no_han_text(self):
        self.assertEqual(audit.audit(sorted(audit.ENGLISH_FILES)), [])

    def test_auditor_detects_literal_and_escaped_han(self):
        character = chr(0x4E2D)
        for source in [character, r'\u4E2D', r'\u{4e2d}', r'\U00004E2D']:
            self.assertRegex(audit.decoded_line(source), audit.HAN)
        self.assertIsNone(audit.HAN.search(audit.decoded_line('Kinetix AI')))
        self.assertEqual(audit.decoded_line(r'\UFFFFFFFF'), r'\UFFFFFFFF')

    def test_android_default_and_english_resources_match(self):
        def values(path):
            return {node.attrib['name']: node.text for node in ET.parse(ROOT / path).getroot().findall('string')}
        default = values('app/src/main/res/values/strings.xml')
        english = values('app/src/main/res/values-en/strings.xml')
        self.assertEqual(default, english)
        for key in ['app_name', 'omni_app_name', 'launcher_app_name']:
            self.assertEqual(default[key], 'Kinetix AI')
        self.assertIn('%s', default['update_version_too_old'])

    def test_arb_brand_keys_and_icu_parameters_stay_compatible(self):
        source = json.loads((ROOT / 'ui/lib/l10n/app_zh.arb').read_text())
        english = json.loads((ROOT / 'ui/lib/l10n/app_en.arb').read_text())
        self.assertEqual({key for key in source if not key.startswith('@')}, {key for key in english if not key.startswith('@')})
        for key in ['appName', 'brandName', 'brandNameEnglish']:
            self.assertEqual(english[key], 'Kinetix AI')
        for key, value in english.items():
            if key.startswith('@') or not isinstance(value, str):
                continue
            source_parameters = set(re.findall(r'\{([A-Za-z][A-Za-z0-9_]*)[,}]', source[key]))
            english_parameters = set(re.findall(r'\{([A-Za-z][A-Za-z0-9_]*)[,}]', value))
            self.assertEqual(source_parameters, english_parameters, key)

    def test_native_and_flutter_oled_and_accent_match(self):
        dart = (ROOT / 'ui/lib/theme/omni_theme_palette.dart').read_text().split('static const OmniThemePalette dark =', 1)[1]
        kotlin = (ROOT / 'ReTerminal/core/main/src/main/java/com/rk/terminal/ui/theme/Color.kt').read_text()
        for role, native_role in [('pageBackground', 'background'), ('surfacePrimary', 'surfaceContainerLow'), ('surfaceSecondary', 'surfaceContainer'), ('accentPrimary', 'primary')]:
            color = re.search(rf'{role}: Color\((0x[0-9A-F]+)\)', dart)[1]
            self.assertIn(f'md_theme_dark_{native_role} = Color({color})', kotlin)

    def test_model_library_uses_registered_route(self):
        route = '/home/model_library'
        self.assertIn(route, (ROOT / 'ui/lib/features/home/router_config.dart').read_text())
        self.assertIn(route, (ROOT / 'ui/lib/features/home/pages/settings/settings_page.dart').read_text())
        library = (ROOT / 'ui/lib/services/gguf_model_library.dart').read_text()
        self.assertIn('/kinetix/models', library)
        self.assertNotIn('MethodChannel(', library)


if __name__ == '__main__':
    unittest.main()
