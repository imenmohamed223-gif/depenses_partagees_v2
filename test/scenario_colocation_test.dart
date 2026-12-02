// Même scénario que outils/test_comptes_reels.py, calculé avec le code de
// l'application : les soldes attendus sur le téléphone sont donc garantis.
import 'package:depenses_partagees/models/modeles.dart';
import 'package:depenses_partagees/services/calcul.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scénario « Colocation Tunis (test) » : soldes et virement', () {
    const a = 'amine', s = 'sarra', y = 'youssef';
    final date = DateTime(2026, 11, 18);
    final depenses = [
      Depense(montant: 30000, payeur: a,
          parts: {a: 10000, s: 10000, y: 10000}, date: date),
      Depense(montant: 45000, payeur: s,
          parts: {a: 15000, s: 15000, y: 15000}, date: date),
      Depense(montant: 12000, payeur: y,
          parts: {a: 4000, s: 4000, y: 4000}, date: date),
    ];
    final remboursements = [
      Remboursement(de: y, a: a, montant: 1000, date: date),
    ];

    final soldes = calculerSoldes([a, s, y], depenses, remboursements);
    expect(soldes, {a: 0, s: 16000, y: -16000});

    final virements = calculerVirements(soldes);
    expect(virements, hasLength(1));
    expect(virements.single.de, y);
    expect(virements.single.a, s);
    expect(virements.single.montant, 16000);
  });
}
