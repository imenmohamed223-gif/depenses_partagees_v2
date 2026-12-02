import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/modeles.dart';

/// Accès Firestore aux remboursements effectués.
///
/// Ils vivent dans `groupes/{groupeId}/remboursements/{remboursementId}`.
/// Un remboursement ne se modifie jamais : on le supprime et on le recrée.
class RemboursementRepository {
  RemboursementRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _remboursements(String groupeId) {
    return _db.collection('groupes').doc(groupeId).collection('remboursements');
  }

  /// Remboursements du groupe, les plus récents d'abord, en temps réel.
  Stream<List<Remboursement>> observerRemboursements(String groupeId) {
    return _remboursements(groupeId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Remboursement.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                  'groupeId': groupeId,
                }),
              )
              .toList(),
        );
  }

  /// Enregistre un remboursement et renvoie sa version avec identifiant.
  Future<Remboursement> ajouter(Remboursement remboursement) async {
    if (remboursement.groupeId.isEmpty) {
      throw ArgumentError('Le remboursement doit être rattaché à un groupe.');
    }

    final reference = _remboursements(remboursement.groupeId).doc();
    final complete = remboursement.copyWith(id: reference.id);
    await reference.set(complete.toMap());
    return complete;
  }

  /// Supprime un remboursement saisi par erreur (son auteur uniquement).
  Future<void> supprimer({
    required String groupeId,
    required String remboursementId,
  }) async {
    await _remboursements(groupeId).doc(remboursementId).delete();
  }
}
