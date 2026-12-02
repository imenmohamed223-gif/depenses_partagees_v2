/// Agrégations pures utilisées par l'onglet Statistiques (F8).
///
/// Aucune dépendance à Flutter ni à Firebase : ces fonctions se testent seules.
library;

import '../models/modeles.dart';

/// Total des dépenses d'un mois précis.
class TotalMois {
  const TotalMois({
    required this.annee,
    required this.mois,
    required this.total,
  });

  final int annee;

  /// Numéro du mois, de 1 (janvier) à 12 (décembre).
  final int mois;

  /// Total en millimes.
  final int total;

  /// Clé triable, par exemple `2026-03`.
  String get cle => '$annee-${mois.toString().padLeft(2, '0')}';
}

/// Résultat des agrégations d'une liste de dépenses.
class StatistiquesDepenses {
  const StatistiquesDepenses({
    required this.total,
    required this.nombre,
    required this.parCategorie,
    required this.parMois,
  });

  /// Somme de toutes les dépenses, en millimes.
  final int total;

  /// Nombre de dépenses prises en compte.
  final int nombre;

  /// Total par code de catégorie, catégories vides comprises (valeur 0).
  final Map<String, int> parCategorie;

  /// Totaux mensuels, du plus ancien au plus récent.
  final List<TotalMois> parMois;

  /// Dépense moyenne, en millimes (division entière).
  int get moyenne => nombre == 0 ? 0 : total ~/ nombre;

  /// Catégories ayant au moins une dépense, de la plus grosse à la plus petite.
  List<MapEntry<String, int>> get categoriesTriees {
    final entrees = parCategorie.entries
        .where((entree) => entree.value > 0)
        .toList();
    entrees.sort((a, b) => b.value.compareTo(a.value));
    return entrees;
  }
}

/// Calcule les totaux par catégorie et par mois.
StatistiquesDepenses calculerStatistiques(List<Depense> depenses) {
  final parCategorie = <String, int>{
    for (final categorie in libellesCategories.keys) categorie: 0,
  };
  final parMois = <String, TotalMois>{};
  var total = 0;

  for (final depense in depenses) {
    total += depense.montant;
    parCategorie[depense.categorie] =
        (parCategorie[depense.categorie] ?? 0) + depense.montant;

    final date = depense.date.toLocal();
    final cle = '${date.year}-${date.month.toString().padLeft(2, '0')}';
    final existant = parMois[cle];
    parMois[cle] = TotalMois(
      annee: date.year,
      mois: date.month,
      total: (existant?.total ?? 0) + depense.montant,
    );
  }

  final mois = parMois.values.toList()
    ..sort((a, b) {
      final comparaisonAnnee = a.annee.compareTo(b.annee);
      if (comparaisonAnnee != 0) return comparaisonAnnee;
      return a.mois.compareTo(b.mois);
    });

  return StatistiquesDepenses(
    total: total,
    nombre: depenses.length,
    parCategorie: parCategorie,
    parMois: mois,
  );
}

const List<String> _moisCourts = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

/// Libellé court d'un mois (1 -> « janv. »), utile pour les graphiques.
String libelleMoisCourt(int mois) {
  if (mois < 1 || mois > 12) return '';
  return _moisCourts[mois - 1];
}
