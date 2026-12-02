import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Toutes les opérations liées au compte passent par ce service.
/// Les écrans ne parlent jamais directement à Firebase.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Prévient l'application quand l'utilisateur se connecte ou se déconnecte.
  Stream<User?> get changementsUtilisateur => _auth.authStateChanges();

  User? get utilisateurActuel => _auth.currentUser;

  Future<void> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: motDePasse,
    );
    final user = cred.user!;
    await user.updateDisplayName(nom.trim());
    // Profil dans Firestore : users/{uid}
    await _db.collection('users').doc(user.uid).set({
      'nom': nom.trim(),
      'email': email.trim(),
      'creeLe': FieldValue.serverTimestamp(),
    });
  }

  Future<void> connecter({
    required String email,
    required String motDePasse,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: motDePasse,
    );
  }

  Future<void> deconnecter() => _auth.signOut();

  /// Envoie un e-mail de réinitialisation du mot de passe (F1).
  Future<void> reinitialiserMotDePasse(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Met à jour le nom affiché et le profil Firestore de l'utilisateur.
  Future<void> modifierNom(String nom) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Aucun utilisateur connecté.');
    await user.updateDisplayName(nom.trim());
    await _db.collection('users').doc(user.uid).update({'nom': nom.trim()});
  }

  /// Lit le profil users/{uid}.
  Future<Map<String, dynamic>?> lireProfil(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  /// Transforme une erreur Firebase en message clair en français.
  static String messageErreur(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Adresse e-mail invalide.';
        case 'email-already-in-use':
          return 'Cet e-mail est déjà utilisé.';
        case 'weak-password':
          return 'Mot de passe trop court (6 caractères minimum).';
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'E-mail ou mot de passe incorrect.';
        case 'network-request-failed':
          return 'Pas de connexion Internet.';
        case 'too-many-requests':
          return 'Trop de tentatives. Réessayez plus tard.';
      }
      return e.message ?? 'Erreur de connexion.';
    }
    return 'Une erreur est survenue : $e';
  }
}
