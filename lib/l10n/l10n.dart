import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// Atajo para resolver cadenas traducidas.
///
/// Uso en widgets: `context.l10n.authEmailLabel`.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}