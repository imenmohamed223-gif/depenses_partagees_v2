/// Activation d'App Check, qui protège Firebase AI Logic contre les abus.
///
/// En développement, on utilise les fournisseurs « debug » : leur jeton doit être
/// enregistré dans la console Firebase (App Check > Applications > Jetons de
/// débogage) si l'application de contrôle est activée. En production Android,
/// on utilise Play Integrity.
library;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Jeton de débogage fixe, facultatif, passé au lancement (jamais écrit dans
/// le code) : `flutter run --dart-define=APP_CHECK_DEBUG_TOKEN=jeton`.
/// Sans lui, un nouveau jeton est généré à chaque installation ou lancement.
const String? _jetonDebug = bool.hasEnvironment('APP_CHECK_DEBUG_TOKEN')
    ? String.fromEnvironment('APP_CHECK_DEBUG_TOKEN')
    : null;

/// Active App Check selon la plateforme. Ne bloque jamais le démarrage : si la
/// configuration manque, l'application continue et l'IA affichera son erreur.
Future<void> initialiserAppCheck() async {
  try {
    if (kIsWeb) {
      // Le web a besoin d'une clé reCAPTCHA pour la production. En debug, le
      // fournisseur de test génère un jeton affiché dans la console du
      // navigateur ; il suffit de l'enregistrer dans la console Firebase.
      if (kDebugMode) {
        await FirebaseAppCheck.instance.activate(
          providerWeb: WebDebugProvider(debugToken: _jetonDebug),
        );
      }
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        await FirebaseAppCheck.instance.activate(
          providerAndroid: kDebugMode
              ? const AndroidDebugProvider(debugToken: _jetonDebug)
              : const AndroidPlayIntegrityProvider(),
        );
        break;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        await FirebaseAppCheck.instance.activate(
          providerApple: kDebugMode
              ? const AppleDebugProvider()
              : const AppleDeviceCheckProvider(),
        );
        break;
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        // Aucun fournisseur configuré pour le bureau : on n'active pas App Check.
        break;
    }
  } catch (e) {
    debugPrint('App Check non activé : $e');
  }
}
