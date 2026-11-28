#!/usr/bin/env python3
"""Repository invariants only; run Kotlin/Dart tests with their real SDKs too."""
import hashlib
import json
from pathlib import Path
import re
import unittest
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def source(path):
    return (ROOT / path).read_text()


class PersonalAppRepositoryTests(unittest.TestCase):
    def test_separate_installation_without_renaming_native_binding_namespace(self):
        gradle = source('app/build.gradle.kts')
        self.assertIn('applicationId = "ai.kinetix.app"', gradle)
        self.assertIn('namespace = "cn.com.omnimind.bot"', gradle)
        ns = '{http://schemas.android.com/apk/res/android}'
        app = ET.fromstring(source('app/src/main/AndroidManifest.xml')).find('application')
        self.assertEqual(app.get(ns + 'allowBackup'), 'false')
        for provider in app.findall('provider'):
            authority = provider.get(ns + 'authorities', '')
            if authority:
                self.assertIn('${applicationId}', authority)

    def test_inherited_build_properties_cannot_restore_vendor_services(self):
        gradle = source('app/build.gradle.kts')
        for name in ['omnibotImageBaseUrl', 'omnibotImageApiKey', 'omnibotCloudUrl', 'appUpdateWorkerUrl', 'resolvedOmnibotBaseUrl', 'resolvedOmnibotAiGatewayUrl', 'llmThuApiBase', 'llmThuApiKey']:
            self.assertIn(f'val {name} = ""', gradle)
        self.assertNotIn('"ENABLE_LLMTHU_BOOTSTRAP", "true"', gradle)
        self.assertIn('val preferPackagedOmniFlowRuntime = true', gradle)

    def test_native_http_builders_use_initial_redirect_and_dns_guards(self):
        checked = 0
        for root in ['app/src/main/java', 'baselib/src/main/java', 'assists/src/main/java']:
            for path in (ROOT / root).rglob('*.kt'):
                text = path.read_text()
                self.assertNotIn('OkHttpClient()', text, str(path))
                for match in re.finditer(r'OkHttpClient\.Builder\(\)', text):
                    chain = text[match.end():match.end() + 500]
                    for required in ['PersonalAppPolicy.dns', '.addInterceptor(', '.addNetworkInterceptor(']:
                        self.assertIn(required, chain, str(path))
                    checked += 1
        self.assertGreaterEqual(checked, 24)

    def test_upstream_agent_retired_without_reassigning_conversations(self):
        agents = json.loads(source('app/src/main/assets/acp/agents.json'))
        self.assertIn('na-cloud', agents['retiredAgentIds'])
        self.assertNotIn('na-cloud', [a['id'] for a in agents['agents']])
        startup = source('app/src/main/java/cn/com/omnimind/bot/App.kt')
        self.assertNotIn('NaMessageService.initialize(', startup)
        self.assertIn('NaMessageService.stopReception(this)', startup)

    def test_packaged_runtime_catalog_has_a_valid_offline_source(self):
        catalog = json.loads(source('plugins/catalog.v1.json'))
        for plugin in catalog['plugins']:
            runtime = plugin.get('runtimeSkill')
            if not runtime:
                continue
            self.assertNotIn('componentArchiveUrl', runtime)
            self.assertNotIn('componentArchiveSha256', runtime)
            if 'packagedAssetPath' in runtime:
                self.assertTrue((ROOT / 'plugins' / runtime['packagedAssetPath']).is_dir())
                continue
            path = ROOT / 'artifacts' / Path(runtime['packagedArchivePath']).name
            self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), runtime['packagedArchiveSha256'])
            self.assertTrue(zipfile.is_zipfile(path))

    def test_startup_and_personal_surfaces_do_not_depend_on_vendor_account(self):
        self.assertNotIn('StartupAccountPrompt(', source('ui/lib/app_bootstrap.dart'))
        for path in ['ui/lib/features/my/pages/my/my_page.dart', 'ui/lib/features/my/pages/about/about_page.dart']:
            text = source(path)
            for forbidden in ['account_service.dart', 'app_update_service.dart', 'https://omnimind', 'https://github.com/omnimind-ai']:
                self.assertNotIn(forbidden, text)
        compatibility = source('ui/lib/widgets/startup_account_prompt.dart')
        self.assertNotIn('invokeMethod', compatibility)
        self.assertNotIn('_checkAccount', compatibility)

    def test_legacy_localization_catalogs_now_contain_english(self):
        english = json.loads(source('ui/lib/l10n/app_en.arb'))
        english.pop('@@locale', None)
        for locale in ['zh', 'pt']:
            legacy = json.loads(source(f'ui/lib/l10n/app_{locale}.arb'))
            legacy.pop('@@locale', None)
            self.assertEqual(english, legacy)

    def test_required_provenance_is_preserved_exactly(self):
        for original, packaged in [
            ('LICENSE', 'upstream-LICENSE.txt'),
            ('docs/third-party/flclash-LICENSE.txt', 'flclash-LICENSE.txt'),
            ('docs/third-party/pi-model-catalog-LICENSE.txt', 'pi-model-catalog-LICENSE.txt'),
        ]:
            self.assertEqual((ROOT / original).read_bytes(), (ROOT / 'ui/assets/legal' / packaged).read_bytes())
        self.assertIn('assets/legal/', source('ui/pubspec.yaml'))
        self.assertIn('registerPersonalAppLicenses();', source('ui/lib/features/my/pages/about/about_page.dart'))


if __name__ == '__main__':
    unittest.main()
