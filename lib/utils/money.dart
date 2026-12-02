/// Tous les montants sont des entiers en millimes : 47,350 DT = 47350
library;

/// "12500" -> "12,500" (sans devise), pour préremplir un champ de saisie.
String formatSaisieMontant(int millimes) {
  final negatif = millimes < 0;
  final abs = millimes.abs();
  final dinars = abs ~/ 1000;
  final reste = (abs % 1000).toString().padLeft(3, '0');
  return '${negatif ? '-' : ''}$dinars,$reste';
}

String formatDT(int millimes) => '${formatSaisieMontant(millimes)} DT';

/// "12,500" ou "12.5" -> 12500 ; null si la saisie est invalide
int? parseMillimes(String saisie) {
  final t = saisie.trim().replaceAll(',', '.');
  final m = RegExp(r'^(\d+)(?:\.(\d{1,3}))?$').firstMatch(t);
  if (m == null) return null;
  final dinars = int.parse(m.group(1)!);
  final dec = (m.group(2) ?? '').padRight(3, '0');
  return dinars * 1000 + int.parse(dec);
}

/// 10000 entre 3 -> [3334, 3333, 3333] ; la somme est toujours exacte
List<int> partageEgal(int montant, int nbParticipants) {
  final base = montant ~/ nbParticipants;
  final reste = montant % nbParticipants;
  return List.generate(nbParticipants, (i) => i < reste ? base + 1 : base);
}
