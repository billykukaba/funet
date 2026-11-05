import 'package:flutter/material.dart';
import 'package:funet/core/settings/data/home_settings_data.dart';

/// Alias legacy vers le hub de paramètres **Home** ([openHomeSettings]).
///
/// Ne pas confondre avec [StorePage] (centre Paramètres global, ouvert depuis
/// Moi via `StorePage.open` — absent de l’en-tête Home).
///
/// Constat Phase B : aucun appelant actif dans le code productif (seules des
/// copies `.bak` y font encore référence). Conservé pour compatibilité ;
/// suppression éventuelle hors de cette phase.
class StoreFullscreen {
  const StoreFullscreen._();

  /// Ouvre le hub Home (feed, stories, apparence, OMNI) — pas le catalogue global.
  static void open(BuildContext context) {
    openHomeSettings(context);
  }
}
