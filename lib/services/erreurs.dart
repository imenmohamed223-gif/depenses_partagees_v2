import 'package:firebase_core/firebase_core.dart';

/// Erreur métier : le code saisi ne correspond à aucun groupe.
class GroupeIntrouvableException implements Exception {
  const GroupeIntrouvableException(this.code);

  final String code;

  @override
  String toString() => 'Aucun groupe ne correspond au code « $code ».';
}

/// Erreur métier : le groupe existe mais son créateur l'a archivé.
class GroupeArchiveException implements Exception {
  const GroupeArchiveException(this.code);

  final String code;

  @override
  String toString() =>
      'Le groupe « $code » est archivé : on ne peut plus le rejoindre.';
}

/// Transforme une erreur Firebase ou de validation en message clair en français.
///
/// Les écrans ne montrent jamais un code technique à l'utilisateur.
String messageErreurFirestore(Object erreur) {
  if (erreur is GroupeIntrouvableException) return erreur.toString();
  if (erreur is GroupeArchiveException) return erreur.toString();
  if (erreur is ArgumentError) {
    return erreur.message?.toString() ?? 'Donnée invalide.';
  }
  if (erreur is FirebaseException) {
    switch (erreur.code) {
      case 'permission-denied':
        return 'Accès refusé : vous n’avez pas les droits pour cette action.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Pas de connexion Internet. Vérifiez votre réseau.';
      case 'not-found':
        return 'Ce document n’existe plus.';
      case 'already-exists':
        return 'Ce document existe déjà.';
      case 'failed-precondition':
        return 'Opération impossible pour le moment. Réessayez.';
      case 'deadline-exceeded':
        return 'Le serveur met trop de temps à répondre. Réessayez.';
      case 'resource-exhausted':
        return 'Trop de requêtes. Réessayez dans quelques instants.';
    }
    return 'Erreur de la base de données (${erreur.code}).';
  }
  return 'Une erreur est survenue : $erreur';
}
