import 'package:flutter_test/flutter_test.dart';
import 'package:depenses_partagees/models/modeles.dart';
import 'package:depenses_partagees/services/calcul.dart';

void main() {
  final membres = ['A', 'B', 'C'];

  // A paie 30,000 DT pour A et B ; C paie 9,000 DT pour les trois.
  final depenses = [
    Depense(
      id: 'd1',
      groupeId: 'g1',
      libelle: 'A paie pour A et B',
      montant: 30000,
      payeur: 'A',
      parts: {'A': 15000, 'B': 15000},
      categorie: 'courses',
      date: DateTime(2026, 11, 2),
      auteur: 'A',
    ),
    Depense(
      id: 'd2',
      groupeId: 'g1',
      libelle: 'C paie pour les trois',
      montant: 9000,
      payeur: 'C',
      parts: {'A': 3000, 'B': 3000, 'C': 3000},
      categorie: 'restauration',
      date: DateTime(2026, 11, 3),
      auteur: 'C',
    ),
  ];

  test('soldes calculés à la main', () {
    final soldes = calculerSoldes(membres, depenses, []);
    expect(soldes, {'A': 12000, 'B': -18000, 'C': 6000});
    expect(soldes.values.reduce((a, b) => a + b), 0);
  });

  test('virements : au plus n - 1', () {
    final soldes = calculerSoldes(membres, depenses, []);
    final virements = calculerVirements(soldes);
    expect(virements.length, lessThanOrEqualTo(2));
    expect(virements.map((v) => '${v.de}->${v.a}:${v.montant}').toList(), [
      'B->A:12000',
      'B->C:6000',
    ]);
  });

  test('remboursement enregistré met à jour les soldes', () {
    final soldes = calculerSoldes(membres, depenses, [
      Remboursement(
        de: 'B',
        a: 'A',
        montant: 12000,
        date: DateTime(2026, 11, 4),
      ),
    ]);
    expect(soldes, {'A': 0, 'B': -6000, 'C': 6000});
    expect(soldes.values.reduce((a, b) => a + b), 0);
  });
}
