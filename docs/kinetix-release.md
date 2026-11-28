# Publishing the personal Android APK

The `Release Kinetix APK` workflow publishes one uploaded asset: **Kinetix.apk**.
GitHub supplies **Source code (zip)** and **Source code (tar.gz)** automatically
from the release tag. A fresh release therefore has exactly three download
entries; do not upload duplicate source archives, checksum files, or manifests.
The source archive filenames are controlled by GitHub, not the APK workflow.

The workflow runs for `v*` tags or by manual dispatch with `tag_name`. Three-part
versions are stable releases, four-part versions are prereleases, and custom
names remain drafts. Existing unrelated assets are not silently deleted from
an old release; use a fresh version when a clean three-entry release is needed.

## Repository prerequisites

1. Enable GitHub Actions in the fork's Actions tab. Forks may start with inherited
   workflows disabled.
2. Configure your own persistent release signing identity using repository
   Actions secrets `RELEASE_KEYSTORE` (base64 keystore), `RELEASE_PASSWORD`, and
   `RELEASE_KEY_ALIAS`. Set these through GitHub settings, **not in chat, source,
   logs, or the APK**. Do not use an upstream key or generate a different throwaway
   key for each release: installed upgrades require signing continuity.
3. Allow the workflow's token to write release contents. The workflow requests
   `contents: write` and has no upstream backend/CNB publishing steps.
4. Run the workflow against the intended merged source with a new version tag.
   The declared Flutter/Android toolchain must be available to the runner.

After building, the workflow verifies the signature, the `ai.kinetix.app` package
identity and a launchable activity before publication. The SHA-256 is printed in
the run log. Failed builds do not create a new release or publish a fake APK.

## Execution testing is separate

The production APK currently targets **arm64-v8a** only. A normal GitHub-hosted
x86_64 Android emulator cannot provide a valid installation test for that APK.
Use an ARM64 Android device or compatible ARM64 emulator to install and launch
it, check startup/logcat, exercise chat/providers and permissions, and perform
the checklist in `kinetix-personal-validation.md`. Signature/manifest checks are
not device execution, inference validation, or production-readiness testing.
