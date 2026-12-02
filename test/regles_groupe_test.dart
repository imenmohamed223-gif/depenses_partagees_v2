import 'package:depenses_partagees/services/regles_groupe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validerNomGroupe', () {
    test('refuse un nom vide ou fait d’espaces', () {
      expect(validerNomGroupe(''), isNotNull);
      expect(validerNomGroupe('   '), isNotNull);
    });

    test('accepte un nom normal', () {
      expect(validerNomGroupe('Colocation'), isNull);
      expect(validerNomGroupe('  Voyage à Djerba  '), isNull);
    });

    test('limite la longueur à 60 caractères', () {
      expect(validerNomGroupe('a' * longueurMaxNomGroupe), isNull);
      expect(validerNomGroupe('a' * (longueurMaxNomGroupe + 1)), isNotNull);
    });
  });

  group('peutQuitterGroupe', () {
    test('seulement avec un solde nul', () {
      final soldes = {'A': 0, 'B': 1200, 'C': -500};

      expect(peutQuitterGroupe(soldes, 'A'), isTrue);
      expect(peutQuitterGroupe(soldes, 'B'), isFalse);
      expect(peutQuitterGroupe(soldes, 'C'), isFalse);
    });

    test('refuse un uid qui n’est pas membre', () {
      expect(peutQuitterGroupe({'A': 0}, 'Z'), isFalse);
    });
  });
}
