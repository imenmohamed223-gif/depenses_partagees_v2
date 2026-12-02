/// Conversions de dates entre Firestore et Dart.
///
/// Firestore stocke les dates en ISO 8601 UTC avec une précision fixe à la
/// milliseconde : toutes les chaînes ont donc la même longueur et restent
/// triables comme du texte (`orderBy('date')`).
library;

/// Écrit [date] en ISO 8601 UTC, à la milliseconde.
String dateVersIso(DateTime date) {
  final utc = date.toUtc();
  final millisecondes = DateTime.fromMillisecondsSinceEpoch(
    utc.millisecondsSinceEpoch,
    isUtc: true,
  );
  return millisecondes.toIso8601String();
}

/// Relit une date écrite par [dateVersIso], en heure locale.
///
/// Accepte aussi un [DateTime] ou des millisecondes (anciens documents). Une
/// valeur absente ou illisible retombe sur maintenant : l'écran affiche la
/// dépense et l'utilisateur peut la corriger, plutôt qu'une erreur bloquante.
DateTime dateDepuisIso(Object? valeur) {
  if (valeur is DateTime) return valeur.toLocal();
  if (valeur is String && valeur.isNotEmpty) {
    final date = DateTime.tryParse(valeur);
    if (date != null) return date.toLocal();
  }
  if (valeur is int) return DateTime.fromMillisecondsSinceEpoch(valeur);
  return DateTime.now();
}

/// Date courte pour l'interface : « 05/03/2026 ».
String dateCourte(DateTime date) {
  final jour = date.day.toString().padLeft(2, '0');
  final mois = date.month.toString().padLeft(2, '0');
  return '$jour/$mois/${date.year}';
}
