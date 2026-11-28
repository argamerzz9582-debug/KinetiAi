# Kinetix AI — mobile implementation and build notes

**Intelligence in Motion — Offline & On-Demand**

## Release status

This branch is an **incremental mobile upgrade, not a production-ready implementation of the complete Kinetix specification**. In particular, it does not restore a native inference engine, establish a strict offline chat policy, or remove all Chinese source text. No model generation, telemetry, progress, or benchmark values are simulated.

The supplied checkout is a native Kotlin Android host with an embedded Flutter module and a separate React LAN client. It is not a standalone Flutter + llama.cpp starter. The active local-model engine was previously removed. `LegacyLocalModelDataCleanup` still removes retired provider settings and engine directories at startup. New model files therefore live in a separate `kinetix/models` directory.

## Implemented in this change

### Brand, language, and appearance

- Android launcher labels, shared Flutter brand/catalog strings, chat headers/loading labels, onboarding permission copy, and English legacy-localizer brand translations use **Kinetix AI**.
- A cyan/violet vector K mark replaces the active adaptive launcher foreground and static splash art. Android 12+ splash themes point at the new static mark, not the retired mascot animations.
- Flutter's dark palette and the embedded Compose terminal share an OLED `#05060A` canvas, blue-black surfaces, and cyan `#38BDF8` primary accent.
- Fresh installations default to dark mode in both Flutter and native startup. Explicit saved light/system choices remain supported.
- Android and Flutter resolve the application UI/prompt locale to English even when an old Chinese/Portuguese preference is stored. Legacy preference values/types are retained for binding compatibility. The appearance page accurately shows English rather than offering nonfunctional language choices.
- The English ARB file is now the localization generation template; the fallback `BuildContext.l10n` is English. Default Android application and permission resources are English.
- Reusable `GlassContainer`, `GlassCard`, `GlassAppBar`, and `GlassComposer` are in `ui/lib/widgets/kinetix_glass.dart`. `GlassCard` uses the existing glass implementation. Existing shared regular dark glass is now tinted `rgba(18,22,34,0.58)` with a 24px blur. The bounded fallback container disables blur when glass/motion is disabled and uses an opaque surface for contrast.
- Existing chat streaming batching, row notification ownership, markdown rendering, ACP reducer, and navigation motion are preserved. A 60/120 FPS performance certification has **not** been performed.

### On-device GGUF file library

Open **Settings → Models & Memory → Model library**, route `/home/model_library`.

Working operations implemented in the Flutter service and wired to the page:

1. Pick a local `.gguf` file without reading it into a large byte array, then stream-copy it into private storage.
2. Enumerate stored model files and show actual file sizes.
3. Confirm and delete an installed file.
4. Start a public HTTPS Hugging Face `/resolve/` download explicitly. The service makes no startup requests.
5. Show actual received bytes, total bytes when supplied, and measured transfer speed. Unknown-length responses use indeterminate progress rather than fabricated percentages. Notifications are throttled to 100ms.
6. Cancel transfers. Download partials remain on disk for retry; interrupted imports are removed. Leaving the page cancels an active transfer.
7. Resume only when the source URL and a strong ETag are available. Send Range/If-Range, validate Content-Range and entity identity, and safely restart when a server ignores the range.
8. Handle expired ranges, authentication failures, interrupted connections, bad headers, storage failures, and duplicate filenames with actionable errors. HTTPS-to-HTTP redirects and credential-bearing source URLs are rejected.
9. Validate received length and GGUF v2/v3 magic/version, then atomically rename a completed file. Incomplete files never appear as installed.
10. Confirm and clear incomplete downloads without deleting installed models.

The 16 GiB per-model cap is a storage safety limit, **not a RAM compatibility recommendation**. A valid GGUF header is not full tensor/metadata validation or SHA-256 authenticity verification. This change does not provide SHA-256 verification, a curated remote catalog, background OS download service, native load/unload, or inference controls. The page states that no local engine is present and does not expose a fake load button.

The downloader is a file/network service, not another chat controller or Agent lifecycle.

## Compatibility decisions

The Android application ID is now **`ai.kinetix.app`**. Flutter module IDs are `ai.kinetix.flutter` and `ai.kinetix.flutterModule`. This is a separate installation/private-storage sandbox, not an in-place upstream update. Upstream Room/MMKV/preferences/credentials/model files are not automatically imported. Android backup is disabled. Use your own trusted signing configuration; no upstream signing identity is implied.

Kotlin namespaces, class names, MethodChannel names, database schemas, provider IDs, and plugin/protocol IDs are retained to keep native bindings and ACP ownership intact. Host-package privilege protection now recognizes the new application ID, including its force-stop command guard.

Existing provider credentials remain owned by `ModelProviderSecretStore` and its encrypted storage. The model file service takes no provider API key. Hugging Face tokens/gated models are not supported; arbitrary query parameters are rejected so credentials are not written into resume metadata.

### Upstream service separation

- Inherited vendor Gradle/environment URL and credential overrides cannot reactivate account, managed-cloud, updater, image-service defaults, or bundled provider bootstrap.
- Native account initialization deliberately leaves the vendor repository unconfigured; existing BYOK resolution remains available. No fake authenticated identity is substituted.
- Startup no longer checks an account or minimum-version policy. Old account links lead to local workspace/provider settings. Embedded legacy auth surfaces explain the personal-provider setup rather than collect passwords.
- Na is retired using the existing catalog migration, not reassigned to another conversation owner. Reception stops at startup and its runtime refuses new connections.
- Periodic updater scheduling, silent/manual checks, cached update banners, and both native/Dart APK-install entry points are disabled. Legacy scheduled update work is cancelled. Updater device-stat reporting is no longer reached through these paths.
- Vendor feedback and model-catalog endpoints have no defaults. Optional self-hosted HTTPS feedback/catalog endpoints must use `KINETIX_FEEDBACK_API_URL` / `KINETIX_MODELS_CATALOG_URL`; known upstream endpoints are rejected. No feedback upload UI is exposed in the personal build.
- Remote plugin catalog refresh/overlay and official skills synchronization are disabled. Required runtime plugins use checked-in packaged sources; removed remote URLs and their paired checksums cannot invalidate runtime-spec validation. Packaged archives are checksum-checked by repository tests.
- Every currently detected native OkHttp builder in app/baselib/assists has an initial-URL interceptor, redirect/network interceptor, and vendor-host DNS guard. Tests cover the fixed identity, known hosts/repository paths, trailing-dot/case handling, and independent provider URLs.

**Boundary:** this is not an OS firewall, strict Offline Only chat policy, or a network-capture certification. Dart provider integrations, webviews, user terminal commands, third-party scripts, explicitly requested downloads, LAN bridges, and chosen providers can access the network. No claim is made that every indirect transport or subprocess has been sandboxed. Source-only checks cannot establish that no packet reaches a vendor; perform a cold-start/network capture and native integration tests before shipping.

### Personal workspace and About

The old account/quota landing screen is replaced by a responsive device-local workspace: editable display name/avatar, persisted haptic preferences with save errors, model-provider configuration, GGUF library, storage, and local logs. About exposes actual device-reported version (or an honest unavailable state), copyable app identity, privacy boundaries, local diagnostics, and licenses. It has no upstream documentation/update/beta/distribution actions.

Fallback raster launcher assets and the default assistant avatar now use the cyan/violet K mark. Permission guidance is English text rather than bundled Chinese settings screenshots. Original licensing notices are bundled verbatim and registered with Flutter's license registry; original-language legal content is intentionally preserved rather than rewritten as product copy.

## What already existed (not newly implemented or re-certified)

| Capability | Existing owner |
| --- | --- |
| Provider configuration and encrypted credentials | `ui/lib/services/model_provider_config_service.dart`, `baselib/.../llm/ModelProviderConfigStore.kt`, `ModelProviderSecretStore.kt` |
| OpenAI-compatible HTTP and streaming adapters | `assists/.../controller/http/HttpController.kt`, `OpenAiResponsesSseBody.kt` |
| ACP session/turn/item projection | `ui/lib/services/agent_event_reducer.dart`, `chat_conversation_runtime_coordinator.dart` |
| Thread management and persistence | `ui/lib/services/conversation_service.dart`, `conversation_history_service.dart` |
| Reasoning cards and streamed message rendering | Chat runtime thinking support, `ui/lib/widgets/streaming_text.dart` |
| Voice playback and text sanitization | `voice_playback_coordinator.dart`, `scene_voice_text_processing.dart`, native `bot/voice/` services |
| Workspace memory/retrieval | `workspace_memory_service.dart` and its native counterparts |

These are integration starting points, not evidence that every new product requirement is already satisfied. Existing speech services are not a newly implemented on-device Whisper or platform STT pipeline.

## Localization audit and remaining debt

```sh
# Authoritative English resources and new feature files (must pass)
python3 scripts/audit_kinetix_localization.py --scope english --strict

# Whole runtime source/assets inventory (includes comments and legacy catalogs)
python3 scripts/audit_kinetix_localization.py --scope runtime
mkdir -p reports
python3 scripts/audit_kinetix_localization.py --scope runtime --strict --json > reports/localization.json

# Broader repository inventory, including docs and tooling
python3 scripts/audit_kinetix_localization.py --scope repository --json
```

The `reports/` directory is ignored by Git. The full strict audit is expected to exit nonzero while findings remain.

The earlier foundation inventory reported **11,036 lines containing Han characters across 507 files**. This pass translated roughly 2,400 literal occurrences, synchronized legacy ARB/generated locale catalogs with English, translated permission instructions, and removed obsolete account UI. Run the audit above for the current exact count (also recorded in `docs/kinetix-personal-validation.md`). These include hardcoded UI, native tools, legacy catalogs, comments, sample text, and terminal resources. English defaults do **not** prove there are no Chinese screens or error paths. The complete zero-Chinese requirement is unfulfilled.

The audit checks both literal Han characters and `\\u`/`\\U` escaped literals. It does not silently exempt old files. Han text can also be Japanese, protocol fixtures, user examples, punctuation handling, or attribution; each finding needs contextual review. Do not corrupt user input, remove Unicode support, translate persisted protocol keys, or erase attribution just to make a scan pass.

## Toolchain and build

The repository currently declares:

- Flutter `>=3.50.1`, Dart `^3.13.0` in `ui/pubspec.yaml`.
- JDK 17 and Android SDK/target 37, plus the Android native toolchain declared in Gradle.
- Existing pub dependencies are reused; this change adds no Flutter packages or Android permissions.

From a configured development machine:

```sh
cd ui
flutter --version
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-warnings --no-fatal-infos
flutter test test/services/gguf_model_library_test.dart
flutter test test/widgets/kinetix_glass_test.dart
flutter test test/features/home/pages/models/model_library_page_test.dart
flutter test test/l10n/legacy_text_localizer_test.dart test/theme/theme_mode_test.dart
flutter test
cd ..
./gradlew --no-daemon :app:testDevelopStandardDebugUnitTest
./gradlew --no-daemon :app:assembleDevelopStandardDebug -Ptarget=lib/main_standard.dart
```

Use the existing Android host rather than assuming the Flutter module contains a standalone iOS application. Do not lower SDK or package versions just to bypass toolchain installation errors.

### Validation actually performed in this sandbox

- `python3 scripts/test_kinetix_foundation.py`: **6 checks passed** (English audit, escaped-character detection, Android resource parity/brand names, ARB keys/parameters, native/Flutter token parity, route registration).
- Strict scoped English audit: **passed**.
- Changed Dart/Kotlin files were parsed with Tree-sitter: **no syntax errors found**. This is not Dart analysis, Kotlin compilation, or type checking.
- New Dart source/test files were formatted using the `dart_style` WASM port (`@wasm-fmt/dart_fmt` 0.4.0); SDK formatter compatibility is still unverified.
- Changed Android XML files: **parsed successfully**.
- `git diff --check`: **passed**.
- Added Flutter service tests cover import/delete, duplicate/corrupt files, safe URLs, streaming completion, ETag resume, ignored ranges, redirect failures, and cancellation. Added widget tests cover glass layout, capability notices, and storage retry.
- **Flutter/Dart/JDK are absent in this sandbox. None of the Flutter tests, analyzer, SDK formatter, Gradle tasks, APK builds, device downloads, or device performance tests have been executed.** The new code is not build-certified.
- Hugging Face is outside the sandbox's outbound network allowlist, so real remote download validation remains outstanding.

## Required work before a complete Kinetix release

1. Restore a pinned native llama.cpp build and ABI packaging. Add model ownership, worker-thread inference, KV/cache/context lifetime, cancellation, low-memory handling, and native tests. Integrate as a provider underneath the existing ACP lifecycle; never add a second page-specific stream/reducer.
2. Add per-chat routing policy and enforce Offline Only at the common chat/RAG network admission boundary. Define Smart Auto privacy consent and bounded fallback. Fallback must occur only before visible output, within the same logical turn; never concatenate or replay partial answers.
3. Persist and apply real engine sampling/context/thread/GPU parameters, with validated presets and device capability checks. A stored slider that does not configure an engine is not a shipped feature.
4. Add checksum-verified model catalog/download metadata, full GGUF compatibility checks, tested memory/storage warnings, actual native load/unload, and device/network interruption tests.
5. Complete STT/TTS permissions, lifecycle/audio-focus handling, offline capability notices, response controls, and tests against real platform engines.
6. Implement file-picker-to-background-isolate PDF/text extraction, chunk/index persistence, retrieval/context budgets, source badges, and privacy-preserving prompt injection. Existing workspace memory is not a complete document-Q&A implementation.
7. Complete cloud vision payloads with capability checks and per-thread persona CRUD. Verify thread creation/switch/rename/delete/search and Markdown/JSON export end to end; preserve the existing controller ownership.
8. Expose HUD data from measured provider/native timing and token counts. Distinguish token counts from characters; do not estimate RAM, TTFT, or tokens/sec and display them as measurements.
9. Translate remaining source/assets/logs/comments with contextual review and add a full strict localization gate only once the inventory reaches the agreed acceptance criteria.
10. Decide application identity and update/signing/distribution migration, regenerate all active brand assets from an authoritative source, run the full Flutter/native test suite, and profile cold start, streaming, memory, backgrounding, large models, and accessibility on physical phones/tablets.
