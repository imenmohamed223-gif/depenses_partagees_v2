import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/modeles.dart';

/// Accès Firestore aux dépenses d'un groupe.
///
/// Les dépenses vivent dans `groupes/{groupeId}/depenses/{depenseId}`.
class DepenseRepository {
  DepenseRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _depenses(String groupeId) {
    return _db.collection('groupes').doc(groupeId).collection('depenses');
  }

  /// Dépenses du groupe, les plus récentes d'abord, en temps réel.
  Stream<List<Depense>> observerDepenses(String groupeId) {
    return _depenses(groupeId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Depense.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                  'groupeId': groupeId,
                }),
              )
              .toList(),
        );
  }

  /// Enregistre une nouvelle dépense et renvoie sa version avec identifiant.
  Future<Depense> ajouter(Depense depense) async {
    if (depense.groupeId.isEmpty) {
      throw ArgumentError('La dépense doit être rattachée à un groupe.');
    }
    // Filet de sécurité : les `assert` du modèle disparaissent en release.
    if (!depense.partsEquilibrees) {
      throw ArgumentError('La somme des parts doit être égale au montant.');
    }

    final reference = _depenses(depense.groupeId).doc();
    final complete = depense.copyWith(id: reference.id);
    await reference.set(complete.toMap());
    return complete;
  }

  /// Modifie une dépense existante (les règles n'autorisent que son auteur).
  Future<void> modifier(Depense depense) async {
    if (depense.id.isEmpty) {
      throw ArgumentError(
        'Impossible de modifier une dépense sans identifiant.',
      );
    }
    if (!depense.partsEquilibrees) {
      throw ArgumentError('La somme des parts doit être égale au montant.');
    }

    await _depenses(depense.groupeId).doc(depense.id).update(depense.toMap());
  }

  /// Supprime une dépense (son auteur ou le créateur du groupe).
  Future<void> supprimer({
    required String groupeId,
    required String depenseId,
  }) async {
    await _depenses(groupeId).doc(depenseId).delete();
  }
}
