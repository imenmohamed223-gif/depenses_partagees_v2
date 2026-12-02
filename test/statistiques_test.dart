import 'package:flutter_test/flutter_test.dart';
import 'package:depenses_partagees/models/modeles.dart';
import 'package:depenses_partagees/services/statistiques.dart';

void main() {
  Depense depense({
    required int montant,
    required String categorie,
    required DateTime date,
  }) {
    return Depense(
      montant: montant,
      payeur: 'A',
      parts: {'A': montant},
      categorie: categorie,
      date: date,
    );
  }

  group('calculerStatistiques', () {
    test('agrège le total, les catégories et la moyenne', () {
      final stats = calculerStatistiques([
        depense(
          montant: 12000,
          categorie: 'courses',
          date: DateTime(2026, 1, 5),
        ),
        depense(
          montant: 8000,
          categorie: 'courses',
          date: DateTime(2026, 3, 10),
        ),
        depense(
          montant: 5000,
          categorie: 'transport',
          date: DateTime(2026, 3, 12),
        ),
      ]);

      expect(stats.total, 25000);
      expect(stats.nombre, 3);
      expect(stats.moyenne, 8333);
      expect(stats.parCategorie['courses'], 20000);
      expect(stats.parCategorie['transport'], 5000);
      expect(stats.parCategorie['loisirs'], 0);
      expect(stats.categoriesTriees.map((entree) => entree.key), [
        'courses',
        'transport',
      ]);
    });

    test('trie les mois du plus ancien au plus récent', () {
      final stats = calculerStatistiques([
        depense(
          montant: 3000,
          categorie: 'loisirs',
          date: DateTime(2026, 3, 1),
        ),
        depense(
          montant: 1000,
          categorie: 'courses',
          date: DateTime(2025, 12, 20),
        ),
        depense(
          montant: 2000,
          categorie: 'factures',
          date: DateTime(2026, 3, 8),
        ),
      ]);

      expect(stats.parMois.map((mois) => mois.cle), ['2025-12', '2026-03']);
      expect(stats.parMois.first.total, 1000);
      expect(stats.parMois.last.total, 5000);
    });

    test('une liste vide donne des totaux à zéro', () {
      final stats = calculerStatistiques([]);

      expect(stats.total, 0);
      expect(stats.nombre, 0);
      expect(stats.moyenne, 0);
      expect(stats.parMois, isEmpty);
      expect(stats.categoriesTriees, isEmpty);
      expect(stats.parCategorie.values.every((total) => total == 0), isTrue);
    });
  });

  group('libelleMoisCourt', () {
    test('renvoie les libellés français', () {
      expect(libelleMoisCourt(1), 'janv.');
      expect(libelleMoisCourt(8), 'août');
      expect(libelleMoisCourt(12), 'déc.');
    });

    test('renvoie une chaîne vide hors bornes', () {
      expect(libelleMoisCourt(0), '');
      expect(libelleMoisCourt(13), '');
    });
  });
}
