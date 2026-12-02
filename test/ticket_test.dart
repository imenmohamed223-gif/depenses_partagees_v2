import 'package:depenses_partagees/models/ticket.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final maintenant = DateTime(2026, 11, 16, 12, 30);

  Map<String, dynamic> ticketValide() => {
    'commerce': 'Carrefour',
    'date': '2026-11-10',
    'total': 47.35,
    'devise': 'TND',
    'categorie': 'courses',
    'lignes': [
      {'libelle': 'Lait', 'montant': 8.4},
      {'libelle': 'Courses', 'montant': 38.95},
    ],
  };

  group('TicketLu.depuisJson', () {
    test('lit un ticket cohérent et convertit en millimes', () {
      final ticket = TicketLu.depuisJson(
        ticketValide(),
        maintenant: maintenant,
      );

      expect(ticket.commerce, 'Carrefour');
      expect(ticket.date, DateTime(2026, 11, 10));
      expect(ticket.total, 47350);
      expect(ticket.devise, 'TND');
      expect(ticket.categorie, 'courses');
      expect(ticket.lignes, hasLength(2));
      expect(ticket.lignes.first.montant, 8400);
      expect(ticket.sommeLignes, 47350);
      expect(ticket.ecartLignes, 0);
      expect(ticket.coherent, isTrue);
      expect(ticket.aDesDoutes, isFalse);
    });

    test('accepte les montants écrits en chaîne avec espaces', () {
      final json = ticketValide()
        ..['total'] = '47,350'
        ..['lignes'] = [
          {'libelle': 'Lait', 'montant': '8,400'},
          {'libelle': 'Courses', 'montant': '38,950'},
        ];

      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.total, 47350);
      expect(ticket.sommeLignes, 47350);
      expect(ticket.coherent, isTrue);
    });

    test('un total mal lu bloque la lecture', () {
      for (final total in [null, 0, -5, 'abc']) {
        final json = ticketValide()..['total'] = total;
        expect(
          () => TicketLu.depuisJson(json, maintenant: maintenant),
          throwsFormatException,
          reason: 'total: $total',
        );
      }
    });

    test('une date future ou invalide est signalée et remplacée', () {
      for (final date in ['2026-11-17', '31/12/2026', '1999-01-01', null]) {
        final json = ticketValide()..['date'] = date;
        final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

        expect(ticket.date, DateTime(2026, 11, 16), reason: 'date: $date');
        expect(ticket.champsDouteux, contains('date'));
      }
    });

    test('la date du jour est acceptée', () {
      final json = ticketValide()..['date'] = '2026-11-16';
      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.date, DateTime(2026, 11, 16));
      expect(ticket.champsDouteux, isNot(contains('date')));
    });

    test('une catégorie inconnue retombe sur « autre » et est signalée', () {
      final json = ticketValide()..['categorie'] = 'inconnue';
      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.categorie, 'autre');
      expect(ticket.champsDouteux, contains('categorie'));
    });

    test('un commerce vide est remplacé et signalé', () {
      final json = ticketValide()..['commerce'] = '   ';
      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.commerce, 'Ticket de caisse');
      expect(ticket.champsDouteux, contains('commerce'));
    });

    test('une devise différente est signalée et forcée en TND', () {
      final json = ticketValide()..['devise'] = 'EUR';
      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.devise, 'TND');
      expect(ticket.champsDouteux, contains('devise'));
    });

    test('un écart entre les lignes et le total est calculé', () {
      final json = ticketValide()
        ..['lignes'] = [
          {'libelle': 'Lait', 'montant': 8.4},
          {'libelle': 'Courses', 'montant': 38.0},
        ];
      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.sommeLignes, 46400);
      expect(ticket.ecartLignes, -950);
      expect(ticket.coherent, isFalse);
      expect(ticket.champsDouteux, contains('lignes'));
    });

    test('des lignes absentes ou invalides sont signalées', () {
      final sansLignes = TicketLu.depuisJson(
        ticketValide()..remove('lignes'),
        maintenant: maintenant,
      );
      expect(sansLignes.lignes, isEmpty);
      expect(sansLignes.champsDouteux, contains('lignes'));
      expect(sansLignes.ecartLignes, -47350);

      final avecLigneInvalide = TicketLu.depuisJson(
        ticketValide()
          ..['lignes'] = [
            {'libelle': 'Lait', 'montant': 8.4},
            {'libelle': '', 'montant': 38.95},
          ],
        maintenant: maintenant,
      );
      expect(avecLigneInvalide.lignes, hasLength(1));
      expect(avecLigneInvalide.champsDouteux, contains('lignes'));
      expect(avecLigneInvalide.ecartLignes, -38950);
    });

    test('les libellés trop longs sont tronqués et signalés', () {
      final json = ticketValide()
        ..['commerce'] = 'x' * 150
        ..['lignes'] = [
          {'libelle': 'y' * 150, 'montant': 47.35},
        ];
      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.commerce.length, 120);
      expect(ticket.lignes.single.libelle.length, 120);
      expect(ticket.champsDouteux, containsAll(['commerce', 'lignes']));
    });
  });

  group('millimesDepuisValeur', () {
    test('convertit les nombres sans erreur de flottant', () {
      expect(millimesDepuisValeur(47.35), 47350);
      expect(millimesDepuisValeur(47.35000000000001), 47350);
      expect(millimesDepuisValeur(0.001), 1);
      expect(millimesDepuisValeur(3), 3000);
    });

    test('convertit les chaînes, avec espaces ou virgule', () {
      expect(millimesDepuisValeur('47,350'), 47350);
      expect(millimesDepuisValeur(' 1 234,500 '), 1234500);
      expect(millimesDepuisValeur('1\u00A0234,500'), 1234500);
    });

    test('refuse les valeurs absentes ou invalides', () {
      expect(millimesDepuisValeur(null), isNull);
      expect(millimesDepuisValeur('abc'), isNull);
      expect(millimesDepuisValeur(-1), isNull);
      expect(millimesDepuisValeur(double.nan), isNull);
      expect(millimesDepuisValeur(double.infinity), isNull);
    });
  });
}
