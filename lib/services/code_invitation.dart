import 'dart:math';

/// Caractères autorisés dans un code d'invitation.
///
/// On retire les caractères ambigus à l'oral ou à la saisie : O/0, I/1 et L.
const String alphabetInvitation = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Longueur d'un code d'invitation.
const int longueurCodeInvitation = 6;

/// Génère un code aléatoire, par exemple « K7M2QP ».
///
/// [aleatoire] sert aux tests : on peut passer un `Random` avec une graine fixe.
String genererCodeInvitation({Random? aleatoire}) {
  final hasard = aleatoire ?? Random.secure();
  return List.generate(
    longueurCodeInvitation,
    (_) => alphabetInvitation[hasard.nextInt(alphabetInvitation.length)],
  ).join();
}

/// Nettoie une saisie utilisateur : espaces retirés, lettres en majuscules.
String normaliserCode(String saisie) {
  return saisie.replaceAll(RegExp(r'\s+'), '').toUpperCase();
}

/// Vrai si [code] a exactement la bonne longueur et les bons caractères.
bool codeInvitationValide(String code) {
  final motif = RegExp('^[$alphabetInvitation]{$longueurCodeInvitation}\$');
  return motif.hasMatch(code);
}
