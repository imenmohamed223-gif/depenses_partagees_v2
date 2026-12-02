import 'package:cloud_firestore/cloud_firestore.dart';

/// Accès Firestore aux profils publics `users/{uid}`.
///
/// Les écrans ont besoin des noms des membres d'un groupe, mais ne doivent pas
/// parler directement à Firebase : c'est ce dépôt qui s'en charge.
class UtilisateurRepository {
  UtilisateurRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Noms déjà lus, partagés entre les écrans.
  ///
  /// Un nom ne change pas dans l'application (le profil n'est pas modifiable),
  /// on peut donc le garder en mémoire. Cela évite de relire les mêmes profils
  /// à chaque reconstruction d'un écran.
  static final Map<String, String> _cache = {};

  /// Renvoie les noms connus pour [uids].
  ///
  /// Un uid sans profil (ou sans nom) est simplement absent de la map : l'écran
  /// affiche alors un nom de secours.
  Future<Map<String, String>> noms(Iterable<String> uids) async {
    final resultat = <String, String>{};
    final aCharger = <String>[];

    for (final uid in uids.toSet()) {
      final enCache = _cache[uid];
      if (enCache != null) {
        resultat[uid] = enCache;
      } else {
        aCharger.add(uid);
      }
    }

    if (aCharger.isEmpty) return resultat;

    final documents = await Future.wait(
      aCharger.map((uid) => _db.collection('users').doc(uid).get()),
    );

    for (final document in documents) {
      final donnees = document.data();
      final nom = (donnees?['nom'] as String?)?.trim();
      if (nom != null && nom.isNotEmpty) {
        _cache[document.id] = nom;
        resultat[document.id] = nom;
      }
    }

    return resultat;
  }
}
