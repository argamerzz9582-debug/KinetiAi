import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _registered = false;

/// Preserve third-party attribution without treating vendor links as product
/// accounts, update servers, or endorsed Kinetix services. Legal texts are
/// deliberately unmodified, including their original language.
void registerPersonalAppLicenses() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Kinetix AI — provenance'],
      'Kinetix AI is an independently modified personal application derived from '
      'OmniBot / OpenOmniBot by its original contributors. It is not an official '
      'OmniMind distribution. Original license terms and notices remain applicable. '
      'Native class names and protocol identifiers are retained for compatibility.\n\n'
      'FlClash-derived navigation and motion components retain their GPLv3 '
      'license. Provider reasoning metadata derived from Pi retains its MIT license. '
      'See the accompanying source repository and docs/third-party for pinned '
      'source revisions and detailed attribution.',
    );
    for (final entry in const {
      'OmniBot / OpenOmniBot (upstream license notice)': 'upstream-LICENSE.txt',
      'FlClash (adapted navigation and motion)': 'flclash-LICENSE.txt',
      'Pi (provider reasoning metadata)': 'pi-model-catalog-LICENSE.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString('assets/legal/${entry.value}'));
    }
  });
}
