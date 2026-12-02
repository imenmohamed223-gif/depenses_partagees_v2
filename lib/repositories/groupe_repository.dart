import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/modeles.dart';
import '../services/code_invitation.dart';
import '../services/erreurs.dart';
import '../services/regles_groupe.dart';

/// Accès Firestore aux groupes.
///
/// Choix assumé : l'identifiant du document `groupes/{id}` est le code
/// d'invitation. Le cahier des charges propose une collection `codes/{code}` ;
/// avec un seul document, un code ne peut pas pointer vers un groupe supprimé
/// et les règles de sécurité vérifient directement l'existence du groupe.
class GroupeRepository {
  GroupeRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _groupes =>
      _db.collection('groupes');

  /// Groupes dont [uid] est membre, du plus récent au plus ancien.
  Stream<List<Groupe>> mesGroupes(String uid) {
    return _groupes
        .where('membres', arrayContains: uid)
        .snapshots()
        .map(_depuisSnapshot);
  }

  /// Un groupe en temps réel, ou `null` s'il a été supprimé.
  Stream<Groupe?> observerGroupe(String groupeId) {
    return _groupes
        .doc(groupeId)
        .snapshots()
        .map((doc) => doc.exists ? _depuisDocument(doc) : null);
  }

  /// Lit un groupe une seule fois.
  Future<Groupe?> lireGroupe(String groupeId) async {
    final doc = await _groupes.doc(groupeId).get();
    return doc.exists ? _depuisDocument(doc) : null;
  }

  /// Crée un groupe et renvoie sa version enregistrée (avec son code).
  Future<Groupe> creerGroupe({
    required String nom,
    required String createur,
    String devise = deviseParDefaut,
  }) async {
    final erreur = validerNomGroupe(nom);
    if (erreur != null) throw ArgumentError(erreur);

    // Cinq essais suffisent : l'alphabet offre plus d'un milliard de codes.
    for (var essai = 0; essai < 5; essai++) {
      final code = genererCodeInvitation();
      final reference = _groupes.doc(code);
      if ((await reference.get()).exists) continue;

      final groupe = Groupe(
        id: code,
        nom: nom.trim(),
        devise: devise,
        createur: createur,
        membres: [createur],
        creeLe: DateTime.now(),
      );

      try {
        await reference.set(groupe.toMap());
        return groupe;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied' && e.code != 'already-exists') {
          rethrow;
        }

        // Vérifie que l'échec vient d'un code déjà pris et non des règles.
        var dejaPris = false;
        try {
          dejaPris = (await reference.get()).exists;
        } on FirebaseException {
          dejaPris = false;
        }
        if (!dejaPris) rethrow;
      }
    }

    throw StateError('Aucun code d’invitation libre. Réessayez.');
  }

  /// Rejoint le groupe [code]. Rejoindre deux fois ne crée pas de doublon.
  Future<Groupe> rejoindreGroupe({
    required String code,
    required String uid,
  }) async {
    final codePropre = normaliserCode(code);
    if (!codeInvitationValide(codePropre)) {
      throw GroupeIntrouvableException(codePropre);
    }

    final reference = _groupes.doc(codePropre);
    final document = await reference.get();
    if (!document.exists) throw GroupeIntrouvableException(codePropre);

    final groupe = _depuisDocument(document);
    if (groupe.estMembre(uid)) return groupe;
    if (groupe.archive) throw GroupeArchiveException(codePropre);

    await reference.update({
      'membres': FieldValue.arrayUnion([uid]),
    });
    return groupe.avecMembre(uid);
  }

  /// Renomme un groupe (le créateur est le seul autorisé par les règles).
  Future<void> renommerGroupe({
    required String groupeId,
    required String nom,
  }) async {
    final erreur = validerNomGroupe(nom);
    if (erreur != null) throw ArgumentError(erreur);
    await _groupes.doc(groupeId).update({'nom': nom.trim()});
  }

  /// Archive ou désarchive un groupe (créateur uniquement).
  ///
  /// Un groupe archivé reste visible pour ses membres, mais il n'accepte plus
  /// de nouvelles dépenses ni de nouveaux membres.
  Future<void> changerArchivage({
    required String groupeId,
    required bool archive,
  }) async {
    await _groupes.doc(groupeId).update({'archive': archive});
  }

  /// Retire [uid] de la liste des membres.
  ///
  /// Les règles Firestore n'autorisent que le départ de soi-même ; l'écran
  /// vérifie en plus que le solde est nul avant d'appeler cette méthode.
  Future<void> quitterGroupe({
    required String groupeId,
    required String uid,
  }) async {
    await _groupes.doc(groupeId).update({
      'membres': FieldValue.arrayRemove([uid]),
    });
  }

  /// Supprime définitivement un groupe et son contenu (créateur uniquement).
  ///
  /// Firestore ne supprime pas les sous-collections avec leur parent : on les
  /// vide d'abord, par lots de 400 documents.
  Future<void> supprimerGroupe(String groupeId) async {
    await _viderSousCollection(groupeId, 'depenses');
    await _viderSousCollection(groupeId, 'remboursements');
    await _groupes.doc(groupeId).delete();
  }

  Future<void> _viderSousCollection(String groupeId, String nom) async {
    final collection = _groupes.doc(groupeId).collection(nom);
    while (true) {
      final lot = await collection.limit(400).get();
      if (lot.docs.isEmpty) return;

      final batch = _db.batch();
      for (final doc in lot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  /// Transforme un document Firestore en [Groupe].
  ///
  /// L'identifiant du document fait foi, même si le champ `id` est absent.
  Groupe _depuisDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final donnees = doc.data() ?? const <String, dynamic>{};
    return Groupe.fromMap({...donnees, 'id': doc.id});
  }

  /// Transforme un instantané de requête en liste triée par date de création.
  List<Groupe> _depuisSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final groupes = snapshot.docs.map(_depuisDocument).toList();
    // Tri côté client : évite de déployer un index composite.
    groupes.sort((a, b) => b.creeLe.compareTo(a.creeLe));
    return groupes;
  }
}
