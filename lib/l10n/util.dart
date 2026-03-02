import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n.dart';
import 'package:peer_support_mlmv/l10n/__generated__/l10n_en.dart';

export 'package:peer_support_mlmv/l10n/__generated__/l10n.dart'
    show AppLocalizations;

const localisationDelegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  AppLocalizations.delegate,
];

const supportedLocales = [
  Locale('en'),
  // Locale("")
];

final List<AppLocalizations> allLocalisations = [
  AppLocalizationsEn(),
];

extension LocalisationExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
