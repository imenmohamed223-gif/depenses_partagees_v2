/// Modèles purs de lecture d'un ticket de caisse par l'IA.
///
/// Aucun appel réseau ici : le service d'IA transforme la réponse JSON en
/// [TicketLu], puis ce fichier vérifie les champs et convertit tous les montants
/// en millimes. Il se teste donc sans Firebase ni émulateur.
library;

import '../utils/money.dart';
import 'modeles.dart';

/// Libellés affichés pour les champs que l'IA n'a pas lus avec certitude.
const Map<String, String> libellesChampsTicket = {
  'commerce': 'commerce',
  'date': 'date',
  'total': 'total',
  'devise': 'devise',
  'categorie': 'catégorie',
  'lignes': 'lignes d’achat',
};

/// Une ligne lue sur le ticket (un article et son montant en millimes).
class LigneTicket {
  const LigneTicket({required this.libelle, required this.montant});

  final String libelle;
  final int montant;
}

/// Ticket lu par l'IA, après vérification et conversion en millimes.
///
/// [champsDouteux] contient les codes des champs à faire vérifier par
/// l'utilisateur : `commerce`, `date`, `total`, `devise`, `categorie`, `lignes`.
class TicketLu {
  TicketLu({
    required this.commerce,
    required this.date,
    required this.total,
    this.devise = deviseParDefaut,
    required this.categorie,
    required List<LigneTicket> lignes,
    Iterable<String> champsDouteux = const [],
  }) : lignes = List.unmodifiable(lignes),
       champsDouteux = Set.unmodifiable(champsDouteux),
       assert(total > 0, 'Le total doit être strictement positif');

  final String commerce;
  final DateTime date;
  final int total;
  final String devise;
  final String categorie;
  final List<LigneTicket> lignes;
  final Set<String> champsDouteux;

  /// Somme des lignes, en millimes.
  int get sommeLignes =>
      lignes.fold(0, (somme, ligne) => somme + ligne.montant);

  /// Écart entre la somme des lignes et le total : 0 si le ticket est cohérent.
  ///
  /// Un écart positif signifie que les lignes dépassent le total ; un écart
  /// négatif signifie qu'il manque des lignes.
  int get ecartLignes => sommeLignes - total;

  /// Vrai si la somme des lignes correspond exactement au total.
  bool get coherent => ecartLignes == 0;

  /// Vrai si au moins un champ doit être vérifié par l'utilisateur.
  bool get aDesDoutes => champsDouteux.isNotEmpty;

  /// Libellé lisible de la catégorie (« courses » -> « Courses »).
  String get libelleCategorie => libellesCategories[categorie] ?? categorie;

  /// Liste lisible des champs douteux, pour les messages d'interface.
  String get doutesLisibles => champsDouteux
      .map((code) => libellesChampsTicket[code] ?? code)
      .join(', ');

  /// Construit un ticket à partir de l'objet JSON renvoyé par l'IA.
  ///
  /// Les champs secondaires absents ou invalides sont remplacés par une valeur
  /// sûre et signalés dans [champsDouteux]. Le total, lui, est indispensable :
  /// une [FormatException] est levée s'il manque ou s'il n'est pas positif.
  factory TicketLu.depuisJson(
    Map<String, dynamic> json, {
    DateTime? maintenant,
  }) {
    final reference = maintenant ?? DateTime.now();
    final doutes = <String>{};

    var commerce = json['commerce'] is String
        ? (json['commerce'] as String).trim()
        : '';
    if (commerce.isEmpty) {
      commerce = 'Ticket de caisse';
      doutes.add('commerce');
    } else if (commerce.length > 120) {
      commerce = commerce.substring(0, 120).trim();
      doutes.add('commerce');
    }

    var date = _dateValide(json['date'], reference);
    if (date == null) {
      date = DateTime(reference.year, reference.month, reference.day);
      doutes.add('date');
    } else if (reference.difference(date).inDays > 365) {
      // Un ticket de plus d'un an est rare : c'est souvent l'année qui a été
      // mal lue (ex. 2024 au lieu de 2026). On garde la date, à vérifier.
      doutes.add('date');
    }

    final total = millimesDepuisValeur(json['total']);
    if (total == null || total <= 0) {
      throw const FormatException('Le total du ticket est absent ou invalide.');
    }

    var devise = json['devise'] is String
        ? (json['devise'] as String).trim().toUpperCase()
        : '';
    if (devise != 'TND' && devise != 'DT') doutes.add('devise');
    devise = deviseParDefaut;

    final categorieLue = json['categorie'] is String
        ? (json['categorie'] as String).trim()
        : '';
    final categorie = categorieValide(categorieLue) ? categorieLue : 'autre';
    if (!categorieValide(categorieLue)) doutes.add('categorie');

    final lignes = <LigneTicket>[];
    final lignesBrutes = json['lignes'];
    if (lignesBrutes is List) {
      for (final brute in lignesBrutes) {
        if (brute is! Map) {
          doutes.add('lignes');
          continue;
        }
        final libelleBrut = brute['libelle'];
        var libelle = libelleBrut is String ? libelleBrut.trim() : '';
        final montant = millimesDepuisValeur(brute['montant']);
        if (libelle.isEmpty || montant == null || montant < 0) {
          doutes.add('lignes');
          continue;
        }
        if (libelle.length > 120) {
          libelle = libelle.substring(0, 120).trim();
          doutes.add('lignes');
        }
        lignes.add(LigneTicket(libelle: libelle, montant: montant));
      }
    } else {
      doutes.add('lignes');
    }

    final somme = lignes.fold(0, (total, ligne) => total + ligne.montant);
    if (lignes.isEmpty || somme != total) doutes.add('lignes');

    return TicketLu(
      commerce: commerce,
      date: date,
      total: total,
      categorie: categorie,
      lignes: lignes,
      champsDouteux: doutes,
    );
  }
}

/// Convertit une valeur JSON en millimes.
///
/// Accepte un nombre (`47.35` -> 47350) ou une chaîne (`"47,350"` -> 47350).
/// La conversion passe par trois décimales pour éviter les erreurs d'arrondi
/// des nombres flottants.
int? millimesDepuisValeur(Object? valeur) {
  if (valeur is num) {
    if (!valeur.isFinite) return null;
    try {
      return parseMillimes(valeur.toStringAsFixed(3));
    } on UnsupportedError {
      // Valeur trop grande pour toStringAsFixed : ce n'est pas un montant.
      return null;
    }
  }
  if (valeur is String) {
    final nettoyee = valeur
        .trim()
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('\u00A0', '');
    return parseMillimes(nettoyee);
  }
  return null;
}

/// Lit une date `AAAA-MM-JJ` valide, non future et postérieure à 2000.
DateTime? _dateValide(Object? valeur, DateTime maintenant) {
  if (valeur is! String) return null;
  final date = DateTime.tryParse(valeur.trim());
  if (date == null) return null;

  final locale = date.toLocal();
  final jour = DateTime(locale.year, locale.month, locale.day);
  final aujourdHui = DateTime(
    maintenant.year,
    maintenant.month,
    maintenant.day,
  );
  if (jour.isAfter(aujourdHui) || jour.year < 2000) return null;
  return jour;
}
