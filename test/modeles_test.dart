import 'package:flutter_test/flutter_test.dart';
import 'package:depenses_partagees/models/modeles.dart';

void main() {
  group('Groupe', () {
    final groupe = Groupe(
      id: 'g1',
      nom: 'Colocation',
      createur: 'A',
      membres: ['A', 'B', 'C'],
      creeLe: DateTime(2026, 11, 2, 10, 30),
    );

    test('toMap contient les champs attendus', () {
      final map = groupe.toMap();

      expect(map['id'], 'g1');
      expect(map['nom'], 'Colocation');
      expect(map['devise'], 'TND');
      expect(map['createur'], 'A');
      expect(map['membres'], ['A', 'B', 'C']);
      expect(map['creeLe'], isA<String>());
      expect(map['archive'], isFalse);
    });

    test('fromMap reconstruit le groupe à l’identique', () {
      final copie = Groupe.fromMap(groupe.toMap());

      expect(copie.id, groupe.id);
      expect(copie.nom, groupe.nom);
      expect(copie.devise, groupe.devise);
      expect(copie.createur, groupe.createur);
      expect(copie.membres, groupe.membres);
      expect(copie.creeLe.toUtc(), groupe.creeLe.toUtc());
      expect(copie.archive, isFalse);
    });

    test('le champ archive est lu et recopié', () {
      final archive = groupe.copyWith(archive: true);

      expect(archive.archive, isTrue);
      expect(Groupe.fromMap(archive.toMap()).archive, isTrue);
      expect(groupe.archive, isFalse);
    });

    test('un ancien document sans archive est considéré comme actif', () {
      final map = groupe.toMap()..remove('archive');

      expect(Groupe.fromMap(map).archive, isFalse);
    });

    test('devise par défaut et appartenance', () {
      final g = Groupe(
        nom: 'Voyage',
        createur: 'A',
        membres: ['A'],
        creeLe: DateTime(2026, 1, 1),
      );

      expect(g.devise, 'TND');
      expect(g.estMembre('A'), isTrue);
      expect(g.estMembre('B'), isFalse);
      expect(g.estCreateur('A'), isTrue);
      expect(g.estCreateur('B'), isFalse);
      expect(g.codeInvitation, '');
    });

    test('avecMembre ajoute un membre sans doublon', () {
      final avecB = groupe.avecMembre('B');
      expect(avecB.membres, ['A', 'B', 'C']);

      final avecD = groupe.avecMembre('D');
      expect(avecD.membres, ['A', 'B', 'C', 'D']);

      // Le groupe d'origine n'est pas modifié.
      expect(groupe.membres, ['A', 'B', 'C']);
    });

    test('sansMembre retire un membre, même absent', () {
      expect(groupe.sansMembre('B').membres, ['A', 'C']);
      expect(groupe.sansMembre('Z').membres, ['A', 'B', 'C']);
    });

    test('l’identifiant du groupe sert de code d’invitation', () {
      expect(groupe.codeInvitation, 'g1');
    });
  });

  group('Depense', () {
    final depense = Depense(
      id: 'd1',
      groupeId: 'g1',
      libelle: 'Courses',
      montant: 30000,
      payeur: 'A',
      parts: {'A': 15000, 'B': 15000},
      categorie: 'courses',
      date: DateTime(2026, 11, 2, 18, 45),
      auteur: 'A',
    );

    test('toMap stocke des millimes et une date ISO', () {
      final map = depense.toMap();

      expect(map['montant'], 30000);
      expect(map['parts'], {'A': 15000, 'B': 15000});
      expect(map['date'], isA<String>());
      expect(map['date'], contains('T'));
      expect(map['groupeId'], 'g1');
      expect(map['auteur'], 'A');
    });

    test('fromMap reconstruit la dépense à l’identique', () {
      final copie = Depense.fromMap(depense.toMap());

      expect(copie.id, depense.id);
      expect(copie.groupeId, depense.groupeId);
      expect(copie.libelle, depense.libelle);
      expect(copie.montant, depense.montant);
      expect(copie.payeur, depense.payeur);
      expect(copie.parts, depense.parts);
      expect(copie.categorie, depense.categorie);
      expect(copie.date.toUtc(), depense.date.toUtc());
      expect(copie.auteur, depense.auteur);
    });

    test('la somme des parts doit être égale au montant', () {
      expect(
        () => Depense(
          montant: 10000,
          payeur: 'A',
          parts: const {'A': 4000, 'B': 4000},
          date: DateTime(2026, 1, 1),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('une part négative est refusée', () {
      expect(
        () => Depense(
          montant: 10000,
          payeur: 'A',
          parts: const {'A': -1000, 'B': 11000},
          date: DateTime(2026, 1, 1),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('une catégorie inconnue devient « autre »', () {
      final map = Map<String, dynamic>.from(depense.toMap());
      map['categorie'] = 'inconnue';

      expect(Depense.fromMap(map).categorie, 'autre');
    });

    test('les parts numériques (double) sont converties en entiers', () {
      final map = Map<String, dynamic>.from(depense.toMap());
      map['parts'] = {'A': 15000.0, 'B': 15000.0};

      expect(Depense.fromMap(map).parts, {'A': 15000, 'B': 15000});
    });

    test('total des parts, équilibre et libellé de catégorie', () {
      expect(depense.totalParts, depense.montant);
      expect(depense.partsEquilibrees, isTrue);
      expect(depense.libelleCategorie, 'Courses');
    });
  });

  group('Remboursement', () {
    final remboursement = Remboursement(
      id: 'r1',
      groupeId: 'g1',
      de: 'B',
      a: 'A',
      montant: 12000,
      auteur: 'B',
      date: DateTime(2026, 11, 4, 20, 15),
    );

    test('toMap stocke les millimes et une date ISO', () {
      final map = remboursement.toMap();

      expect(map['de'], 'B');
      expect(map['a'], 'A');
      expect(map['montant'], 12000);
      expect(map['auteur'], 'B');
      expect(map['date'], isA<String>());
    });

    test('fromMap reconstruit le remboursement à l’identique', () {
      final copie = Remboursement.fromMap(remboursement.toMap());

      expect(copie.id, remboursement.id);
      expect(copie.groupeId, remboursement.groupeId);
      expect(copie.de, remboursement.de);
      expect(copie.a, remboursement.a);
      expect(copie.montant, remboursement.montant);
      expect(copie.auteur, remboursement.auteur);
      expect(copie.date.toUtc(), remboursement.date.toUtc());
    });

    test('un montant nul ou négatif est refusé', () {
      expect(
        () => Remboursement(
          de: 'B',
          a: 'A',
          montant: 0,
          date: DateTime(2026, 1, 1),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('on ne se rembourse pas soi-même', () {
      expect(
        () => Remboursement(
          de: 'A',
          a: 'A',
          montant: 1000,
          date: DateTime(2026, 1, 1),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('copyWith conserve les champs non modifiés', () {
      final copie = remboursement.copyWith(id: 'r2');

      expect(copie.id, 'r2');
      expect(copie.de, 'B');
      expect(copie.montant, 12000);
    });
  });
}
