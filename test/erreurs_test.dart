import 'package:depenses_partagees/services/erreurs.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FirebaseException erreur(String code) =>
      FirebaseException(plugin: 'cloud_firestore', code: code);

  test('accès refusé par les règles', () {
    expect(
      messageErreurFirestore(erreur('permission-denied')),
      contains('Accès refusé'),
    );
  });

  test('pas de réseau', () {
    expect(
      messageErreurFirestore(erreur('unavailable')),
      contains('connexion Internet'),
    );
  });

  test('document disparu', () {
    expect(
      messageErreurFirestore(erreur('not-found')),
      contains('n’existe plus'),
    );
  });

  test('code technique inconnu : on affiche quand même le code', () {
    expect(messageErreurFirestore(erreur('internal')), contains('internal'));
  });

  test('ArgumentError affiche son message', () {
    expect(
      messageErreurFirestore(ArgumentError('Nom obligatoire.')),
      'Nom obligatoire.',
    );
  });

  test('GroupeIntrouvableException affiche le code cherché', () {
    expect(
      messageErreurFirestore(const GroupeIntrouvableException('ABC234')),
      contains('ABC234'),
    );
  });

  test('erreur inconnue : message générique', () {
    expect(messageErreurFirestore(StateError('boum')), contains('erreur'));
  });
}
