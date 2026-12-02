import 'dart:async';

import 'package:depenses_partagees/services/lecture_ticket.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('estErreurTemporaire', () {
    test('un service surchargé ou indisponible (503) mérite un nouvel essai',
        () {
      for (final message in [
        'The model is overloaded. Please try again later.',
        'The service is currently unavailable.',
        'HTTP 503',
        'This model is currently experiencing high demand.',
      ]) {
        expect(estErreurTemporaire(ServerException(message)), isTrue,
            reason: message);
      }
    });

    test('les erreurs définitives ne sont pas réessayées', () {
      expect(
        estErreurTemporaire(ServerException('Permission denied on the service.')),
        isFalse,
      );
      expect(
        estErreurTemporaire(ServerException(
            'This model models/gemini-2.5-flash is no longer available.')),
        isFalse,
        reason: 'un modèle retiré ne reviendra pas en réessayant',
      );
      expect(estErreurTemporaire(const FormatException('503')), isFalse);
      expect(estErreurTemporaire(TimeoutException('lent')), isFalse);
    });
  });

  group('extraireJson', () {
    test('garde un objet JSON seul', () {
      expect(extraireJson('{"total": 47.35}'), '{"total": 47.35}');
    });

    test('retire les balises Markdown et le texte autour', () {
      const reponse = '''
Voici le ticket :
```json
{"commerce": "Carrefour", "total": 47.35}
```
Merci !
''';
      expect(
        extraireJson(reponse),
        '{"commerce": "Carrefour", "total": 47.35}',
      );
    });

    test('refuse une réponse sans objet JSON', () {
      expect(() => extraireJson('aucun ticket'), throwsFormatException);
      expect(() => extraireJson('{'), throwsFormatException);
      expect(() => extraireJson('}'), throwsFormatException);
    });
  });
}
