import 'package:depenses_partagees/models/modeles.dart';
import 'package:depenses_partagees/widgets/dialogue_invitation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('le dialogue d’invitation s’affiche sans erreur de mise en page',
      (tester) async {
    final groupe = Groupe(
      id: 'AB12CD',
      nom: 'Colocation',
      createur: 'u1',
      membres: const ['u1'],
      creeLe: DateTime(2026, 11, 19),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => afficherInvitation(context, groupe),
              child: const Text('Inviter'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Inviter'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Inviter des amis'), findsOneWidget);
    expect(find.text('AB12CD'), findsOneWidget);
    expect(find.text('Colocation'), findsOneWidget);

    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Inviter des amis'), findsNothing);
  });
}
