# Dépenses partagées

## Application mobile de gestion de dépenses entre colocataires, amis et voyageurs

**Rapport technique — version condensée « cœur technique »**

**Rapport de projet — Mini-projet 7**

---

| | |
|---|---|
| **Établissement** | ISAE Gafsa — Université de Gafsa |
| **Département** | Informatique de Gestion |
| **Module** | Mini-projet 7 |
| **Année universitaire** | 2026 / 2027 |
| **Réalisé par** | ........................................................ |
| **Encadré par** | ........................................................ |
| **Technologies** | Flutter, Dart, Firebase (Auth, Firestore, AI Logic, App Check) |
| **Version analysée** | `depenses_partagees` 1.0.0+1 |
| **Environnement vérifié** | Flutter 3.50.0 stable — Dart 3.14.0 |
| **Date du rapport** | 18 novembre 2026 |

<br>

> **Note de méthode.** Ce document est la version condensée du rapport complet. Il se limite
> au **cœur technique** : conception (chapitre 4), architecture (6), base de données Firestore
> (7), réalisation (8), sécurité (10) et tests (11), suivis de la conclusion. Les chapitres
> d'étude de l'existant, de technologies, de présentation des interfaces et les annexes du
> rapport complet ont été volontairement omis. Toutes les affirmations décrivent le
> comportement réel du code : 36 fichiers Dart dans `lib/` (5 336 lignes), 10 fichiers de
> tests (826 lignes), `firestore.rules`, `pubspec.yaml`, `pubspec.lock`. Vérifications
> rappelées : **73 tests unitaires réussis**, `flutter analyze` ne remonte que 17 `info`
> (`deprecated_member_use` sur l'import Material), Flutter 3.50.0 / Dart 3.14.0.

---

## Table des matières

1. Introduction — 2. Conception — 3. Architecture de l'application —
4. Base de données Firestore — 5. Réalisation, fonctionnalité par fonctionnalité —
6. Sécurité — 7. Tests effectués et difficultés rencontrées — 8. Conclusion générale —
9. Éléments non trouvés dans le code — 10. Aperçus de l'interface (captures d'écran).

---

# 1. Introduction

## 1.1 Contexte et problématique

Les dépenses collectives sont une réalité quotidienne : en colocation, un colocataire achète
les produits d'entretien, un autre règle la facture d'électricité, un troisième avance le
repas commun ; en voyage, le carburant et le logement sont payés à tour de rôle. Tant que le
groupe est petit, la mémoire suffit. Dès que les dépenses s'accumulent sur plusieurs
semaines, le calcul mental devient fragile et les messages dispersés dans les groupes de
discussion ne permettent aucune vision globale.

**Dépenses partagées** est une application mobile, développée avec Flutter et Firebase, qui
centralise les dépenses d'un groupe, calcule automatiquement les soldes et propose les
virements nécessaires pour rembourser chacun. La problématique traitée est la suivante :

> Comment permettre à un groupe de personnes de suivre simplement des dépenses communes,
> de répartir chaque montant de façon exacte et équitable, et de savoir à tout moment qui
> doit combien à qui, sans calcul manuel et sans contestation possible ?

Elle se décompose en quatre difficultés : **l'exactitude monétaire** (47,350 DT partagé en
trois ne donne pas un nombre entier de millimes, et les flottants accumulent les erreurs —
le code cite l'exemple `0.1 + 0.2 != 0.3`), **la traçabilité** (qui a payé, qui a saisi,
quand, comment c'est réparti), **la confiance** (empêcher la modification des dépenses
d'autrui côté serveur) et **la saisie** (accélérer la saisie par photo de ticket sans jamais
imposer une valeur erronée).

## 1.2 Objectifs

Les objectifs, tels qu'ils ressortent du code réalisé, sont les suivants.

| Réf. | Objectif | Traduction dans le code |
|---|---|---|
| O1 | Authentifier les utilisateurs et protéger l'accès aux données | `AuthService`, `SessionProvider`, règles `users` et `groupes` |
| O2 | Créer des groupes et inviter des membres simplement | Code à 6 caractères généré côté client, QR code, adhésion par code |
| O3 | Enregistrer des dépenses complètes | `Depense` (libellé, montant, payeur, parts, catégorie, date, auteur) |
| O4 | Répartir un montant sans perte d'un seul millime | `partageEgal`, répartition personnalisée, contrôle de somme |
| O5 | Calculer les soldes de chaque membre | `calculerSoldes`, onglet Soldes, solde affiché dès la liste des groupes |
| O6 | Proposer les remboursements nécessaires | `calculerVirements`, onglet Remboursements |
| O7 | Suivre les remboursements effectués | Collection `remboursements`, historique horodaté |
| O8 | Fournir des statistiques utiles | `calculerStatistiques`, diagrammes `fl_chart` |
| O9 | Accélérer la saisie par lecture de ticket | `LectureTicketService`, schéma JSON, écran de vérification |
| O10 | Garantir la qualité et la maintenabilité | Séparation en couches, 73 tests unitaires, analyse statique |

---

# 2. Conception

## 2.1 Diagramme de cas d'utilisation

Le diagramme suivant précise les relations entre les cas d'utilisation du système.

```mermaid
flowchart TD
    A["S'authentifier"] --> B["Consulter ses groupes"]
    B --> C["Créer un groupe"]
    B --> D["Rejoindre un groupe"]
    D --> D1["Saisir un code"]
    D --> D2["Scanner un QR code"]
    C --> E["Inviter"]
    E --> E1["Afficher le code"]
    E --> E2["Afficher le QR code"]
    B --> F["Ouvrir un groupe"]
    F --> G["Consulter les dépenses"]
    F --> H["Consulter les soldes"]
    F --> I["Consulter les remboursements"]
    F --> J["Consulter les statistiques"]
    F --> K["Ajouter une dépense"]
    K --> K1["Saisie manuelle"]
    K --> K2["Lecture de ticket par IA"]
    K2 --> K3["Vérifier et corriger"]
    G --> L["Modifier ou supprimer"]
    I --> M["Enregistrer un remboursement"]
```

## 2.2 Diagramme de classes

Le diagramme représente les classes porteuses de la logique métier, leurs attributs, leurs
relations, ainsi que les dépôts et services qui structurent les dépendances.

```mermaid
classDiagram
    class Groupe {
        +String id
        +String nom
        +String devise
        +String createur
        +List~String~ membres
        +DateTime creeLe
        +bool archive
        +estMembre(uid) bool
        +estCreateur(uid) bool
        +codeInvitation String
        +avecMembre(uid) Groupe
        +sansMembre(uid) Groupe
        +toMap() Map
        +fromMap(map) Groupe
    }

    class Depense {
        +String id
        +String groupeId
        +String libelle
        +int montant
        +String payeur
        +Map~String,int~ parts
        +String categorie
        +DateTime date
        +String auteur
        +totalParts int
        +partsEquilibrees bool
        +toMap() Map
        +fromMap(map) Depense
    }

    class Remboursement {
        +String id
        +String groupeId
        +String de
        +String a
        +int montant
        +String auteur
        +DateTime date
        +toMap() Map
        +fromMap(map) Remboursement
    }

    class Virement {
        +String de
        +String a
        +int montant
    }

    class TicketLu {
        +String commerce
        +DateTime date
        +int total
        +String devise
        +String categorie
        +List~LigneTicket~ lignes
        +Set~String~ champsDouteux
        +sommeLignes int
        +ecartLignes int
        +coherent bool
        +depuisJson(json) TicketLu
    }

    class LigneTicket {
        +String libelle
        +int montant
    }

    class GroupeRepository {
        +mesGroupes(uid) Stream
        +observerGroupe(id) Stream
        +creerGroupe(nom, createur) Groupe
        +rejoindreGroupe(code, uid) Groupe
        +renommerGroupe(id, nom)
        +changerArchivage(id, archive)
        +quitterGroupe(id, uid)
        +supprimerGroupe(id)
    }

    class DepenseRepository {
        +observerDepenses(id) Stream
        +ajouter(depense) Depense
        +modifier(depense)
        +supprimer(id, depenseId)
    }

    class RemboursementRepository {
        +observerRemboursements(id) Stream
        +ajouter(remboursement) Remboursement
        +supprimer(id, remboursementId)
    }

    class LectureTicketService {
        +String modele
        +String consigne
        +lireTicket(image, mimeType) TicketLu
    }

    Groupe "1" --> "0..*" Depense : contient
    Groupe "1" --> "0..*" Remboursement : contient
    Depense --> Virement : "soldes puis virements"
    Remboursement --> Virement : "compense"
    TicketLu "1" *-- "0..*" LigneTicket : compose
    LectureTicketService ..> TicketLu : produit
    GroupeRepository ..> Groupe
    DepenseRepository ..> Depense
    RemboursementRepository ..> Remboursement
```

**Lecture du diagramme.** `Groupe`, `Depense` et `Remboursement` sont des modèles purs : ils
ne connaissent ni Flutter ni Firebase et se sérialisent avec `toMap()` / `fromMap()`. Les
dépôts traduisent ces modèles en documents Firestore. `LectureTicketService` produit un
`TicketLu`, qui compose des `LigneTicket`. `Virement` n'est jamais stocké : il est calculé à
la volée à partir des soldes.

## 2.3 Diagrammes de séquence

**Authentification.** L'écran ne décide pas lui-même de la navigation : il appelle le
service, puis `SessionProvider` réagit au flux `authStateChanges` et reconstruit `MonApp`.

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant A as AuthScreen
    participant SP as SessionProvider
    participant S as AuthService
    participant FA as Firebase Auth
    participant FS as Firestore

    U->>A: saisit nom, e-mail, mot de passe
    A->>A: validation du formulaire
    A->>S: inscrire(nom, email, motDePasse)
    S->>FA: createUserWithEmailAndPassword
    FA-->>S: UserCredential
    S->>FA: updateDisplayName(nom)
    S->>FS: set users/{uid} {nom, email, creeLe}
    FS-->>S: accusé d'écriture
    S-->>A: retour
    FA-->>SP: authStateChanges(user)
    SP->>SP: _utilisateur = user, _initialise = true
    SP-->>A: notifyListeners()
    A-->>U: MonApp affiche AccueilScreen
```

**Ajout d'une dépense.** L'écran construit le modèle, contrôle la somme des parts, puis le
dépôt refait le contrôle avant l'écriture ; Firestore rediffuse ensuite le changement.

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant G as GroupeDetailScreen
    participant N as NouvelleDepenseScreen
    participant NM as NomsMembres
    participant D as DepenseRepository
    participant FS as Firestore

    U->>G: appuie sur « Dépense »
    G->>N: push(New, groupe)
    N->>NM: charge les noms des membres
    NM-->>N: map uid → nom
    U->>N: libellé, montant, payeur, participants
    N->>N: _partsActuelles() + aperçu
    U->>N: valide
    N->>N: contrôle montant, participants, somme des parts
    N->>D: ajouter(Depense)
    D->>D: contrôle partsEquilibrees
    D->>FS: set groupes/{id}/depenses/{autoId}
    FS-->>D: OK
    D-->>N: dépense complétée
    N-->>G: pop()
    FS-->>G: snapshot temps réel
    G->>G: recalcul des soldes et réaffichage
```

**Lecture d'un ticket par IA.** Aucun document Firestore n'est écrit pendant la lecture : la
photo et le JSON restent en mémoire, et seule la dépense finale, après validation humaine,
est persistée.

```mermaid
sequenceDiagram
    autonumber
    actor U as Utilisateur
    participant N as NouvelleDepenseScreen
    participant I as image_ticket.dart
    participant L as LectureTicketService
    participant AI as Firebase AI Logic
    participant G as Gemini 2.5 Flash
    participant V as VerificationTicketScreen

    U->>N: « Scanner un ticket »
    N->>U: choix photo ou galerie
    U-->>N: XFile
    N->>I: preparerImageTicket(fichier)
    I->>I: compression JPEG 1280 px, qualité 80
    I-->>N: octets + mimeType
    N->>L: lireTicket(octets, mimeType)
    L->>AI: generativeModel(schema, temperature 0.1)
    L->>G: generateContent(texte + image)
    G-->>L: JSON
    L->>L: extraireJson + jsonDecode
    L->>L: TicketLu.depuisJson (validation)
    L-->>N: TicketLu
    N->>V: push(photo, ticket)
    U->>V: vérifie, corrige ou confirme l'écart
    V-->>N: ResultatTicket
    N->>N: _appliquerTicket()
    U->>N: enregistre la dépense
```

## 2.4 Modèle logique des données

- Un **utilisateur** (`users/{uid}`) possède un nom et un e-mail.
- Un **groupe** (`groupes/{code}`) possède un créateur et une liste de membres (uids).
- Un **groupe** contient deux sous-collections : `depenses` et `remboursements`.
- Une **dépense** référence un payeur (uid) et une map de parts (uid → millimes).
- Un **remboursement** référence un débiteur (`de`), un créancier (`a`) et un montant.

Les relations sont portées par des identifiants (uid, code de groupe) et non par des
références Firestore typées : les règles de sécurité comparent ainsi directement
`request.auth.uid` aux champs.

---

# 3. Architecture de l'application

## 3.1 Principe en couches

L'application suit une architecture en couches inspirée de la séparation
« présentation / domaine / données ». Le principe est simple : **un écran ne parle jamais
directement à Firebase**. Il utilise des dépôts (`repositories`) pour les données et des
services (`services`) pour la logique métier ; les modèles (`models`) et les utilitaires
(`utils`) sont du Dart pur, testable sans émulateur.

```
┌──────────────────────────────────────────────────────────┐
│  Couche présentation                                      │
│  screens/  +  widgets/                                    │
│  Affichage, navigation, formulaires, états locaux         │
└───────────────┬──────────────────────────────────────────┘
                │ appels de méthodes
┌───────────────▼──────────────────────────────────────────┐
│  Couche données                                           │
│  repositories/  (Groupe, Depense, Remboursement, User)    │
│  Streams Firestore, écritures, validations d'entrée       │
└───────────────┬──────────────────────────────────────────┘
                │ SDK Firebase
┌───────────────▼──────────────────────────────────────────┐
│  Firebase : Auth, Firestore, AI Logic, App Check          │
└──────────────────────────────────────────────────────────┘

        Couche domaine transversale (Dart pur)
        services/calcul.dart · statistiques.dart · money.dart
        models/ · code_invitation.dart · regles_groupe.dart
```

Cette organisation se vérifie : aucun fichier de `lib/screens/` ni de `lib/widgets/`
n'importe `cloud_firestore`, `firebase_auth`, `firebase_core` ou `firebase_ai`. Les seuls
points d'entrée Firebase sont `main.dart`, les dépôts, et les services `auth_service.dart`,
`lecture_ticket.dart` et `app_check_service.dart`.

## 3.2 Arborescence et rôle des fichiers

```
depenses_partagees/
├── lib/
│   ├── main.dart                    (47 l.)   point d'entrée, providers, écran d'accueil
│   ├── firebase_options.dart        (86 l.)   options FlutterFire (Web, Android, iOS…)
│   ├── models/  modeles.dart (306), ticket.dart (203)
│   ├── providers/  session_provider.dart (40)
│   ├── repositories/  groupe (188), depense (73), remboursement (56), utilisateur (54)
│   ├── screens/  auth (214), accueil (310), groupe_detail (476),
│   │             nouvelle_depense (790), verification_ticket (316),
│   │             scanner_invitation (168), profil (115)
│   ├── services/  auth (88), calcul (58), statistiques (119), code_invitation (31),
│   │              regles_groupe (22), erreurs (54), image_ticket (51),
│   │              lecture_ticket (184), app_check_service (53)
│   ├── utils/  money.dart (30), dates.dart (38)
│   └── widgets/  onglet_depenses (157), onglet_soldes (189),
│                 onglet_remboursements (114), onglet_statistiques (321),
│                 solde_groupe (85), noms_membres (55), dialogue_invitation (70),
│                 dialogue_texte (117), etat_vide (58)
├── test/   (10 fichiers, 73 tests)
├── firestore.rules (154 l.), firestore.indexes.json (vide), firebase.json, pubspec.yaml
```

| Couche | Fichiers | Nature |
|---|---|---|
| Modèles | `modeles.dart`, `ticket.dart` | Dart pur : `Groupe`, `Depense`, `Remboursement`, `Virement`, `TicketLu`, `LigneTicket` |
| État global | `session_provider.dart` | `ChangeNotifier` écoutant `authStateChanges` |
| Dépôts | `groupe`, `depense`, `remboursement`, `utilisateur` | Accès Firestore, validations d'entrée |
| Services | `calcul`, `statistiques`, `code_invitation`, `regles_groupe`, `erreurs` | **Purs** (testables sans émulateur) |
| Services | `auth_service`, `image_ticket`, `lecture_ticket`, `app_check_service` | Interfaces Firebase / plateforme |
| Utilitaires | `money.dart`, `dates.dart` | Formatage monétaire, ISO 8601 UTC |

## 3.3 Flux de données et gestion d'état

```mermaid
flowchart LR
    FS[("Firestore")] -->|snapshots| R["GroupeRepository.observerGroupe"]
    R -->|Stream~Groupe?~| S["GroupeDetailScreen"]
    FS -->|snapshots| D["DepenseRepository.observerDepenses"]
    FS -->|snapshots| B["RemboursementRepository.observerRemboursements"]
    D -->|List~Depense~| S
    B -->|List~Remboursement~| S
    S -->|calcul| C["calculerSoldes / calculerVirements"]
    S --> W["OngletSoldes, OngletRemboursements, OngletStatistiques"]
```

Le détail d'implémentation montre un point important : les flux sont créés **une seule
fois** par écran, dans des champs `late final`, et non à chaque `build`.

```dart
// lib/screens/groupe_detail_screen.dart
late final Stream<Groupe?> _groupeStream = _groupes.observerGroupe(widget.groupeId);
late final Stream<List<Depense>> _depensesStream =
    _depenses.observerDepenses(widget.groupeId);
late final Stream<List<Remboursement>> _remboursementsStream =
    _remboursements.observerRemboursements(widget.groupeId);
```

Si ces champs étaient initialisés dans `build`, chaque reconstruction créerait un nouvel
abonnement Firestore (lectures multiples et fuites). Le choix de `late final` garantit un
seul abonnement pour la durée de vie de l'écran.

Le chemin d'écriture suit toujours la même séquence : l'écran construit un modèle, appelle
une méthode de dépôt, le dépôt valide, le SDK écrit, Firestore diffuse le changement, les
`StreamBuilder` reconstruisent l'interface et les soldes sont recalculés. Aucun cache local
de dépenses n'est maintenu : la source de vérité reste Firestore. Seuls les **noms** sont mis
en cache (voir §3.4).

| Portée | Mécanisme | Exemple |
|---|---|---|
| Session globale | `ChangeNotifier` + `provider` | `SessionProvider` |
| Données Firestore | `StreamBuilder` | Listes des groupes, dépenses, remboursements |
| Chargement ponctuel | `FutureBuilder` | Profil, noms des membres |
| Formulaire | `StatefulWidget` + `setState` | Montant, participants, parts |
| Composant isolé | `StatefulWidget` | Filtre de catégorie, scan QR |

## 3.4 Extraits commentés

**Point d'entrée et session** (`lib/main.dart`, `lib/providers/session_provider.dart`).
`main()` initialise Firebase (`Firebase.initializeApp`, qui bloque le démarrage jusqu'à ce que
Firebase soit prêt), appelle `initialiserAppCheck()` — protégé par un `try/catch`, il ne peut
jamais faire échouer le démarrage — puis installe `AuthService` et `SessionProvider` via
`MultiProvider`. Le provider se contente d'écouter `changementsUtilisateur` et de notifier :
il ne contient aucune logique de connexion, ce qui le rend testable. Le drapeau `_initialise`
est essentiel, car `authStateChanges` émet `null` au démarrage avant de connaître l'état réel ;
sans lui, l'application afficherait l'écran de connexion à tort.

**Validation défensive d'un dépôt** (`lib/repositories/depense_repository.dart`).

```dart
Future<Depense> ajouter(Depense depense) async {
  if (depense.groupeId.isEmpty) {
    throw ArgumentError('La dépense doit être rattachée à un groupe.');
  }
  // Filet de sécurité : les `assert` du modèle disparaissent en release.
  if (!depense.partsEquilibrees) {
    throw ArgumentError('La somme des parts doit être égale au montant.');
  }
  final reference = _depenses(depense.groupeId).doc();
  final complete = depense.copyWith(id: reference.id);
  await reference.set(complete.toMap());
  return complete;
}
```

Le modèle `Depense` vérifie l'égalité `somme(parts) == montant` avec un `assert`, mais les
assertions Dart sont supprimées en compilation release : le dépôt répète donc le contrôle
avec une exception réelle. Le document est créé avec `.doc()` (identifiant automatique), puis
l'identifiant est injecté avant `set()`, de sorte que l'objet retourné soit immédiatement
utilisable.

**Cache des noms** (`lib/repositories/utilisateur_repository.dart`). Le cache est `static`
(partagé par tous les écrans) et les uid sont dédupliqués avec `.toSet()`. Les documents
manquants ne sont pas mis en cache. Contrepartie : l'absence d'invalidation — si un
utilisateur change son nom, les autres membres continuent d'afficher l'ancien jusqu'au
redémarrage.

## 3.5 Navigation, erreurs et synthèse

Il n'existe pas de route nommée ni de `go_router` : la navigation repose sur
`Navigator.push(MaterialPageRoute(...))` avec des constructeurs typés (profondeur de trois
niveaux).

| Depuis | Vers | Données transmises |
|---|---|---|
| `AuthScreen` | (automatique) `AccueilScreen` | Session |
| `AccueilScreen` | `GroupeDetailScreen` | `groupeId` |
| `AccueilScreen` | `ScannerInvitationScreen` | aucune ; retourne un `String` |
| `GroupeDetailScreen` | `NouvelleDepenseScreen` | `Groupe`, éventuellement `Depense` |
| `NouvelleDepenseScreen` | `VerificationTicketScreen` | photo (`Uint8List`), `TicketLu` ; retourne `ResultatTicket` |

Trois niveaux d'erreurs coexistent : **formulaire** (validateurs `TextFormField`, `SnackBar`),
**métier** (`ArgumentError`, `GroupeIntrouvableException`, `GroupeArchiveException`,
`LectureTicketException`) et **Firebase** (traduites par `messageErreurFirestore` ou
`AuthService.messageErreur`, qui ne montrent jamais un code technique brut).

| Force | Faiblesse |
|---|---|
| Séparation claire écrans / dépôts / services | Absence d'injection de dépendances pour les dépôts |
| Logique financière pure et testée | Pas de tests de dépôts ni de widgets |
| Flux Firestore créés une fois | Pas de pagination ni de limite de lecture |
| Erreurs traduites | Quelques messages en `$e` brut (écran profil) |
| Aucune clé d'IA embarquée | App Check non configuré pour le Web en production |

---

# 4. Base de données Firestore

## 4.1 Vue d'ensemble

Firestore est une base documentaire organisée en collections et documents. Le projet utilise
quatre emplacements.

```
users/{uid}
    nom : string · email : string · creeLe : timestamp serveur

groupes/{code}
    id : string (= code) · nom : string · devise : string · createur : string (uid)
    membres : array<string> · creeLe : string ISO 8601 · archive : boolean

    depenses/{depenseId}
        id · groupeId · libelle · montant : int (millimes) · payeur : string (uid)
        parts : map<string,int> · categorie : string · date : string ISO · auteur : string

    remboursements/{remboursementId}
        id · groupeId · de : uid · a : uid · montant : int (millimes)
        auteur : uid · date : string ISO
```

## 4.2 Collections et documents

**Collection `users`.** `nom`, `email` et `creeLe` (`FieldValue.serverTimestamp()`), écrits
par `AuthService.inscrire`. L'identifiant est l'`uid` fourni par Firebase Auth : il est la
clé de tous les rattachements (`createur`, `membres[]`, `payeur`, `parts`, `auteur`).
*Remarque :* `email` est lisible par tout utilisateur authentifié (nécessaire pour afficher
les noms des membres), ce qui expose aussi les adresses.

**Collection `groupes`.**

| Champ | Type | Contrainte | Rôle |
|---|---|---|---|
| `id` | string | égal à l'identifiant du document | Redondance vérifiée par les règles |
| `nom` | string | 1 à 60 caractères après `trim` | Nom affiché |
| `devise` | string | `TND` par défaut | Prévu pour une évolution multi-devises |
| `createur` | string | uid | Droits étendus |
| `membres` | array\<string\> | au moins le créateur | Contrôle d'accès |
| `creeLe` | string | ISO 8601 UTC | Tri d'affichage |
| `archive` | boolean | `false` par défaut | Consultation seule |

**Sous-collection `depenses`.** Champs : `id` (injecté après `.doc()`), `groupeId` (doit
égaler le groupe parent), `libelle`, `montant` (`> 0`, en millimes), `payeur` (uid),
`parts` (map uid → int, valeurs ≥ 0, somme = montant), `categorie` (parmi 7 valeurs), `date`
(ISO 8601), `auteur` (seul autorisé à modifier/supprimer).

**Invariant central.** La somme des valeurs de `parts` doit être exactement égale à
`montant`. Il est vérifié par un `assert` dans le constructeur de `Depense`, par
`partsEquilibrees` dans le dépôt, et par le formulaire. Il n'est **pas** vérifié par les
règles Firestore, car celles-ci ne savent pas additionner les valeurs d'une map — le
commentaire des règles le reconnaît explicitement.

**Sous-collection `remboursements`.** Champs : `id`, `groupeId`, `de` (uid, ≠ `a`), `a`
(uid), `montant` (`> 0`), `auteur` (uid), `date`. Un remboursement est **immuable** : le
dépôt ne propose que `ajouter` et `supprimer`, et les règles renvoient `false` pour `update`.

**Exemple de dépense répartie également** (`groupes/{code}/depenses`).

```json
{
  "id": "Xr3kP9mQ2v", "groupeId": "K7M2QP", "libelle": "Courses Carrefour",
  "montant": 47350, "payeur": "uid_ali",
  "parts": { "uid_ali": 15784, "uid_bilel": 15783, "uid_chaima": 15783 },
  "categorie": "courses", "date": "2026-11-10T18:30:00.000Z", "auteur": "uid_ali"
}
```

47 350 millimes partagés en trois donnent 15 783,33 : le code attribue 15 784 au premier
participant et 15 783 aux deux autres. La somme vaut exactement 47 350.

## 4.3 Choix de l'identifiant de groupe

Le cahier des charges proposait une collection `codes/{code}` pointant vers un groupe. Le
code a retenu que **l'identifiant du document `groupes/{id}` est le code d'invitation**.

| Aspect | Avec `codes/{code}` | Avec `groupes/{code}` (retenu) |
|---|---|---|
| Code orphelin | Possible après suppression du groupe | Impossible : supprimer le groupe supprime le code |
| Lecture pour rejoindre | Deux lectures (code puis groupe) | Une seule lecture |
| Expiration du code | Possible | Impossible sans changer d'identifiant |
| Révocation | Possible | Impossible : le code reste valable tant que le groupe existe |
| Règles de sécurité | Vérification indirecte | Vérification directe sur le document |

Le compromis est clair : simplicité et cohérence contre immuabilité du code.

## 4.4 Dates, index et suppression en cascade

**Dates.** Firestore sait stocker des `Timestamp`, mais le projet choisit des chaînes ISO
8601 UTC à précision fixe à la milliseconde (`dateVersIso`, `lib/utils/dates.dart`), triables
comme du texte (`orderBy('date')`). Avantages : tri lexicographique correct, format lisible
dans la console, indépendance du type `Timestamp`, test unitaire direct. Inconvénient : pas de
requête par plage temporelle native aussi efficace (mais aucune requête par intervalle n'est
faite côté Firestore).

**Index.** `firestore.indexes.json` est vide. Les requêtes utilisées reposent sur des index
automatiques : `where('membres', arrayContains: uid)`, `doc(id).snapshots()`,
`orderBy('date', descending: true)`. Le tri des groupes est fait **côté client**
(`groupes.sort((a, b) => b.creeLe.compareTo(a.creeLe))`), ce qui évite un index composite.

**Suppression en cascade.** Firestore ne supprime pas les sous-collections d'un document
supprimé : `supprimerGroupe` vide donc les deux sous-collections avant de supprimer le groupe.
`_viderSousCollection` boucle par lots de `limit(400)`, supprime chaque document avec
`batch.delete` et termine par le document parent. La limite de 400 documents par lot reste
sous la limite de 500 opérations d'un `WriteBatch`. L'opération n'est pas atomique : une
interruption entre deux lots peut laisser des documents orphelins.

**Volumétrie.** `users` et `groupes` (< 1 Ko par document), `depenses` (quelques dizaines par
groupe), `remboursements` (quelques unités par groupe). Chaque ouverture d'un groupe
déclenche trois abonnements, et chaque carte `SoldeGroupe` de la liste en ouvre deux de plus.
Sur un compte gratuit, ce volume reste modeste mais croît linéairement avec le nombre de
groupes affichés.

---

# 5. Réalisation, fonctionnalité par fonctionnalité

## 5.1 Vue d'ensemble

| Fonctionnalité | Écran principal | Service / dépôt | Statut |
|---|---|---|---|
| Inscription, connexion, déconnexion | `AuthScreen`, `ProfilScreen` | `AuthService` | Réalisé |
| Réinitialisation du mot de passe | `AuthScreen` | `AuthService` | Réalisé |
| Création de groupe | `AccueilScreen` | `GroupeRepository` | Réalisé |
| Invitation par code et QR | `DialogueInvitation`, `ScannerInvitationScreen` | `code_invitation.dart`, `qr_flutter`, `mobile_scanner` | Réalisé |
| Adhésion | `AccueilScreen` | `GroupeRepository` | Réalisé |
| Renommage, archivage, suppression | `GroupeDetailScreen` | `GroupeRepository` | Réalisé |
| Départ volontaire | `OngletSoldes` | `GroupeRepository`, `regles_groupe.dart` | Réalisé |
| Ajout, modification, suppression de dépense | `NouvelleDepenseScreen`, `OngletDepenses` | `DepenseRepository` | Réalisé |
| Répartition égale et personnalisée | `NouvelleDepenseScreen` | `money.dart` | Réalisé |
| Calcul des soldes | `OngletSoldes`, `SoldeGroupe` | `calcul.dart` | Réalisé |
| Remboursements suggérés et historique | `OngletRemboursements` | `calcul.dart`, `RemboursementRepository` | Réalisé |
| Statistiques | `OngletStatistiques` | `statistiques.dart`, `fl_chart` | Réalisé |
| Lecture de ticket par IA | `NouvelleDepenseScreen`, `VerificationTicketScreen` | `lecture_ticket.dart`, `image_ticket.dart` | Réalisé |
| Notifications push, paiement, export | — | — | Non réalisé |

## 5.2 Authentification

L'inscription crée d'abord le compte Firebase Auth, puis complète le profil dans Firestore.

```dart
// lib/services/auth_service.dart
Future<void> inscrire({required String nom, required String email,
                       required String motDePasse}) async {
  final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: motDePasse);
  final user = cred.user!;
  await user.updateDisplayName(nom.trim());
  await _db.collection('users').doc(user.uid).set({
    'nom': nom.trim(), 'email': email.trim(),
    'creeLe': FieldValue.serverTimestamp(),
  });
}
```

L'ordre est important : le profil a besoin de `user.uid`. `set` est préféré à `add`
(l'identifiant est connu) et `FieldValue.serverTimestamp()` évite de dépendre de l'horloge du
téléphone. *Limite :* si l'écriture Firestore échoue après la création du compte, l'utilisateur
existe sans profil, sans mécanisme de compensation.

La navigation n'est pas déclenchée par l'écran : `SessionProvider` écoute
`authStateChanges()` et `MonApp` bascule automatiquement vers `AccueilScreen`. `AuthScreen`
utilise un seul formulaire pour deux modes (connexion / inscription).

| Code Firebase | Message affiché |
|---|---|
| `invalid-email` | Adresse e-mail invalide. |
| `email-already-in-use` | Cet e-mail est déjà utilisé. |
| `weak-password` | Mot de passe trop court (6 caractères minimum). |
| `invalid-credential`, `wrong-password`, `user-not-found` | E-mail ou mot de passe incorrect. |
| `network-request-failed` | Pas de connexion Internet. |
| `too-many-requests` | Trop de tentatives. Réessayez plus tard. |

Le regroupement des trois codes d'échec de connexion dans un seul message empêche de
distinguer un e-mail inexistant d'un mot de passe erroné.

## 5.3 Groupes

**Création.** Le nom est validé par `validerNomGroupe` (non vide, ≤ 60 caractères). La
création génère ensuite un code, vérifie qu'il est libre, puis écrit le document.

```dart
// lib/repositories/groupe_repository.dart
for (var essai = 0; essai < 5; essai++) {
  final code = genererCodeInvitation();
  final reference = _groupes.doc(code);
  if ((await reference.get()).exists) continue;
  final groupe = Groupe(id: code, nom: nom.trim(), devise: devise,
      createur: createur, membres: [createur], creeLe: DateTime.now());
  await reference.set(groupe.toMap());
  return groupe;
}
```

Le contrôle d'existence est une lecture suivie d'une écriture ; un `catch` sur
`permission-denied` et `already-exists` traite les créations concurrentes en vérifiant si le
document existe, puis réessaie. Cinq tentatives suffisent compte tenu de l'espace des codes.

**Génération du code** (`lib/services/code_invitation.dart`).

```dart
const String alphabetInvitation = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const int longueurCodeInvitation = 6;

String genererCodeInvitation({Random? aleatoire}) {
  final hasard = aleatoire ?? Random.secure();
  return List.generate(longueurCodeInvitation,
      (_) => alphabetInvitation[hasard.nextInt(alphabetInvitation.length)]).join();
}
```

| Propriété | Valeur |
|---|---|
| Taille de l'alphabet | 32 caractères (24 lettres + 8 chiffres) |
| Longueur | 6 |
| Nombre de combinaisons | 32⁶ = 1 073 741 824 |
| Générateur | `Random.secure()` en production, `Random(graine)` injectable en test |
| Normalisation | Suppression des espaces, passage en majuscules |

*Observation honnête :* le commentaire annonce le retrait de `L`, mais la constante contient
bien `L` (`...GHJKLMNP...`) ; les caractères réellement retirés sont `O`, `I`, `0` et `1`.

**Invitation.** La boîte de dialogue affiche le code en `SelectableText` (monospace, taille
32), un QR code de 200 × 200 et un bouton de copie. Le QR contient uniquement le code, pas
une URL : le scan est indépendant de l'application installée.

**Adhésion.**

```dart
final codePropre = normaliserCode(code);
if (!codeInvitationValide(codePropre)) throw GroupeIntrouvableException(codePropre);
final reference = _groupes.doc(codePropre);
final document = await reference.get();
if (!document.exists) throw GroupeIntrouvableException(codePropre);
final groupe = _depuisDocument(document);
if (groupe.estMembre(uid)) return groupe;
if (groupe.archive) throw GroupeArchiveException(codePropre);
await reference.update({'membres': FieldValue.arrayUnion([uid])});
return groupe.avecMembre(uid);
```

Trois cas sont distingués : code mal formé ou inexistant, déjà membre (retour silencieux),
groupe archivé. `arrayUnion` évite les doublons même en cas d'appels concurrents.

**Actions du créateur.** Renommer (`update({'nom': ...})`), archiver (`update({'archive':
true})` → bandeau, FAB masqué, adhésion refusée), désarchiver, supprimer (vidage des
sous-collections puis `delete()`). L'archivage est aussi vérifié côté règles, avec
`.get('archive', false)` pour rester compatible avec les documents anciens.

**Départ volontaire.** Le bouton n'est actif que si l'utilisateur n'est pas le créateur et si
son solde est exactement zéro (`peutQuitterGroupe`) ; côté règles, `departSeul()` n'autorise
le retrait que de son propre uid. *Écart à noter :* les règles n'imposent pas un solde nul —
seule l'interface le fait.

## 5.4 Dépenses et répartition

`NouvelleDepenseScreen` sert à la création et à la modification. Le payeur par défaut est le
créateur s'il est encore membre, sinon le premier membre.

| Champ | Widget | Validation |
|---|---|---|
| Libellé | `TextFormField` | Non vide après `trim` |
| Montant | `TextFormField` numérique | `parseMillimes` non nul et `> 0` (suffixe « DT ») |
| Payé par | `DropdownButtonFormField` | Un membre du groupe |
| Catégorie | `DropdownButtonFormField` | Une des 7 catégories |
| Date | `ListTile` + `showDatePicker` | Entre 2000 et 2100 |
| Participants | `CheckboxListTile` | Au moins un (boutons « Tout » / « Aucun ») |
| Répartition | `SwitchListTile` | Égale par défaut |
| Parts | `TextFormField` par participant | Montant valide ou vide (mode personnalisé) |

**Catégories.** `courses`, `restauration`, `transport`, `logement`, `factures`, `loisirs`,
`autre` — chacune avec une icône et une couleur de camembert fixes. Une catégorie inconnue
lue depuis Firestore est remplacée par `autre` (`categorieValide(categorie) ? ... : 'autre'`).

**Répartition égale** (`lib/utils/money.dart`).

```dart
/// 10000 entre 3 -> [3334, 3333, 3333] ; la somme est toujours exacte
List<int> partageEgal(int montant, int nbParticipants) {
  final base = montant ~/ nbParticipants;
  final reste = montant % nbParticipants;
  return List.generate(nbParticipants, (i) => i < reste ? base + 1 : base);
}
```

La division entière donne la part de base ; le reste, toujours inférieur au nombre de
participants, est distribué un millime à la fois aux premiers participants. La somme est donc
exacte par construction. L'ordre des participants étant celui de `groupe.membres`, la
répartition est déterministe, mais le millime supplémentaire ne revient pas toujours au même
rôle selon la position dans la liste.

| Montant | Participants | Parts | Vérification |
|---:|---:|---|---|
| 10 000 | 3 | 3 334 + 3 333 + 3 333 | 10 000 |
| 47 350 | 3 | 15 784 + 15 783 + 15 783 | 47 350 |
| 1 | 3 | 1 + 0 + 0 | 1 |

**Répartition personnalisée.** Lorsque l'utilisateur désactive « Répartition égale », les
champs sont préremplis avec la répartition égale courante (`_preparerRepartitionLibre`), ce
qui évite de tout retaper. Les champs vides sont comptés comme zéro.

**Contrôles.** L'aperçu affiche la part de chaque participant et, si nécessaire, un message
d'écart (« Il reste … à répartir » / « Tu as dépassé le montant de … »). La validation finale
enchaîne : formulaire valide, au moins un participant, utilisateur connecté, montant
strictement positif, écart de ticket confirmé le cas échéant, et somme des parts égale au
montant.

**Modification et suppression.** L'interface n'affiche le menu que si `depense.auteur == uid`.
Les règles autorisent la modification au seul auteur, et la suppression à l'auteur **ou** au
créateur du groupe (l'interface est donc plus restrictive que les règles pour le créateur).
En modification, l'auteur d'origine est conservé : `auteur: widget.depenseExistante?.auteur ??
uid`, ce qui empêche de s'approprier une dépense.

## 5.5 Calcul des soldes

Pour chaque membre *m* :

```
solde(m) = Σ(montants payés par m) − Σ(parts de m)
         + Σ(remboursements effectués par m) − Σ(remboursements reçus par m)
```

```dart
// lib/services/calcul.dart
final soldes = {for (final m in membres) m: 0};
for (final d in depenses) {
  soldes[d.payeur] = (soldes[d.payeur] ?? 0) + d.montant;
  d.parts.forEach((uid, part) { soldes[uid] = (soldes[uid] ?? 0) - part; });
}
for (final r in remboursements) {
  soldes[r.de] = (soldes[r.de] ?? 0) + r.montant;
  soldes[r.a] = (soldes[r.a] ?? 0) - r.montant;
}
```

**Propriété fondamentale.** La somme des soldes est toujours nulle si les données sont
cohérentes : chaque dépense ajoute `montant` à un membre et retranche exactement `montant` au
total des parts ; chaque remboursement ajoute et retranche le même montant. Les tests
vérifient explicitement cette propriété.

**Exemple complet.** Trois amis — **Ali (A)**, **Bilel (B)** et **Chaima (C)** — partagent un
appartement (montants en millimes).

| Réf. | Libellé | Montant | Payé par | Part Ali | Part Bilel | Part Chaima |
|---|---|---:|---|---:|---:|---:|
| D1 | Courses Carrefour | 47 350 | Ali | 15 784 | 15 783 | 15 783 |
| D2 | Restaurant | 30 000 | Bilel | 15 000 | 15 000 | 0 |
| D3 | Loyer décembre | 90 000 | Chaima | 20 000 | 30 000 | 40 000 |

| Membre | A payé | Sa part totale | Solde = payé − part | Interprétation |
|---|---:|---:|---:|---|
| Ali | 47 350 | 50 784 | **−3 434** | Ali doit 3,434 DT |
| Bilel | 30 000 | 60 783 | **−30 783** | Bilel doit 30,783 DT |
| Chaima | 90 000 | 55 783 | **+34 217** | On doit 34,217 DT à Chaima |
| **Total** | **167 350** | **167 350** | **0** | Équilibré |

**Vérification :** −3 434 − 30 783 + 34 217 = 0. Chaque membre dispose d'une carte « Payé /
Part / Solde », triée par solde décroissant (les créanciers en haut). Couleurs : `> 0` vert
« on me doit », `< 0` rouge « je dois », `= 0` gris « à jour ».

## 5.6 Remboursements

Une fois les soldes connus, il reste à transformer des dettes croisées en virements simples.
Le code utilise un algorithme **glouton**.

```dart
// lib/services/calcul.dart
while (true) {
  String? debiteur; String? creancier;
  restes.forEach((uid, solde) {
    if (solde < 0 && (debiteur == null || solde < restes[debiteur]!)) debiteur = uid;
    if (solde > 0 && (creancier == null || solde > restes[creancier]!)) creancier = uid;
  });
  if (debiteur == null || creancier == null) break;
  final dette = -restes[debiteur]!;
  final credit = restes[creancier]!;
  final montant = dette < credit ? dette : credit;
  virements.add(Virement(de: debiteur!, a: creancier!, montant: montant));
  restes[debiteur!] = restes[debiteur]! + montant;
  restes[creancier!] = restes[creancier]! - montant;
}
```

À chaque itération, on choisit le membre le plus endetté et le membre le plus créditeur, puis
on transfère le minimum des deux montants : l'un des deux est donc toujours ramené à zéro, et
le processus se termine en au plus *n − 1* itérations pour *n* membres.

**Application à l'exemple** (soldes : Ali −3 434, Bilel −30 783, Chaima +34 217).

| Tour | Débiteur | Créancier | Montant | Soldes après le tour |
|---:|---|---|---:|---|
| 1 | Bilel (−30 783) | Chaima (+34 217) | **30 783** | Ali −3 434 · Bilel 0 · Chaima +3 434 |
| 2 | Ali (−3 434) | Chaima (+3 434) | **3 434** | Ali 0 · Bilel 0 · Chaima 0 |

**Résultat :** deux virements (Bilel → Chaima 30,783 DT ; Ali → Chaima 3,434 DT), soit *n − 1*
pour trois membres.

| Propriété | Valeur |
|---|---|
| Terminaison | Garantie : au moins un membre est soldé à chaque tour |
| Nombre maximal de virements | *n − 1* |
| Optimalité absolue | **Non garantie** |
| Complexité | O(n²) (recherche du min et du max à chaque tour) |

*Précision importante.* L'interface annonce « Le plus petit nombre de virements… » : cette
formulation est trop forte. L'algorithme garantit un nombre **borné** par *n − 1*, pas le
minimum absolu (qui relève d'un problème de partitionnement). Le résultat reste correct, mais
pas toujours optimal en nombre d'opérations. Si les données sont déséquilibrées (part
attribuée à un non-membre), la boucle s'arrête sans erreur et le reliquat n'est pas signalé.

**Enregistrement.** Le bouton « Payé » ouvre une confirmation puis crée un document. L'auteur
est l'utilisateur qui clique, pas nécessairement le débiteur : n'importe quel membre peut
déclarer qu'un virement a eu lieu, ce qui repose sur la confiance du groupe. Les règles
vérifient seulement que l'auteur est membre et que `de != a`. Un remboursement ne peut pas
être modifié : il faut le supprimer et le recréer.

## 5.7 Lecture d'un ticket par intelligence artificielle

**Chaîne complète.**

```
Photo (caméra ou galerie) → image_picker (maxWidth 2000, qualité 90)
   ↓ compression flutter_image_compress : 1280 px, qualité 80, JPEG
Firebase AI Logic → gemini-2.5-flash (consigne + schéma JSON + température 0.1)
   ↓ extraction de l'objet JSON (tolère Markdown et texte autour) → jsonDecode
TicketLu.depuisJson : validation, conversion en millimes, champs douteux
   ↓ Écran de vérification → formulaire prérempli → enregistrement par l'utilisateur
```

**Préparation de l'image** (`lib/services/image_ticket.dart`). La compression (1280 px,
qualité 80) réduit fortement le poids sans dégrader les caractères imprimés ; en cas d'échec
(web, formats exotiques), la photo d'origine est envoyée. Le type MIME est déduit du fichier
(PNG, WebP, HEIC, HEIF).

**Consigne envoyée au modèle** (`lib/services/lecture_ticket.dart`). Elle fixe le domaine
(ticket tunisien, dinars, trois décimales), le format (objet JSON unique, sans prose), les
contraintes métier (date non future, catégorie parmi une liste fermée), une règle
anti-hallucination (« n'invente aucun montant ») et le rôle du total (toutes taxes comprises).

```dart
static String get consigne {
  final categories = libellesCategories.keys.join(', ');
  return '''
Tu lis la photo d'un ticket de caisse tunisien.
Réponds uniquement avec un objet JSON valide, sans texte autour, au format :
{"commerce": "...", "date": "AAAA-MM-JJ", "total": 47.350, "devise": "TND",
 "categorie": "courses", "lignes": [{"libelle": "article", "montant": 8.400}]}
Règles :
- tous les montants sont en dinars, avec exactement 3 décimales ;
- la date est au format AAAA-MM-JJ et ne peut pas être dans le futur ;
- la catégorie doit être l'une de : $categories ;
- le total est le montant total payé, toutes taxes comprises ;
- mets une ligne par article lisible ;
- n'invente aucun montant : si une valeur est illisible, laisse-la absente.
''';
}
```

**Schéma de réponse.** La consigne est renforcée par un schéma structuré transmis au modèle
(`Schema.object`, `Schema.enumString` pour la catégorie, `Schema.array` pour les lignes,
`propertyOrdering` pour stabiliser l'ordre des clés). Le schéma **contraint** la sortie, mais
la validation locale reste nécessaire : un JSON valide au sens du schéma peut être incohérent
au sens métier (somme des lignes ≠ total).

| Paramètre | Valeur | Justification |
|---|---|---|
| Modèle | `gemini-2.5-flash` | Rapide et suffisant pour de l'OCR structuré |
| `responseMimeType` | `application/json` | Évite le texte libre |
| `temperature` | `0.1` | Réponses déterministes |
| `maxOutputTokens` | `2048` | Assez pour un ticket de plusieurs dizaines de lignes |
| Délai | 45 secondes | Évite une attente infinie sur réseau lent |

**Traitement de la réponse.** `extraireJson` prend la première accolade ouvrante et la
dernière accolade fermante (tolère les balises Markdown) ; `jsonDecode` vérifie qu'il s'agit
d'une `Map<String, dynamic>` ; `TicketLu.depuisJson` applique les règles de validation.

| Champ | Si absent ou invalide | Marqué douteux |
|---|---|---|
| `commerce` | Remplacé par « Ticket de caisse » (tronqué à 120 car.) | oui |
| `date` | Remplacée par la date du jour (future ou avant 2000 refusée) | oui |
| `total` | **`FormatException`** : la lecture échoue | — |
| `devise` ≠ TND/DT | Forcée à `TND` | oui |
| `categorie` inconnue | Remplacée par `autre` | oui |
| Somme des lignes ≠ total | Conservée telle quelle | oui (`lignes`) |

Le total est bloquant car une dépense sans montant n'a aucun sens métier ; une date
approximative ou une catégorie incertaine peuvent, elles, être corrigées par l'utilisateur.

**Conversion en millimes.** `millimesDepuisValeur` accepte `47.35`, `47.350`, `"47,350"` ou
`" 1 234,500 "`. Le passage par `toStringAsFixed(3)` fige la représentation décimale avant
l'analyse, ce qui évite qu'un `47.35` binaire devienne `47349` millimes ; les valeurs `NaN`,
infinies, négatives ou non numériques sont refusées.

**Écran de vérification.** Il affiche un avertissement, la photo (limitée à 260 px, mention
« Photo non enregistrée »), les champs, une carte « Champs à vérifier », les lignes lues, et
une carte d'erreur rouge avec case de confirmation si la somme diffère du total. La validation
est volontairement bloquante : on ne peut pas enregistrer un ticket incohérent sans action
explicite.

**Confidentialité.** La photo n'est jamais stockée (elle reste dans un `Uint8List` en
mémoire), aucun bucket Storage n'existe (pas de dépendance `firebase_storage`), aucune clé
Gemini n'est présente dans l'application, et App Check est actif sur Android/iOS en
production.

## 5.8 Statistiques

`calculerStatistiques` agrège le total, le nombre de dépenses, la moyenne (`total ~/ nombre`,
division entière tronquée) et deux répartitions : par catégorie (7 catégories initialisées à
zéro) et par mois (`toLocal()` pour éviter qu'une dépense de 23 h 30 bascule sur le jour
suivant). Le camembert n'affiche un pourcentage que si la catégorie dépasse 5 % du total, ce
qui évite le chevauchement des étiquettes ; la légende donne toujours le libellé et le montant
exact. Le diagramme en barres conserve les six derniers mois **ayant des dépenses**. Si la
liste est vide, un `EtatVide` remplace les graphiques (pas de division par zéro).

## 5.9 Synthèse des règles métier

| Règle | Où elle est appliquée | Contournable ? |
|---|---|---|
| Nom de groupe non vide, ≤ 60 caractères | Formulaire + dépôt | Non (sauf appel direct au SDK) |
| Code de 6 caractères valides | Générateur + formulaire + adhésion | Non |
| Un membre ne rejoint pas deux fois | `estMembre` + `arrayUnion` | Non |
| Groupe archivé non rejoignable | Dépôt + règles | Non |
| Dépense > 0 | Modèle + formulaire + règles | Non |
| Somme des parts = montant | Modèle + formulaire + dépôt | Oui, par appel direct au SDK |
| Payeur membre du groupe | Formulaire uniquement | Oui (règles muettes) |
| Seul l'auteur modifie | Interface + règles | Non |
| Auteur ou créateur supprime | Interface (auteur) + règles (les deux) | Non pour un non-membre |
| Départ seulement à solde nul | Interface uniquement | Oui (règles muettes sur le solde) |
| Remboursement non modifiable | Dépôt + règles (`update: false`) | Non |

---

# 6. Sécurité

## 6.1 Principes

La sécurité repose sur quatre couches complémentaires :

1. **Authentification** : aucun accès aux données sans compte Firebase Auth.
2. **Règles Firestore** : contrôle serveur, par document, basé sur l'uid et l'appartenance
   au groupe.
3. **Validation applicative** : modèles, formulaires et dépôts empêchent les données
   incohérentes avant l'envoi.
4. **App Check** : attestation de l'application pour l'accès à l'IA.

Aucune de ces couches n'est suffisante seule : les règles ne savent pas vérifier une somme de
map, l'application peut être contournée par un client modifié, et App Check protège l'IA mais
pas Firestore. C'est leur combinaison qui couvre l'essentiel du besoin.

## 6.2 Règles Firestore

**Fonctions utilitaires** (`firestore.rules`). Quatre fonctions structurent le fichier :
`estConnecte()` (session non nulle), `membresDuGroupe(groupeId)` (lit la liste `membres` du
document groupe), `estMembre(groupeId)` (uid présent dans cette liste) et
`estCreateurDuGroupe(groupeId)` (`createur == request.auth.uid`). Chaque opération sur une
dépense appelle `estMembre`, qui fait un `get` sur le document du groupe — donc une lecture
facturée. À grande échelle, il faudrait dénormaliser l'appartenance ou utiliser des custom
claims.

**Collection `users`.**

```javascript
match /users/{uid} {
  allow read: if estConnecte();
  allow create, update: if estConnecte() && request.auth.uid == uid;
  allow delete: if false;
}
```

*Faiblesse assumée :* un utilisateur connecté peut lire n'importe quel profil (donc n'importe
quelle adresse e-mail), même sans groupe commun. La correction idéale restreindrait la
lecture aux uid d'un groupe commun.

**Collection `groupes`.** La distinction `get` / `list` est le point le plus important :

```javascript
match /groupes/{groupeId} {
  // `get` : nécessaire pour rejoindre un groupe avec son code.
  // `list` : uniquement les groupes dont on est déjà membre.
  allow get: if estConnecte();
  allow list: if estConnecte() && request.auth.uid in resource.data.membres;
  allow create: if estConnecte()
      && request.resource.data.id == groupeId
      && request.resource.data.createur == request.auth.uid
      && request.resource.data.membres == [request.auth.uid]
      && request.resource.data.archive == false;
  allow update: if adhesionSeule(groupeId) || departSeul(groupeId)
      || (estMembre(groupeId) && estCreateurDuGroupe(groupeId));
  allow delete: if estCreateurDuGroupe(groupeId);
}
```

`get` autorise la lecture d'un document précis (indispensable pour rejoindre avec un code) ;
`list` est limité aux groupes dont on est membre. Sans cette distinction, n'importe qui
pourrait lister tous les groupes et tous les codes.

```javascript
function adhesionSeule(groupeId) {
  return !(request.auth.uid in resource.data.membres)
      && request.auth.uid in request.resource.data.membres
      && request.resource.data.membres.hasAll(resource.data.membres)
      && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['membres'])
      && groupeActif(groupeId);
}
```

Ligne par ligne : on n'est pas déjà membre, on s'ajoute soi-même, aucun membre existant n'est
retiré, aucun autre champ n'est modifié, et le groupe est actif. `departSeul` est symétrique,
avec une vérification supplémentaire de taille
(`request.resource.data.membres.size() == resource.data.membres.size() - 1`) qui empêche de
retirer plusieurs membres en une seule écriture.

**Sous-collection `depenses`.**

```javascript
allow read: if estMembre(groupeId);
allow create: if estMembre(groupeId) && groupeActif(groupeId)
    && request.resource.data.auteur == request.auth.uid
    && request.resource.data.groupeId == groupeId
    && request.resource.data.montant is int
    && request.resource.data.montant > 0
    && request.resource.data.parts is map;
allow update: if estMembre(groupeId) && groupeActif(groupeId)
    && resource.data.auteur == request.auth.uid
    && request.resource.data.auteur == request.auth.uid
    && request.resource.data.groupeId == groupeId
    && request.resource.data.montant is int
    && request.resource.data.montant > 0;
allow delete: if estMembre(groupeId)
    && (resource.data.auteur == request.auth.uid || estCreateurDuGroupe(groupeId));
```

**Ce que les règles ne vérifient pas** : que `payeur` et les clés de `parts` appartiennent au
groupe, que la somme des parts égale `montant`, que `categorie` est autorisée, que `date` est
une chaîne ISO valide. Le fichier l'assume pour la somme : « les règles Firestore ne savent
pas additionner les valeurs d'une map ». Un client modifié pourrait donc écrire une dépense
incohérente — risque acceptable entre amis, à corriger par une Cloud Function pour un usage
public.

**Sous-collection `remboursements`.**

```javascript
allow create: if estMembre(groupeId)
    && request.resource.data.auteur == request.auth.uid
    && request.resource.data.groupeId == groupeId
    && request.resource.data.montant is int
    && request.resource.data.montant > 0
    && request.resource.data.de != request.resource.data.a;
allow update: if false;
allow delete: if estMembre(groupeId)
    && (resource.data.auteur == request.auth.uid || estCreateurDuGroupe(groupeId));
```

*Incohérence relevée :* la création d'une dépense vérifie `groupeActif(groupeId)`, mais pas
celle d'un remboursement. Un groupe archivé peut donc encore recevoir un remboursement via un
appel direct au SDK, alors que l'interface masque le bouton.

## 6.3 Validation à trois niveaux

| Niveau | Mécanisme | Exemple | Contournable par un client modifié ? |
|---|---|---|---|
| Modèle | `assert` | `montant > 0`, somme des parts | Oui (asserts supprimés en release) |
| Dépôt | `ArgumentError` | `partsEquilibrees`, `groupeId` non vide | Oui |
| Formulaire | Validateurs | libellé non vide, montant valide | Oui |
| Règles | `allow` / `deny` | membre, auteur, montant entier | Non |

Seule la couche règles est une barrière de sécurité réelle ; les contrôles qui ne peuvent pas
y être exprimés restent des angles morts.

## 6.4 Clés, secrets et App Check

| Élément | Où il se trouve | Nature | Risque |
|---|---|---|---|
| Clés client Firebase (`apiKey`, `appId`) | `firebase_options.dart`, `google-services.json` | Identifiants publics de projet | Faible |
| Clé Gemini | Nulle part dans le projet | Gérée par Firebase AI Logic | Nul côté application |
| Jeton App Check debug | Console Firebase | Temporaire | À révoquer avant production |

Aucune clé de service n'est présente dans le dépôt. Les clés client Firebase ne protègent rien
par elles-mêmes : la sécurité vient des règles.

`initialiserAppCheck()` active un fournisseur selon la plateforme : Android
(`AndroidDebugProvider` / `AndroidPlayIntegrityProvider`), iOS/macOS (`AppleDebugProvider` /
`AppleDeviceCheckProvider`), Web (debug seulement, aucun en production), Linux/Windows
(aucun). Un `try/catch` global garantit qu'une configuration manquante ne bloque jamais le
démarrage — la contrepartie est qu'une mauvaise configuration passe inaperçue en production.

## 6.5 Recommandations

| Priorité | Recommandation | Bénéfice |
|---|---|---|
| Haute | Vérifier le déploiement des règles et les tester avec l'émulateur | Garantir que la protection est active |
| Haute | Ajouter une validation serveur de la somme des parts (Cloud Function) | Fermer l'angle mort principal |
| Haute | Remplacer la signature debug par une clé de release | Permettre une distribution réelle |
| Moyenne | Restreindre la lecture de `users` aux membres d'un groupe commun | Protéger les e-mails |
| Moyenne | Vérifier `payeur` et les clés de `parts` dans les règles | Empêcher les références à des non-membres |

---

# 7. Tests effectués et difficultés rencontrées

## 7.1 Organisation et résultat

Les tests sont regroupés dans `test/`, sans dépendance à Firebase ni à un émulateur. Ils
couvrent les modèles et les services purs, c'est-à-dire la partie où une erreur coûte le plus
cher : les calculs d'argent.

| Fichier | Tests | Objet |
|---|---:|---|
| `calcul_test.dart` | 3 | Soldes, virements, effet d'un remboursement |
| `code_invitation_test.dart` | 5 | Longueur, alphabet, unicité, normalisation, validation |
| `dates_test.dart` | 7 | ISO UTC, relecture locale, tri, formats de secours |
| `erreurs_test.dart` | 7 | Traduction des erreurs Firestore et métier |
| `lecture_ticket_test.dart` | 3 | Extraction du JSON dans une réponse bruitée |
| `modeles_test.dart` | 20 | Sérialisation, invariants, catégories, copies |
| `money_test.dart` | 4 | Répartition égale, formatage, analyse |
| `regles_groupe_test.dart` | 5 | Nom de groupe, condition de départ |
| `statistiques_test.dart` | 5 | Agrégations, tri des mois, état vide |
| `ticket_test.dart` | 14 | Validation complète d'un ticket lu |
| **Total** | **73** | |

```
00:09 +73: All tests passed!
```

L'exécution complète prend environ neuf secondes ; aucun test n'est ignoré ni marqué `skip`.

## 7.2 Tests significatifs

**Soldes et virements.**

```dart
test('soldes calculés à la main', () {
  final soldes = calculerSoldes(membres, depenses, []);
  expect(soldes, {'A': 12000, 'B': -18000, 'C': 6000});
  expect(soldes.values.reduce((a, b) => a + b), 0);
});

test('virements : au plus n - 1', () {
  final virements = calculerVirements(calculerSoldes(membres, depenses, []));
  expect(virements.length, lessThanOrEqualTo(2));
  expect(virements.map((v) => '${v.de}->${v.a}:${v.montant}').toList(),
      ['B->A:12000', 'B->C:6000']);
});
```

Le calcul des soldes est exact, la somme est nulle et l'algorithme produit un résultat
déterministe sur un cas à trois membres (sans prouver l'optimalité).

**Répartition égale.**

```dart
test('partage égal 10,000 DT entre 3', () {
  final parts = partageEgal(10000, 3);
  expect(parts, [3334, 3333, 3333]);
  expect(parts.reduce((a, b) => a + b), 10000);
});
```

C'est le test qui protège contre la régression la plus coûteuse du projet : une perte de
millimes.

**Validation d'un ticket.** Un test paramétré vérifie qu'un total `null`, nul, négatif ou non
numérique fait échouer `TicketLu.depuisJson` par `FormatException` : aucun ticket sans total
valide ne peut atteindre le formulaire. Les tests couvrent aussi
l'écart signé entre les lignes et le total (`sommeLignes`, `ecartLignes`, `coherent`, marquage
`champsDouteux`) et la sérialisation `fromMap(toMap(x))` (dates en UTC, parts reçues en
`double`, catégories inconnues, documents anciens sans `archive`).

## 7.3 Zones non couvertes

| Zone | Raison | Risque |
|---|---|---|
| Dépôts Firestore | Nécessitent un émulateur ou un projet de test | Moyen : erreurs de chemin ou de règle non détectées |
| Règles de sécurité | Aucun test `@firebase/rules-unit-testing` | Élevé : une règle trop permissive passerait inaperçue |
| Widgets | Aucun test `testWidgets` | Moyen : régressions d'interface |
| Parcours complets | Aucun test d'intégration | Moyen : enchaînements non vérifiés |
| Appel IA réel | Dépend d'un service externe | Faible : la partie testable est isolée |

## 7.4 Difficultés rencontrées et solutions

Ces difficultés sont déduites des commentaires du code et des choix d'implémentation ; chaque
ligne renvoie à un endroit précis du dépôt.

| Difficulté | Symptôme | Solution retenue | Preuve |
|---|---|---|---|
| Représentation de l'argent | `0.1 + 0.2 != 0.3`, totaux faux | Entiers en millimes | `money.dart` |
| Reste de division | 47 350 / 3 non entier | Distribution du reste aux premiers participants | `partageEgal` |
| Suppression des sous-collections | Documents orphelins | Vidage par lots de 400 | `_viderSousCollection` |
| Index composite | Erreur Firestore au premier lancement | Tri côté client | `_depuisSnapshot` |
| Assertions en release | Contrôles disparus | Contrôle dans le dépôt | `DepenseRepository.ajouter` |
| Réponse IA bavarde | `jsonDecode` échoue | Extraction entre accolades | `extraireJson` |
| Champs IA incertains | Données fausses acceptées | `champsDouteux` + écran de vérification | `ticket.dart` |
| Écart lignes/total | Ticket incohérent enregistré | Case de confirmation obligatoire | `_valider` |
| Caméra indisponible | Écran noir | `errorBuilder` + saisie manuelle | `scanner_invitation_screen.dart` |
| App Check mal configuré | Démarrage bloqué | `try/catch` non bloquant | `app_check_service.dart` |
| Collision de code | Écrasement d'un groupe | Cinq tentatives + vérification d'existence | `creerGroupe` |
| Latence réseau | Attente infinie | `timeout` de 45 s + message | `lecture_ticket.dart` |
| Nombre de lectures | Relecture des profils | Cache statique | `UtilisateurRepository` |

**Suppression en cascade.** Firestore ne supprime pas les sous-collections : une première
version aurait laissé des dépenses invisibles mais facturées. La solution boucle par lots de
400 (`limit(400)`), supprime chaque document avec `batch.delete` et termine par le document
parent. La limite assumée est l'absence d'atomicité : une coupure réseau entre deux lots
laisse un état partiel ; une Cloud Function serait plus robuste.

**L'IA qui répond en Markdown.** Malgré la consigne, un modèle peut entourer la réponse de
balises. `extraireJson` prend la première accolade ouvrante et la dernière fermante, ce qui
fonctionne dans la majorité des cas ; si la réponse contient plusieurs objets, `jsonDecode`
échoue et l'utilisateur reçoit un message lui proposant la saisie manuelle.

**Double validation du total.** Le total est vérifié dans `TicketLu.depuisJson` (obligatoire
et strictement positif) puis dans le formulaire (`parseMillimes > 0`) : la première protège
contre une lecture IA invalide, la seconde contre une modification manuelle ultérieure.

---

# 8. Conclusion générale

Le projet **Dépenses partagées** répond à un besoin simple mais réel : suivre des frais
communs sans calcul manuel et sans contestation. L'application couvre l'ensemble du parcours :
création de compte, constitution d'un groupe, invitation par code ou QR, saisie de dépenses,
répartition égale ou personnalisée, calcul des soldes, suggestions de remboursements,
historique, statistiques et lecture de tickets par intelligence artificielle.

Trois choix techniques structurants se dégagent. **Le modèle monétaire** d'abord : en
représentant tous les montants en millimes entiers, le projet élimine par construction les
erreurs d'arrondi ; la répartition égale distribue le reste au millime près et les tests
vérifient que la somme des parts reste égale au montant. **La séparation des
responsabilités** ensuite : les écrans ne connaissent pas Firebase, les dépôts traduisent les
modèles en documents, les services de calcul sont du Dart pur — ce qui a permis 73 tests
unitaires exécutés en quelques secondes. **La place laissée à l'utilisateur dans la lecture de
ticket** enfin : l'IA préremplit mais ne décide pas ; les champs incertains sont signalés, un
écart doit être confirmé et la photo n'est jamais conservée.

Le projet comporte des limites clairement identifiées : règles Firestore non prouvées comme
déployées, somme des parts non validée côté serveur, absence de tests d'intégration, signature
debug, dépendance à un service externe pour l'IA, et quelques incohérences de libellés ou de
commentaires. Ces limites ne remettent pas en cause le fonctionnement observé, mais elles
tracent une feuille de route précise.

En conclusion, le projet atteint les objectifs fixés : il fournit une application
fonctionnelle, cohérente et vérifiée, dont la logique financière est explicable et testée. Il
constitue une base solide pour des évolutions telles que les notifications, l'export, le
multi-devises ou la validation serveur, sans qu'il soit nécessaire de réécrire l'architecture.

---

# 9. Éléments non trouvés dans le code

Cette section recense ce qui **n'existe pas** dans le dépôt, ce qui n'est **pas vérifiable**
par simple lecture, ou ce qui doit être **complété par l'auteur**. Le détail complet figure
dans le rapport intégral ; les éléments principaux sont résumés ici.

**Informations à compléter (page de garde).** Nom et prénom de l'étudiant, nom de l'encadrant,
filière exacte, numéro de groupe, logo de l'établissement — tous absents du dépôt.

**Éléments visuels.** Le dépôt ne contient aucune capture d'écran (hors icônes Flutter), aucune
maquette, icône et écran de démarrage par défaut, aucun diagramme UML exporté. Les captures
présentées au chapitre 10 ont été réalisées pour ce rapport à partir de l'application en
fonctionnement.

**Preuves d'exploitation.** Règles et index Firestore présents mais sans trace de déploiement ;
activation de Firebase AI Logic et configuration d'App Check non prouvées ; aucun APK/AAB ;
signature de release absente (`build.gradle.kts` utilise la signature debug) ; identifiant
`com.example.depenses_partagees` à renommer avant publication.

**Tests et qualité.** Aucun test des règles Firestore, des widgets, des dépôts ni
d'intégration ; aucun rapport de couverture ni workflow d'intégration continue ; 17 `info`
d'analyse statique sur l'import Material.

**Fonctionnalités absentes.** Notifications push, export PDF/CSV, paiement en ligne,
multi-devises réel, dépenses récurrentes, suppression de compte, politique de confidentialité,
expiration d'invitation, pagination, thème sombre, internationalisation, accessibilité,
journal d'audit.

**Documentation.** README par défaut, aucune licence, aucun journal de bord ni planning.

**Points à corriger (existants mais incohérents).** Le commentaire annonce le retrait de `L`
alors que `L` figure dans l'alphabet ; l'interface promet « le plus petit nombre de
virements » ; `remboursements.create` ignore `groupeActif` ; la somme des parts n'est pas
vérifiée côté serveur ; `payeur` et clés de `parts` non vérifiés ; le départ à solde nul n'est
imposé que par l'interface ; le cache des noms n'est jamais invalidé ; la suppression de groupe
n'est pas atomique ; un message d'erreur brut subsiste dans l'écran profil ; `intl` et
`cupertino_icons` sont déclarés mais inutilisés.

# 10. Aperçus de l'interface (captures d'écran)

Les captures qui suivent sont **réelles** : elles proviennent de l'application en
fonctionnement (build web Flutter, fenêtre au format téléphone), alimentée par un groupe de
démonstration de trois membres (« Coloc Gafsa ») et des données de test. Elles ne figurent pas
dans le dépôt : elles ont été prises pour ce rapport, afin d'illustrer concrètement le
comportement décrit dans les chapitres précédents.

**Authentification.**

<div class="figure pair">
<div class="item"><img src="docs/captures/09-01-auth-connexion.png" alt="Connexion"><div class="cap">Connexion — mode « Se connecter ».</div></div>
<div class="item"><img src="docs/captures/09-02-auth-inscription.png" alt="Inscription"><div class="cap">Inscription — champ Nom visible.</div></div>
</div>

**Groupes.**

<div class="figure pair">
<div class="item"><img src="docs/captures/09-03-accueil.png" alt="Mes groupes"><div class="cap">« Mes groupes » — solde personnel sur chaque carte.</div></div>
<div class="item"><img src="docs/captures/09-04-actions-groupe.png" alt="Actions groupe"><div class="cap">Feuille d'actions : créer, rejoindre, scanner.</div></div>
</div>

<div class="figure pair">
<div class="item"><img src="docs/captures/09-05-groupe-depenses.png" alt="Dépenses du groupe"><div class="cap">Détail d'un groupe — onglet Dépenses.</div></div>
<div class="item"><img src="docs/captures/09-06-groupe-archive.png" alt="Groupe archivé"><div class="cap">Groupe archivé — bandeau et menu du créateur.</div></div>
</div>

**Dépenses, répartition et profil.**

<div class="figure pair">
<div class="item"><img src="docs/captures/09-07-liste-depenses.png" alt="Filtre catégorie"><div class="cap">Liste de dépenses filtrée par catégorie.</div></div>
<div class="item"><img src="docs/captures/09-11-nouvelle-depense.png" alt="Nouvelle dépense"><div class="cap">Formulaire de dépense, répartition égale.</div></div>
</div>

<div class="figure pair">
<div class="item"><img src="docs/captures/09-12-repartition-libre.png" alt="Répartition libre"><div class="cap">Répartition personnalisée (12 / 8 / 10 DT) et aperçu.</div></div>
<div class="item"><img src="docs/captures/09-18-profil.png" alt="Profil"><div class="cap">Écran Profil — nom et e-mail.</div></div>
</div>

**Soldes, remboursements, statistiques et scanner.**

<div class="figure pair">
<div class="item"><img src="docs/captures/09-08-soldes.png" alt="Soldes"><div class="cap">Soldes des trois membres, remboursements déduits.</div></div>
<div class="item"><img src="docs/captures/09-09-remboursements.png" alt="Remboursements"><div class="cap">Virements suggérés et historique.</div></div>
</div>

<div class="figure pair">
<div class="item"><img src="docs/captures/09-10-statistiques.png" alt="Statistiques"><div class="cap">Statistiques — total, camembert, barres par mois.</div></div>
<div class="item"><img src="docs/captures/09-16-scanner-qr.png" alt="Scanner QR"><div class="cap">Scanner QR — état sans caméra (permission refusée).</div></div>
</div>

> **Captures non incluses.** Trois écrans dépendent de la lecture d'un ticket par l'IA et
> exigent une photo prise depuis l'appareil : la carte d'écart du formulaire de dépense et les
> deux états de l'écran de vérification (ticket cohérent / incohérent). La boîte de dialogue
> d'invitation, elle, ne s'affiche pas dans la version web utilisée pour les captures : sa mise
> en page échoue (« RenderBox was not laid out: RenderIntrinsicWidth »), défaut constaté dans
> l'application.

---

**Fin du rapport condensé.**

*Document rédigé à partir du code source du projet `depenses_partagees`, version 1.0.0+1, le
18 novembre 2026. Version condensée « cœur technique » : conception, architecture, base de
données, réalisation, sécurité et tests, avec 6 diagrammes et 14 captures d'écran réelles. Le
rapport intégral (16 chapitres, ~26 800 mots) reste disponible séparément.*
