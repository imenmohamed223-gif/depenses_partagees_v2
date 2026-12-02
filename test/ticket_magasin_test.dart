// Test « ticket de magasin » : simule la réponse de l'IA (Gemini) pour un vrai
// ticket de supermarché tunisien et vérifie toute la chaîne, sans réseau :
// réponse brute -> extraireJson -> jsonDecode -> TicketLu -> partage en parts.
import 'dart:convert';

import 'package:depenses_partagees/models/ticket.dart';
import 'package:depenses_partagees/services/lecture_ticket.dart';
import 'package:depenses_partagees/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reproduit ce que fait LectureTicketService.lireTicket après l'appel à l'IA.
TicketLu lireReponseIA(String reponse, DateTime maintenant) {
  final decode = jsonDecode(extraireJson(reponse)) as Map<String, dynamic>;
  return TicketLu.depuisJson(decode, maintenant: maintenant);
}

void main() {
  final maintenant = DateTime(2026, 11, 19, 18, 45);

  // Ticket de supermarché : 9 articles, total 46,225 DT.
  const reponseSupermarche = '''
Voici le ticket lu :
```json
{
  "commerce": "Supermarché El Menzah",
  "date": "2026-11-18",
  "total": 46.225,
  "devise": "TND",
  "categorie": "courses",
  "lignes": [
    {"libelle": "Lait demi-écrémé 1L x2", "montant": 2.700},
    {"libelle": "Baguette x4", "montant": 0.760},
    {"libelle": "Huile d'olive 1L", "montant": 18.500},
    {"libelle": "Yaourt nature x8", "montant": 3.440},
    {"libelle": "Fromage 250g", "montant": 7.250},
    {"libelle": "Pâtes 500g x3", "montant": 2.850},
    {"libelle": "Eau minérale 6x1,5L", "montant": 4.200},
    {"libelle": "Tomates 1,5kg", "montant": 2.535},
    {"libelle": "Savon", "montant": 3.990}
  ]
}
```
''';

  group('Ticket de magasin', () {
    test('un ticket de supermarché complet est lu sans erreur', () {
      final ticket = lireReponseIA(reponseSupermarche, maintenant);

      expect(ticket.commerce, 'Supermarché El Menzah');
      expect(ticket.date, DateTime(2026, 11, 18));
      expect(ticket.total, 46225);
      expect(formatDT(ticket.total), '46,225 DT');
      expect(ticket.devise, 'TND');
      expect(ticket.categorie, 'courses');
      expect(ticket.libelleCategorie, 'Courses');
      expect(ticket.lignes, hasLength(9));
      expect(ticket.lignes[7].libelle, 'Tomates 1,5kg');
      expect(ticket.lignes[7].montant, 2535);
      expect(ticket.sommeLignes, 46225);
      expect(ticket.coherent, isTrue);
      expect(ticket.aDesDoutes, isFalse);
    });

    test('le ticket se partage au millime près entre 3 personnes', () {
      final ticket = lireReponseIA(reponseSupermarche, maintenant);
      final parts = partageEgal(ticket.total, 3);

      expect(parts, [15409, 15408, 15408]);
      expect(parts.reduce((a, b) => a + b), ticket.total);
      expect(parts.map(formatDT), [
        '15,409 DT',
        '15,408 DT',
        '15,408 DT',
      ]);
    });

    test('un article oublié par l’IA est détecté (écart avec le total)', () {
      final json =
          jsonDecode(extraireJson(reponseSupermarche)) as Map<String, dynamic>;
      (json['lignes'] as List).removeLast(); // le savon (3,990 DT) manque

      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.total, 46225);
      expect(ticket.sommeLignes, 42235);
      expect(ticket.ecartLignes, -3990);
      expect(ticket.coherent, isFalse);
      expect(ticket.champsDouteux, contains('lignes'));
      expect(ticket.doutesLisibles, 'lignes d’achat');
    });

    test('un ticket flou : champs illisibles signalés, total gardé', () {
      const reponseFloue = '''
{"commerce": "", "date": "18/11/26", "total": "46,225", "devise": "",
 "categorie": "supermarche", "lignes": [{"libelle": "", "montant": 2.7}]}
''';
      final ticket = lireReponseIA(reponseFloue, maintenant);

      expect(ticket.total, 46225);
      expect(ticket.commerce, 'Ticket de caisse');
      expect(ticket.date, DateTime(2026, 11, 19)); // remplacée par aujourd'hui
      expect(ticket.categorie, 'autre');
      expect(ticket.lignes, isEmpty);
      expect(
        ticket.champsDouteux,
        containsAll(['commerce', 'date', 'devise', 'categorie', 'lignes']),
      );
    });

    test('une année mal lue (ticket de plus d’un an) est signalée', () {
      // Cas réel : l'IA a lu « 2024-11-18 » sur un ticket du 18/11/2026.
      final json =
          jsonDecode(extraireJson(reponseSupermarche)) as Map<String, dynamic>;
      json['date'] = '2024-11-18';

      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.date, DateTime(2024, 11, 18));
      expect(ticket.champsDouteux, {'date'});
    });

    test('un ticket de moins d’un an n’est pas signalé', () {
      final json =
          jsonDecode(extraireJson(reponseSupermarche)) as Map<String, dynamic>;
      json['date'] = '2026-01-05';

      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.champsDouteux, isEmpty);
    });

    test('un ticket en euros est signalé et ramené en TND', () {
      final json =
          jsonDecode(extraireJson(reponseSupermarche)) as Map<String, dynamic>;
      json['devise'] = 'EUR';

      final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

      expect(ticket.devise, 'TND');
      expect(ticket.champsDouteux, {'devise'});
    });

    test('une photo qui n’est pas un ticket est refusée', () {
      expect(
        () => lireReponseIA('Je ne vois aucun ticket sur cette photo.',
            maintenant),
        throwsFormatException,
      );
      expect(
        () => lireReponseIA('{"commerce": "Inconnu", "total": null}',
            maintenant),
        throwsFormatException,
      );
    });
  });
}
