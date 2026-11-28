# Personal edition — validation record

Date: 2026-11-28. This record describes source-level checks, not a signed release or device certification.

## Passed in this environment

| Check | Result |
| --- | --- |
| `python3 scripts/test_kinetix_foundation.py` | 6/6 repository tests passed |
| `python3 scripts/test_kinetix_personal_app.py` | 8/8 repository tests passed |
| `python3 scripts/audit_kinetix_localization.py --scope english --strict` | 0 findings in its explicitly listed English-resource/new-feature scope |
| `git diff --check` | No whitespace errors |
| Changed/new Dart grammar parse | 182 files; no syntax findings |
| Changed/new Kotlin grammar parse | 84 files; no newly failing files compared with HEAD; 6 files already exceed the parser's supported syntax |
| Changed XML parse | 5 text XML files; all parsed |
| Dart formatting | 179 non-generated changed/new Dart files formatted using `@wasm-fmt/dart_fmt` 0.4.0 |
| Required packaged runtime archive | Checked-in ZIP exists and matches its catalog SHA-256 |
| Bundled provenance | Upstream, FlClash, and Pi notices match the original files byte-for-byte |

The repository tests enforce the separate installation ID and unchanged binding namespace, backup setting, disabled inherited vendor configuration, guarded native HTTP builders, retired managed-cloud catalog entry, packaged runtime sources, removal of account startup dependencies, English legacy locale catalogs, and preserved legal notices. These static assertions are regression tripwires, not behavioral mobile/network tests.

Six existing Kotlin grammar limitations occur in `NaCloudRuntime.kt`, `MemoryToolHandler.kt`, `SkillsToolHandler.kt`, `SystemToolHandler.kt`, `RemoteMcpClient.kt`, and `NaMessageService.kt`. Their HEAD versions also fail this parser. A baseline comparison does not establish compiler correctness inside those files.

## Still failing the full product acceptance criteria

The full runtime Han inventory is **6,639 lines across 446 files**, down from the earlier 11,036 lines / 507 files. This includes comments, legacy dictionaries and input matching, remaining native/UI strings, bundled scripts and HTML, and deliberately unmodified legal notices. This is not a count of visible screens. The application is **not yet proven Chinese-free**. The narrow English-resource audit passing must not be presented as full translation completion.

Native HTTP guards plus disabled default integrations are not a network-isolation certification. A browser, user command, subprocess, remote bridge, or explicitly configured provider can use other transports. Perform cold-start, account/deep-link, scheduled-work, redirect, and packet-capture testing before claiming comprehensive unlinking.

## Added/updated behavioral tests — not executed here

- `ui/test/services/personal_app_policy_test.dart`: vendor URL policy, personal endpoints, updater channel non-invocation.
- `ui/test/widgets/startup_account_prompt_test.dart`: no account/policy callbacks at startup or route changes.
- `ui/test/features/my/pages/account/account_page_test.dart`: local workspace/compatibility sheet, no account channel calls or fabricated authentication.
- `ui/test/features/my/pages/about/about_page_test.dart`: actual device version, unavailable metadata, app identity, no updater calls.
- `baselib/src/test/java/cn/com/omnimind/baselib/privacy/PersonalAppPolicyTest.kt`: host/repository path matching, allowed providers, DNS rejection, identity.
- Privileged-action host/force-stop expectations updated to `ai.kinetix.app`.

Flutter/Dart/JDK/Android SDK and an emulator/device are unavailable. `flutter analyze`, `flutter test`, Gradle compilation/tests, APK signing, installation, network capture, native/FFI execution, and performance measurements were **not run**. Older tests outside the updated suites may still assume upstream account/update behavior or Chinese text and need contextual migration.

## Device verification checklist

1. Build with the declared toolchain; fix all analyzer/compiler errors before installing.
2. Install beside upstream, inspect package `ai.kinetix.app`, and confirm private storage is separate and backup is disabled.
3. Launch without credentials: no sign-in/update dialog, vendor connection, or scheduled vendor update work. Capture network traffic; exercise deep links and resume too.
4. Configure a personal provider, chat/stream/cancel, inspect local logs, and verify secrets are not exposed in exports.
5. Edit name/avatar, toggle haptics, restart, and verify persistence and save-failure handling.
6. Exercise model import/download/cancel/resume/delete/storage-full paths on Android.
7. Verify packaged automation components install from the local source without requesting removed upstream archives.
8. Walk all UI/native error paths, remaining assets and tools for untranslated/product-facing upstream copy.
9. Open licenses and confirm original notices and dependency licenses are readable.

The larger requested llama.cpp inference/modes/fallback, speech, RAG/vision, and performance requirements remain outside this delivered increment; see the implementation notes for the full gap list.
