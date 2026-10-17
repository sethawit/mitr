import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';
export 'labels.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// For data-layer code without a BuildContext (mock templates, alerts).
AppLocalizations l10nFor(String languageCode) =>
    lookupAppLocalizations(Locale(languageCode));
