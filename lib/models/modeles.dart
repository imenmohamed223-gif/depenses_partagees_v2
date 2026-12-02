/// Modèles de l'application, stockés dans Cloud Firestore.
///
/// Les montants sont toujours des entiers en millimes : 47,350 DT = 47350.
/// Les dates sont écrites en ISO 8601 UTC dans Firestore puis relues en heure
/// locale. Les modèles restent ainsi du Dart pur : ils se testent sans
/// initialiser Firebase.
library;

import '../utils/dates.dart';

/// Devise par défaut d'un groupe : dinar tunisien.
const String deviseParDefaut = 'TND';

/// Catégories autorisées : code stocké dans Firestore -> libellé affiché.
const Map<String, String> libellesCategories = {
  'courses': 'Courses',
  'restauration': 'Restauration',
  'transport': 'Transport',
  'logement': 'Logement',
  'factures': 'Factures',
  'loisirs': 'Loisirs',
  'autre': 'Autre',
};

/// Vrai si [categorie] fait partie des catégories autorisées.
bool categorieValide(String categorie) =>
    libellesCategories.containsKey(categorie);

/// Un groupe de dépenses partagées.
///
/// [id] est aussi le code d'invitation du groupe : il vaut la chaîne vide tant
/// que le document n'a pas encore été créé.
class Groupe {
  final String id;
  final String nom;
  final String devise;
  final String createur;
  final List<String> membres;
  final DateTime creeLe;

  /// Un groupe archivé reste consultable, mais on n'y ajoute plus de dépense.
  final bool archive;

  Groupe({
    this.id = '',
    required this.nom,
    this.devise = deviseParDefaut,
    required this.createur,
    required this.membres,
    required this.creeLe,
    this.archive = false,
  });

  /// Vrai si [uid] est membre du groupe.
  bool estMembre(String uid) => membres.contains(uid);

  /// Vrai si [uid] a créé le groupe.
  bool estCreateur(String uid) => createur == uid;

  /// Code à partager pour inviter un ami (l'identifiant est le code).
  String get codeInvitation => id;

  /// Copie avec [uid] ajouté aux membres, sans doublon.
  Groupe avecMembre(String uid) {
    if (estMembre(uid)) return this;
    return copyWith(membres: [...membres, uid]);
  }

  /// Copie sans [uid], sans erreur s'il n'était pas membre.
  Groupe sansMembre(String uid) {
    return copyWith(membres: membres.where((membre) => membre != uid).toList());
  }

  Groupe copyWith({
    String? id,
    String? nom,
    String? devise,
    String? createur,
    List<String>? membres,
    DateTime? creeLe,
    bool? archive,
  }) {
    return Groupe(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      devise: devise ?? this.devise,
      createur: createur ?? this.createur,
      membres: membres ?? this.membres,
      creeLe: creeLe ?? this.creeLe,
      archive: archive ?? this.archive,
    );
  }

  /// Forme stockée dans Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'devise': devise,
      'createur': createur,
      'membres': List<String>.from(membres),
      'creeLe': dateVersIso(creeLe),
      'archive': archive,
    };
  }

  factory Groupe.fromMap(Map<String, dynamic> map) {
    return Groupe(
      id: map['id'] as String? ?? '',
      nom: map['nom'] as String? ?? '',
      devise: map['devise'] as String? ?? deviseParDefaut,
      createur: map['createur'] as String? ?? '',
      membres:
          (map['membres'] as List?)
              ?.map((membre) => membre as String)
              .toList() ??
          const [],
      creeLe: dateDepuisIso(map['creeLe']),
      archive: map['archive'] as bool? ?? false,
    );
  }
}

/// Une dépense : montant en millimes, payée par [payeur], répartie entre les
/// membres dans [parts] (uid -> millimes).
///
/// [auteur] est le membre qui a créé la dépense : lui seul peut la modifier ou
/// la supprimer. [id] vaut la chaîne vide tant que le document n'existe pas.
class Depense {
  final String id;
  final String groupeId;
  final String libelle;
  final int montant;
  final String payeur;
  final Map<String, int> parts;
  final String categorie;
  final DateTime date;
  final String auteur;

  Depense({
    this.id = '',
    this.groupeId = '',
    this.libelle = '',
    required this.montant,
    required this.payeur,
    required this.parts,
    this.categorie = 'autre',
    required this.date,
    this.auteur = '',
  }) : assert(montant > 0, 'Le montant doit être strictement positif'),
       assert(
         parts.values.every((part) => part >= 0),
         'Une part ne peut pas être négative',
       ),
       assert(
         parts.values.fold(0, (total, part) => total + part) == montant,
         'La somme des parts doit être égale au montant',
       );

  /// Total des parts, utile pour vérifier l'invariant avant l'enregistrement.
  int get totalParts => parts.values.fold(0, (total, part) => total + part);

  /// Vrai si la somme des parts est exactement le montant.
  bool get partsEquilibrees => totalParts == montant;

  /// Libellé lisible de la catégorie (« courses » -> « Courses »).
  String get libelleCategorie => libellesCategories[categorie] ?? categorie;

  Depense copyWith({
    String? id,
    String? groupeId,
    String? libelle,
    int? montant,
    String? payeur,
    Map<String, int>? parts,
    String? categorie,
    DateTime? date,
    String? auteur,
  }) {
    return Depense(
      id: id ?? this.id,
      groupeId: groupeId ?? this.groupeId,
      libelle: libelle ?? this.libelle,
      montant: montant ?? this.montant,
      payeur: payeur ?? this.payeur,
      parts: parts ?? this.parts,
      categorie: categorie ?? this.categorie,
      date: date ?? this.date,
      auteur: auteur ?? this.auteur,
    );
  }

  /// Forme stockée dans Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupeId': groupeId,
      'libelle': libelle,
      'montant': montant,
      'payeur': payeur,
      'parts': Map<String, int>.from(parts),
      'categorie': categorie,
      'date': dateVersIso(date),
      'auteur': auteur,
    };
  }

  factory Depense.fromMap(Map<String, dynamic> map) {
    final categorie = map['categorie'] as String? ?? 'autre';
    final parts = (map['parts'] as Map?) ?? const {};

    return Depense(
      id: map['id'] as String? ?? '',
      groupeId: map['groupeId'] as String? ?? '',
      libelle: map['libelle'] as String? ?? '',
      montant: (map['montant'] as num?)?.toInt() ?? 0,
      payeur: map['payeur'] as String? ?? '',
      parts: parts.map(
        (uid, part) => MapEntry(uid as String, (part as num).toInt()),
      ),
      categorie: categorieValide(categorie) ? categorie : 'autre',
      date: dateDepuisIso(map['date']),
      auteur: map['auteur'] as String? ?? '',
    );
  }
}

/// Un remboursement effectué : [de] a payé [montant] millimes à [a].
///
/// [auteur] est le membre qui a enregistré le remboursement : lui seul peut le
/// supprimer s'il s'est trompé. Un remboursement ne se modifie jamais : on le
/// supprime et on le recrée.
class Remboursement {
  final String id;
  final String groupeId;
  final String de;
  final String a;
  final int montant;
  final String auteur;
  final DateTime date;

  Remboursement({
    this.id = '',
    this.groupeId = '',
    required this.de,
    required this.a,
    required this.montant,
    this.auteur = '',
    required this.date,
  }) : assert(montant > 0, 'Le montant doit être strictement positif'),
       assert(de != a, 'On ne se rembourse pas soi-même');

  Remboursement copyWith({
    String? id,
    String? groupeId,
    String? de,
    String? a,
    int? montant,
    String? auteur,
    DateTime? date,
  }) {
    return Remboursement(
      id: id ?? this.id,
      groupeId: groupeId ?? this.groupeId,
      de: de ?? this.de,
      a: a ?? this.a,
      montant: montant ?? this.montant,
      auteur: auteur ?? this.auteur,
      date: date ?? this.date,
    );
  }

  /// Forme stockée dans Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupeId': groupeId,
      'de': de,
      'a': a,
      'montant': montant,
      'auteur': auteur,
      'date': dateVersIso(date),
    };
  }

  factory Remboursement.fromMap(Map<String, dynamic> map) {
    return Remboursement(
      id: map['id'] as String? ?? '',
      groupeId: map['groupeId'] as String? ?? '',
      de: map['de'] as String? ?? '',
      a: map['a'] as String? ?? '',
      montant: (map['montant'] as num?)?.toInt() ?? 0,
      auteur: map['auteur'] as String? ?? '',
      date: dateDepuisIso(map['date']),
    );
  }
}

/// Un virement proposé : [de] doit [montant] à [a].
class Virement {
  final String de;
  final String a;
  final int montant;

  const Virement({required this.de, required this.a, required this.montant});
}
