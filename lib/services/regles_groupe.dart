/// Règles métier des groupes, indépendantes de Firebase donc testables.
library;

/// Longueur maximale d'un nom de groupe.
const int longueurMaxNomGroupe = 60;

/// Message d'erreur si [nom] est invalide, sinon `null`.
String? validerNomGroupe(String nom) {
  final propre = nom.trim();
  if (propre.isEmpty) return 'Donnez un nom au groupe.';
  if (propre.length > longueurMaxNomGroupe) {
    return 'Le nom du groupe ne peut pas dépasser '
        '$longueurMaxNomGroupe caractères.';
  }
  return null;
}

/// Un membre ne quitte un groupe que si son solde est nul (cahier des charges).
/// Un membre absent de la table des soldes n'a ni payé ni reçu : solde = 0.
bool peutQuitterGroupe(Map<String, int> soldes, String uid) {
  return (soldes[uid] ?? 0) == 0;
}