import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// État global de la session : l'application affiche l'accueil dès que
/// Firebase Auth signale un utilisateur connecté, sinon l'écran de connexion.
///
/// Les écrans restent responsables de leurs données ; ce provider ne sert
/// qu'à l'état partagé de session.
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._auth) {
    _abonnement = _auth.changementsUtilisateur.listen((utilisateur) {
      _utilisateur = utilisateur;
      _initialise = true;
      notifyListeners();
    });
  }

  final AuthService _auth;
  StreamSubscription<User?>? _abonnement;

  User? _utilisateur;
  bool _initialise = false;

  User? get utilisateur => _utilisateur;

  /// Faux tant que Firebase Auth n'a pas envoyé son premier état.
  bool get initialise => _initialise;

  bool get connecte => _utilisateur != null;

  @override
  void dispose() {
    _abonnement?.cancel();
    super.dispose();
  }
}
