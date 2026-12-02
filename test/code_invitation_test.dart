import 'dart:math';

import 'package:depenses_partagees/services/code_invitation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le code a la bonne longueur et les caractères autorisés', () {
    for (var i = 0; i < 200; i++) {
      final code = genererCodeInvitation();

      expect(code.length, longueurCodeInvitation);
      expect(codeInvitationValide(code), isTrue);
      // Caractères ambigus volontairement absents.
      expect(code.contains('O'), isFalse);
      expect(code.contains('I'), isFalse);
      expect(code.contains('0'), isFalse);
      expect(code.contains('1'), isFalse);
    }
  });

  test('même graine, même code (générateur reproductible en test)', () {
    expect(
      genererCodeInvitation(aleatoire: Random(42)),
      genererCodeInvitation(aleatoire: Random(42)),
    );
  });

  test('200 codes générés sont distincts', () {
    final codes = {for (var i = 0; i < 200; i++) genererCodeInvitation()};
    expect(codes.length, 200);
  });

  test('normaliserCode enlève les espaces et passe en majuscules', () {
    expect(normaliserCode('  k7m 2qp '), 'K7M2QP');
    expect(normaliserCode('\tk7m2qp\n'), 'K7M2QP');
  });

  test('codeInvitationValide refuse les codes mal formés', () {
    expect(codeInvitationValide('K7M2QP'), isTrue);
    expect(codeInvitationValide('K7M2Q'), isFalse);
    expect(codeInvitationValide('K7M2QPO'), isFalse);
    expect(codeInvitationValide('k7m2qp'), isFalse);
    expect(codeInvitationValide('K7M2Q1'), isFalse);
    expect(codeInvitationValide(''), isFalse);
  });
}
