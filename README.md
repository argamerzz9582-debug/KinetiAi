# Kinetix AI

**Intelligence in Motion — Offline & On-Demand**

An independent personal Android application built with a native Kotlin host and an embedded Flutter/Dart interface. This is a work-in-progress fork, **not a production-certified offline inference release**.

## Personal application identity

- Android application ID: **`ai.kinetix.app`**.
- Installs separately from the upstream application, with separate private files, preferences, credentials, and databases. No automatic transfer of upstream data.
- No upstream account signup/login prompt, managed Na assistant, periodic update checks, updater usage reporting, beta enrollment, or upstream APK installation.
- Upstream feedback uploads, model-catalog downloads, remote plugin-catalog overlays, and official skill-repository synchronization are disabled by default.
- Native HTTP clients reject known upstream vendor endpoints. This is **not** a device-wide firewall: configured providers, web tools, browser pages, terminal commands, bridges, and explicitly requested downloads can still use the network.
- Existing Kotlin namespaces, native channels, and plugin/protocol identifiers are retained to avoid breaking bindings. They are not the installation identity or a connection to an account service.

## Interface and local features

- OLED dark palette, cyan/violet product mark, shared glass surfaces, English default resources.
- Device-local profile with editable display name/avatar and persisted haptic preferences.
- Personal About page with app identity, local diagnostics, model-provider settings, storage controls, and third-party licenses.
- Real private GGUF import/list/delete and explicit Hugging Face downloads with measured progress, cancellation, and validated resumable transfers.
- Existing ACP conversation lifecycle, provider configuration, chat streaming, local tools, and encrypted provider-credential ownership are preserved.

**A GGUF file library is not an inference engine.** Native llama.cpp loading/inference, a strict Offline Only routing policy, and the complete requested speech/RAG/vision suite are not implemented by this upgrade. No synthetic model output or fake load controls are provided.

## English migration status

English catalogs, many hardcoded Flutter/native labels and errors, and the permission instructions have been updated. Legacy locale classes now serve English copy. The complete zero-Chinese acceptance criterion remains unfinished; source comments, legacy matching tables, native/UI error paths, and some assets still require review. Original legal notices are intentionally preserved verbatim.

```sh
python3 scripts/test_kinetix_foundation.py
python3 scripts/test_kinetix_personal_app.py
python3 scripts/audit_kinetix_localization.py --scope english --strict
python3 scripts/audit_kinetix_localization.py --scope runtime
```

## Build

Use the Flutter/Dart versions declared in `ui/pubspec.yaml`, JDK 17, Android SDK 37, and the native build dependencies configured in Gradle. See [mobile implementation and build notes](docs/kinetix-mobile-upgrade.md) for prerequisites, limitations, and test commands.

```sh
cd ui
flutter pub get
flutter analyze
flutter test
cd ..
./gradlew assembleDevelopStandardDebug -Ptarget=lib/main_standard.dart
```

No Flutter SDK, Dart SDK, JDK, Android SDK, emulator, or device is available in the current editing environment. Parser/resource checks do not replace an APK build or Android runtime testing.

## Provenance and licensing

Kinetix AI is independently modified from OmniBot/OpenOmniBot, not an official OmniMind product. The original [LICENSE](LICENSE), third-party [notices](docs/third-party), and [archived upstream documentation](docs/upstream-README.en.md) are preserved. Upstream links there identify original sources; they are not Kinetix account/update/distribution services. Original notices are also available from **About → Open-source licenses**. Rebranding does not remove licensing obligations or imply unrestricted commercial rights.
