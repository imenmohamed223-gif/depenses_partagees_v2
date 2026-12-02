# Dépenses partagées

## Application mobile de gestion de dépenses entre colocataires, amis et voyageurs

**Rapport final de projet — Mini-projet 7**

| | |
|---|---|
| **Établissement** | ISAE Gafsa — Université de Gafsa |
| **Département** | Informatique de Gestion |
| **Module** | Mini-projet 7 |
| **Année universitaire** | 2026 / 2027 |
| **Réalisé par** | Imen Mohamed |
| **Nature du travail** | Travail individuel |
| **Encadré par** | [À COMPLÉTER : nom de l'encadrant] |
| **Technologies** | Flutter, Dart, Firebase (Auth, Firestore, AI Logic, App Check) |
| **Version analysée** | `depenses_partagees` 1.0.0+1 |
| **Environnement vérifié** | Flutter 3.50.0 stable — Dart 3.14.0 |
| **Date du rapport** | 19 novembre 2026 |

---

## Remerciements

Je remercie mon encadrant pour ses conseils et sa disponibilité tout au long de ce
mini-projet. Je remercie également l'ensemble du corps enseignant du département
d'Informatique de Gestion de l'ISAE Gafsa pour la qualité de la formation reçue.
Ce travail a été réalisé de façon **individuelle**.

---

## Sommaire

1. Introduction
2. Analyse des besoins et fonctionnalités
3. Technologies utilisées
4. Architecture de l'application
5. Base de données Firestore
6. Fonctionnement écran par écran
7. Les calculs, pas à pas
8. Lecture d'un ticket par l'IA
9. Sécurité
10. Interface et design
11. Tests effectués et difficultés rencontrées
12. Limites et perspectives
13. Conclusion
14. Annexes : glossaire et commandes

---

## 1. Introduction

### 1.1 Le problème

Quand plusieurs personnes vivent ensemble (colocataires, amis en voyage, famille),
elles partagent sans arrêt des dépenses : les courses, l'électricité, le loyer, un
restaurant. Très vite, personne ne sait plus « qui doit combien à qui ». Sur un
cahier ou dans une conversation de groupe, les comptes deviennent faux et les
petits arrangements s'oublient.

### 1.2 La solution proposée

**Dépenses partagées** est une application mobile qui règle ce problème. Chaque
personne note ce qu'elle a payé ; l'application calcule automatiquement le solde
de chacun, puis propose **le plus petit nombre de virements** pour remettre les
comptes à zéro.

### 1.3 Objectifs

- Créer un compte personnel.
- Créer un **groupe** (par exemple « Coloc Gafsa ») et y inviter des amis.
- Ajouter des dépenses, en les partageant à parts égales ou librement.
- Voir en temps réel **qui doit quoi**.
- Enregistrer les remboursements réellement effectués.
- (Bonus) Lire automatiquement un ticket de caisse à partir d'une photo, grâce à
  l'intelligence artificielle.

### 1.4 Comment lire ce rapport

Ce rapport s'adresse à un lecteur qui ne connaît ni le projet, ni Flutter, ni
Firebase. Chaque terme technique est donc expliqué à sa première apparition avec
une comparaison simple. Le rapport décrit **uniquement ce que fait réellement le
code**. Partout où une information manque (par exemple le nom de l'encadrant),
la mention `[À COMPLÉTER : …]` est utilisée : rien n'est inventé.

---

## 2. Analyse des besoins et fonctionnalités

### 2.1 Les acteurs

| Acteur | Qui est-ce ? | Ce qu'il peut faire |
|---|---|---|
| **Visiteur** | Personne non connectée | Créer un compte, se connecter, réinitialiser son mot de passe |
| **Utilisateur (membre)** | Personne connectée et membre d'un groupe | Créer un groupe, ajouter des dépenses, voir les soldes, enregistrer un remboursement |
| **Créateur du groupe** | Le membre qui a créé le groupe | Les droits du membre, plus : renommer le groupe, l'archiver, le supprimer |

*Règle importante :* on ne peut **quitter un groupe que si son solde est nul**
(sinon on partirait en laissant une dette). Cette règle est vérifiée par
l'interface avant d'autoriser le départ.

### 2.2 Les besoins fonctionnels (F1 à F9)

| Réf. | Fonctionnalité | Priorité | Implémentation constatée |
|---|---|---|---|
| **F1** | Compte | Obligatoire | Inscription, connexion, profil, déconnexion, réinitialisation du mot de passe par e-mail. **Réalisé.** |
| **F2** | Groupes | Obligatoire | Création avec nom et devise TND, code à 6 caractères, QR code, adhésion, départ si solde nul. **Réalisé.** |
| **F3** | Ajouter une dépense | Obligatoire | Montant, date, catégorie, payeur, partage égal ou libre. **Réalisé.** |
| **F4** | Liste des dépenses | Obligatoire | Liste en temps réel, filtre par catégorie, modification/suppression par l'auteur. **Réalisé.** |
| **F5** | Soldes | Obligatoire | Total payé, part de chacun, solde coloré (positif / négatif / nul). **Réalisé.** |
| **F6** | Remboursements | Obligatoire | Virements suggérés + historique des remboursements enregistrés. **Réalisé.** |
| **F7** | Lecture d'un ticket par l'IA | Obligatoire | Code complet (photo → JSON → vérification). **Non éprouvé sur un vrai ticket** (voir §8). |
| **F8** | Statistiques | Bonus | Totaux par catégorie et par mois, moyenne. **Réalisé.** |
| **F9** | Répartition par ligne de ticket | Bonus | **Non réalisé** (l'IA lit les lignes mais on ne les répartit pas individuellement). |

### 2.3 Tableau de synthèse « réalisée oui / non »

| Fonctionnalité | Priorité | Réalisée ? |
|---|---|---|
| F1 — Compte | Obligatoire | **Oui** |
| F2 — Groupes | Obligatoire | **Oui** |
| F3 — Ajouter une dépense | Obligatoire | **Oui** |
| F4 — Liste des dépenses | Obligatoire | **Oui** |
| F5 — Soldes | Obligatoire | **Oui** |
| F6 — Remboursements | Obligatoire | **Oui** |
| F7 — Lecture de ticket par IA | Obligatoire | **Oui (code), non validé sur ticket réel** |
| F8 — Statistiques | Bonus | **Oui** |
| F9 — Répartition par ligne | Bonus | **Non** |

### 2.4 Besoins non fonctionnels

- **Temps réel :** un changement (dépense ajoutée, membre rejoint) apparaît sans
  recharger l'écran.
- **Sécurité :** un membre ne voit que les groupes auxquels il appartient.
- **Robustesse :** les erreurs techniques sont traduites en phrases claires.
- **Lisibilité :** interface en français, couleurs sobres, gros chiffres.

---

## 3. Technologies utilisées

Le projet repose sur trois briques : Flutter (l'affichage), Dart (le langage) et
Firebase (tout ce qui est en ligne).

| Technologie | Rôle | Analogie simple |
|---|---|---|
| **Flutter** | Construit l'interface sur Android, iOS et Web à partir d'un seul code | Une « imprimerie » qui dessine l'écran |
| **Dart** | Le langage dans lequel on écrit le code Flutter | La langue dans laquelle on donne les ordres |
| **Firebase Authentication** | Gère les comptes (e-mail + mot de passe) | Un « videur » qui vérifie les cartes d'identité |
| **Cloud Firestore** | Base de données en ligne, synchronisée en temps réel | Un **classeur géant en ligne** partagé |
| **Firebase AI Logic** | Envoie la photo d'un ticket à un modèle d'IA | Un « lecteur automatique » de tickets |
| **Firebase App Check** | Vérifie que les appels viennent bien de l'application | Un **tampon de sécurité** sur les requêtes |

### 3.1 Les paquets (bibliothèques) utilisés

| Paquet | Version | À quoi il sert |
|---|---|---|
| `firebase_core` | ^5.1.0 | Démarrage de Firebase |
| `firebase_auth` | ^7.0.1 | Comptes et connexion |
| `cloud_firestore` | ^7.1.0 | Base de données |
| `firebase_ai` | ^5.1.0 | Lecture de ticket par IA |
| `firebase_app_check` | ^0.5.1 | Protection anti-abus |
| `provider` | ^6.1.5+1 | Partage de l'état (utilisateur connecté) entre écrans |
| `image_picker` | ^1.2.4 | Choisir / photographier une image |
| `flutter_image_compress` | ^2.5.1 | Compresser la photo avant l'envoi |
| `qr_flutter` | ^4.1.0 | Afficher un QR code |
| `mobile_scanner` | ^7.5.0 | Scanner un QR code avec la caméra |
| `fl_chart` | ^1.3.0 | Graphiques (camembert, barres) |
| `intl` | ^0.20.3 | Déclaré mais **non utilisé** dans le code actuel |
| `cupertino_icons` | ^1.0.8 | Déclaré mais **non utilisé** |

### 3.2 Le langage et la version

- **Dart** est un langage **typé** : chaque variable a un type (un entier, un
  texte, une liste…). Le compilateur détecte donc beaucoup d'erreurs avant même
  d'exécuter l'application.
- Environnement vérifié : **Flutter 3.50.0 / Dart 3.14.0**.

---

## 4. Architecture de l'application

### 4.1 Principe : des couches séparées

L'application est découpée en **couches**. Chaque couche a un seul rôle et ne
parle qu'à la couche juste en dessous.

```mermaid
flowchart TD
    UI["Écrans et widgets<br/>(ce que l'utilisateur voit)"] --> P["Providers<br/>(état partagé)"]
    UI --> R["Dépôts / Repositories<br/>(accès aux données)"]
    UI --> S["Services métier<br/>(calculs, règles)"]
    R --> FB["Firebase<br/>(Auth + Firestore + IA)"]
    S --> M["Modèles<br/>(Groupe, Dépense, Remboursement)"]
```

| Couche | Dossier | Rôle |
|---|---|---|
| Interface | `lib/screens/`, `lib/widgets/` | Affiche et réagit aux clics |
| État | `lib/providers/` | Retient « qui est connecté » |
| Dépôts | `lib/repositories/` | Seuls à parler à Firestore |
| Services | `lib/services/` | Calculs, sécurité, IA, règles métier |
| Modèles | `lib/models/` | Structures de données en Dart pur |
| Utilitaires | `lib/utils/` | Formatage des montants et des dates |

### 4.2 La règle d'or : « un widget ne parle jamais directement à Firebase »

C'est la règle la plus importante du projet. Un **widget** (un morceau d'écran)
n'écrit jamais `FirebaseFirestore.instance...`. Il passe toujours par un **dépôt**
(une classe dédiée). Pourquoi ?

- **Testabilité :** on peut tester les calculs sans connexion Internet.
- **Clarté :** si la base change, on ne modifie qu'un seul fichier.
- **Sécurité :** les règles métier restent au même endroit.

Exemple concret : l'écran « Mes groupes » demande la liste à `GroupeRepository`,
jamais à Firestore directement.

```dart
// lib/screens/accueil_screen.dart
final _groupes = GroupeRepository();               // on passe par le dépôt

StreamBuilder<List<Groupe>>(
  stream: _groupes.mesGroupes(uid),                // le dépôt interroge Firestore
  builder: (context, snapshot) {
    final groupes = snapshot.data ?? const [];
    // ... l'écran ne fait qu'afficher
  },
);
```

### 4.3 Le flux de données

Quand une dépense est ajoutée, voici le chemin parcouru :

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant E as Écran du groupe
    participant D as DepenseRepository
    participant F as Firestore
    U->>E: Appuie sur « Enregistrer »
    E->>D: ajouter(depense)
    D->>F: set(...) dans groupes/{id}/depenses
    F-->>D: confirmation
    F-->>E: snapshot mis à jour (temps réel)
    E->>E: recalcule soldes et virements
    E-->>U: l'écran se rafraîchit tout seul
```

Point technique important : les flux (`Stream`) sont créés **une seule fois** par
écran, dans des champs `late final`, et non à chaque reconstruction.

```dart
// lib/screens/groupe_detail_screen.dart
late final Stream<Groupe?> _groupeStream = _groupes.observerGroupe(widget.groupeId);
late final Stream<List<Depense>> _depensesStream = _depenses.observerDepenses(widget.groupeId);
late final Stream<List<Remboursement>> _remboursementsStream =
    _remboursements.observerRemboursements(widget.groupeId);
```

---

## 5. Base de données Firestore

### 5.1 Firestore en une phrase

Firestore range les données dans des **collections** (des tiroirs) qui contiennent
des **documents** (des fiches). Une fiche peut elle-même contenir d'autres
tiroirs : on parle de **sous-collections**. Le tout se met à jour en direct chez
tous les utilisateurs connectés.

### 5.2 Les collections du projet

| Collection | Chemin | Contenu |
|---|---|---|
| `users` | `users/{uid}` | Le profil public : nom, e-mail, date de création |
| `groupes` | `groupes/{code}` | Un groupe ; **l'identifiant du document est le code d'invitation** |
| `depenses` | `groupes/{groupeId}/depenses/{depenseId}` | Les dépenses du groupe |
| `remboursements` | `groupes/{groupeId}/remboursements/{id}` | Les remboursements enregistrés |
| `codes` | — | **Non utilisée** (voir justification ci-dessous) |

```mermaid
flowchart TD
    U["users / {uid}"]
    G["groupes / {code}"]
    G --> D["depenses / {id}"]
    G --> R["remboursements / {id}"]
```

### 5.3 Exemple de document (JSON)

Voici à quoi ressemble réellement un groupe et une dépense stockés dans Firestore :

```json
// groupes/K7M2QP
{
  "nom": "Coloc Gafsa",
  "devise": "TND",
  "createur": "uid_d_ali",
  "membres": ["uid_d_ali", "uid_de_bilel", "uid_de_chaima"],
  "creeLe": "2026-11-10T08:30:00.000Z",
  "archive": false
}
```

```json
// groupes/K7M2QP/depenses/d1
{
  "montant": 60000,
  "categorie": "courses",
  "payeur": "uid_d_ali",
  "parts": { "uid_d_ali": 20000, "uid_de_bilel": 20000, "uid_de_chaima": 20000 },
  "date": "2026-11-12T19:05:00.000Z",
  "auteur": "uid_d_ali",
  "groupeId": "K7M2QP"
}
```

Deux conventions à retenir :

- **Les montants sont des entiers en millimes.** `60000` signifie 60,000 DT.
  Le **millime** est la plus petite pièce du dinar : 1 dinar = 1 000 millimes.
  On évite ainsi les erreurs d'arrondi des nombres à virgule.
- **Les dates sont en ISO 8601 UTC**, puis relues en heure locale.

### 5.4 Pourquoi avoir supprimé la collection `codes` ?

Le cahier des charges proposait une collection `codes/{code}` qui aurait fait le
lien entre un code et un groupe. Le code réel a fait un **autre choix** :

- L'identifiant du document `groupes/{code}` **est** le code d'invitation.
- Avantage : un code ne peut jamais pointer vers un groupe supprimé.
- Avantage : les règles de sécurité vérifient directement l'existence du groupe.

```dart
// lib/repositories/groupe_repository.dart
// Choix assumé : l'identifiant du document `groupes/{id}` est le code
// d'invitation. Le cahier des charges propose une collection `codes/{code}` ;
// avec un seul document, un code ne peut pas pointer vers un groupe supprimé.
```

### 5.5 `firestore.indexes.json`

Ce fichier est **vide** : le projet n'utilise aucun index composite. Le tri des
groupes se fait côté application.

```dart
// lib/repositories/groupe_repository.dart
// Tri côté client : évite de déployer un index composite.
groupes.sort((a, b) => b.creeLe.compareTo(a.creeLe));
```

---

## 6. Fonctionnement écran par écran

Cette section décrit les écrans principaux. Pour chacun : à quoi il sert, comment
on l'utilise, puis un court extrait de code.

### 6.1 Connexion / inscription (`auth_screen.dart`)

**À quoi ça sert :** entrer dans l'application. Un seul écran gère les deux modes
« Se connecter » et « Créer un compte ».

**Usage :** on saisit e-mail et mot de passe. Un lien permet de réinitialiser le
mot de passe par e-mail.

![Connexion](docs/captures/09-01-auth-connexion.png)

*Figure 1 — Écran de connexion.*

```dart
// lib/screens/auth_screen.dart
Future<void> _valider() async {
  if (!_formKey.currentState!.validate()) return;   // vérifie les champs
  setState(() => _chargement = true);
  try {
    if (_modeInscription) {
      await _auth.inscrire(nom: _nomCtrl.text, email: _emailCtrl.text,
          motDePasse: _mdpCtrl.text);
    } else {
      await _auth.connecter(email: _emailCtrl.text, motDePasse: _mdpCtrl.text);
    }
  } catch (e) {
    setState(() => _erreur = AuthService.messageErreur(e)); // message clair
  } finally {
    if (mounted) setState(() => _chargement = false);
  }
}
```

![Inscription](docs/captures/09-02-auth-inscription.png)

*Figure 2 — Écran d'inscription.*

### 6.2 Mes groupes (`accueil_screen.dart`)

**À quoi ça sert :** voir tous les groupes dont on est membre, avec son **solde
personnel** dans chacun.

**Usage :** on crée un groupe (nom + devise), on en rejoint un avec un code ou un
QR code, on ouvre un groupe d'un simple clic.

![Mes groupes](docs/captures/09-03-accueil.png)

*Figure 3 — Liste des groupes avec le solde personnel.*

```dart
// lib/repositories/groupe_repository.dart
/// Groupes dont [uid] est membre, du plus récent au plus ancien.
Stream<List<Groupe>> mesGroupes(String uid) {
  return _groupes
      .where('membres', arrayContains: uid)   // seulement mes groupes
      .snapshots()                            // mise à jour en temps réel
      .map(_depuisSnapshot);
}
```

### 6.3 Création d'un groupe

**À quoi ça sert :** créer un espace de dépenses partagées.

**Usage :** on donne un nom, l'application génère un **code à 6 caractères** que
les amis saisissent pour rejoindre le groupe.

```dart
// lib/services/code_invitation.dart
// On retire les caractères ambigus à l'oral ou à la saisie : O/0, I/1 et L.
const String alphabetInvitation = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String genererCodeInvitation({Random? aleatoire}) {
  final hasard = aleatoire ?? Random.secure();
  return List.generate(6, (_) => alphabetInvitation[hasard.nextInt(alphabetInvitation.length)]).join();
}
```

> **Remarque honnête.** Le commentaire annonce le retrait de `L`, mais `L` figure
> toujours dans l'alphabet : seuls `O`, `I`, `0` et `1` sont réellement retirés.

### 6.4 Inviter / scanner un code (`dialogue_invitation.dart`, `scanner_invitation_screen.dart`)

**À quoi ça sert :** partager le code d'invitation, avec un QR code à scanner.

**Usage :** on affiche le code (copiable) et le QR ; l'ami le scanne avec la
caméra, ou saisit le code à la main.

[CAPTURE À INSÉRER : dialogue « Inviter des amis »]

![Scanner le QR](docs/captures/09-16-scanner-qr.png)

*Figure 4 — Écran de scan du QR code.*

```dart
// lib/screens/scanner_invitation_screen.dart
// L'écran ne connaît pas Firestore : il rend un code valide à l'écran
// « Mes groupes », qui effectue ensuite l'adhésion.
Future<void> _detecter(BarcodeCapture capture) async {
  if (_traite) return;
  for (final barcode in capture.barcodes) {
    final valeur = barcode.rawValue;
    if (valeur == null) continue;
    final code = normaliserCode(valeur);
    if (!codeInvitationValide(code)) return;      // code invalide : on s'arrête
    _traite = true;
    await _controleur.stop();
    if (mounted) Navigator.of(context).pop(code);  // rend le code à l'accueil
    return;
  }
}
```

> **Bug réel connu.** Le dialogue d'invitation ne s'affiche pas dans la version
> web (erreur `RenderBox was not laid out`, due au `QrImageView` dans un
> `AlertDialog`). C'est pourquoi aucune capture de ce dialogue n'est fournie.

### 6.5 Détail d'un groupe (`groupe_detail_screen.dart`)

**À quoi ça sert :** le cœur de l'application. Quatre onglets : **Dépenses**,
**Soldes**, **Remboursements**, **Statistiques**.

**Usage :** on choisit un onglet ; le menu permet de renommer, archiver,
supprimer le groupe ou le quitter.

![Détail du groupe](docs/captures/09-05-groupe-depenses.png)

*Figure 5 — Détail d'un groupe, onglet « Dépenses ».*

```dart
// lib/screens/groupe_detail_screen.dart
late final Stream<Groupe?> _groupeStream = _groupes.observerGroupe(widget.groupeId);
late final Stream<List<Depense>> _depensesStream = _depenses.observerDepenses(widget.groupeId);
late final Stream<List<Remboursement>> _remboursementsStream =
    _remboursements.observerRemboursements(widget.groupeId);
```

![Actions du groupe](docs/captures/09-04-actions-groupe.png)

*Figure 6 — Menu d'actions sur un groupe.*

### 6.6 Ajouter une dépense (`nouvelle_depense_screen.dart`)

**À quoi ça sert :** enregistrer une dépense et la répartir entre les membres.

**Usage :** on saisit le montant, la date, la catégorie, qui a payé, puis on
choisit **partage égal** ou **répartition libre**.

![Nouvelle dépense](docs/captures/09-11-nouvelle-depense.png)

*Figure 7 — Formulaire d'ajout d'une dépense.*

```dart
// lib/repositories/depense_repository.dart
Future<Depense> ajouter(Depense depense) async {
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

![Répartition libre](docs/captures/09-12-repartition-libre.png)

*Figure 8 — Répartition libre de la dépense.*

### 6.7 Liste des dépenses (`onglet_depenses.dart`)

**À quoi ça sert :** voir toutes les dépenses, filtrées par catégorie.

**Usage :** on filtre avec des puces ; seul **l'auteur** d'une dépense peut la
modifier ou la supprimer.

![Liste des dépenses](docs/captures/09-07-liste-depenses.png)

*Figure 9 — Liste des dépenses avec filtre par catégorie.*

### 6.8 Soldes (`onglet_soldes.dart`)

**À quoi ça sert :** montrer, pour chaque membre, **ce qu'il a payé**, **sa part**
et son **solde**. Vert = on lui doit de l'argent, rouge = il doit de l'argent.

![Soldes](docs/captures/09-08-soldes.png)

*Figure 10 — Onglet « Soldes ».*

```dart
// lib/widgets/onglet_soldes.dart
final soldes = calculerSoldes(groupe.membres, depenses, remboursements);
final totalPaye = {for (final m in groupe.membres) m: 0};
final partDue = {for (final m in groupe.membres) m: 0};
for (final depense in depenses) {
  totalPaye[depense.payeur] = (totalPaye[depense.payeur] ?? 0) + depense.montant;
  depense.parts.forEach((m, part) => partDue[m] = (partDue[m] ?? 0) + part);
}
// ... puis chaque membre voit son total payé, sa part et son solde coloré
```

### 6.9 Remboursements (`onglet_remboursements.dart`)

**À quoi ça sert :** proposer les **virements** qui remettent les comptes à zéro,
et garder l'historique des remboursements effectués.

**Usage :** on appuie sur « Enregistrer » à côté d'un virement suggéré pour le
noter comme réellement effectué.

![Remboursements](docs/captures/09-09-remboursements.png)

*Figure 11 — Virements suggérés et historique.*

### 6.10 Statistiques (`onglet_statistiques.dart`, F8)

**À quoi ça sert :** visualiser les dépenses par **catégorie** (camembert) et par
**mois** (barres), avec le total et la moyenne.

![Statistiques](docs/captures/09-10-statistiques.png)

*Figure 12 — Statistiques par catégorie et par mois.*

### 6.11 Profil (`profil_screen.dart`, F1)

**À quoi ça sert :** voir et modifier son nom, se déconnecter.

![Profil](docs/captures/09-18-profil.png)

*Figure 13 — Écran de profil.*

### 6.12 Groupe archivé

**À quoi ça sert :** un groupe archivé reste consultable mais n'accepte plus de
nouvelles dépenses ni de nouveaux membres.

![Groupe archivé](docs/captures/09-06-groupe-archive.png)

*Figure 14 — Un groupe archivé.*

---

## 7. Les calculs, pas à pas

### 7.1 Les trois règles de calcul

1. **Qui paie est crédité** du montant total qu'il a avancé.
2. **Chaque participant est débité** de sa part.
3. **Un remboursement** augmente le solde de celui qui rembourse et diminue celui
   qui reçoit (puisqu'il a été payé).

Un solde **positif** signifie « on lui doit de l'argent ». Un solde **négatif**
signifie « il doit de l'argent ».

```dart
// lib/services/calcul.dart
Map<String, int> calculerSoldes(List<String> membres, List<Depense> depenses,
    List<Remboursement> remboursements) {
  final soldes = {for (final m in membres) m: 0};
  for (final d in depenses) {
    soldes[d.payeur] = (soldes[d.payeur] ?? 0) + d.montant; // crédité
    d.parts.forEach((uid, part) => soldes[uid] = (soldes[uid] ?? 0) - part); // débité
  }
  for (final r in remboursements) {
    soldes[r.de] = (soldes[r.de] ?? 0) + r.montant;
    soldes[r.a]  = (soldes[r.a]  ?? 0) - r.montant;
  }
  return soldes;
}
```

### 7.2 Le partage égal sans perte de millime

Quand on partage 10,000 DT (10 000 millimes) entre 3 personnes, la division tombe
mal. L'application distribue le **reste** aux premiers participants pour que la
somme soit **exactement** égale au montant.

```dart
// lib/utils/money.dart
/// 10000 entre 3 -> [3334, 3333, 3333] ; la somme est toujours exacte
List<int> partageEgal(int montant, int nbParticipants) {
  final base = montant ~/ nbParticipants;
  final reste = montant % nbParticipants;
  return List.generate(nbParticipants, (i) => i < reste ? base + 1 : base);
}
```

### 7.3 Exemple chiffré complet : Ali, Bilel et Chaima

Groupe « Coloc Gafsa », 3 membres, toutes les dépenses **partagées à parts
égales** :

| Dépense | Catégorie | Montant | Payé par | Part de chacun |
|---|---|---|---|---|
| D1 | Courses | 60,000 DT | Ali | 20,000 DT |
| D2 | Restauration | 30,000 DT | Bilel | 10,000 DT |
| D3 | Factures | 45,000 DT | Chaima | 15,000 DT |
| **Total** | | **135,000 DT** | | |

**Étape 1 — Créditer les payeurs et débiter les parts.**

| Membre | A payé (+) | Sa part totale (−) | **Solde** |
|---|---|---|---|
| Ali | +60,000 | −20,000 −10,000 −15,000 = −45,000 | **+15,000 DT** |
| Bilel | +30,000 | −45,000 | **−15,000 DT** |
| Chaima | +45,000 | −45,000 | **0 DT** |
| **Vérification** | | | **15 000 − 15 000 + 0 = 0** ✔ |

La somme des soldes vaut toujours **zéro** : c'est la preuve que le calcul est
juste.

**Étape 2 — Proposer les virements.** L'algorithme prend le plus gros débiteur
(Bilel, −15 000) et le plus gros créancier (Ali, +15 000), puis les solde.

**Résultat : Bilel rembourse 15,000 DT à Ali.** Après ce virement, tout le monde
est à zéro.

### 7.4 L'algorithme des virements

Le principe est simple : tant qu'il reste un débiteur et un créancier, on
transfère le plus petit des deux montants.

```dart
// lib/services/calcul.dart
final dette = -restes[debiteur]!;   // ce que le débiteur doit
final credit = restes[creancier]!;  // ce que le créancier attend
final montant = dette < credit ? dette : credit;
virements.add(Virement(de: debiteur!, a: creancier!, montant: montant));
restes[debiteur!]  = restes[debiteur]!  + montant;
restes[creancier!] = restes[creancier]! - montant;
```

> **Remarque honnête.** L'interface promet « le plus petit nombre de virements ».
> L'algorithme employé est un algorithme **glouton** : il produit **au plus n−1
> virements** pour n membres, mais il n'est pas toujours **optimal**. C'est une
> simplification assumée.

---

## 8. Lecture d'un ticket par l'IA

### 8.1 À quoi ça sert

Au lieu de recopier une facture à la main, on **photographie le ticket**. L'IA
lit les informations (commerce, date, total, catégorie, articles) et pré-remplit
le formulaire. L'utilisateur **vérifie** ensuite avant d'enregistrer.

### 8.2 Comment ça marche, étape par étape

1. L'utilisateur prend une photo (`image_picker`).
2. La photo est **compressée** (≈ 1280 px, qualité 80) pour aller plus vite.
3. Le service envoie la photo au modèle **Gemini** via Firebase AI Logic.
4. On impose une **consigne** et un **schéma JSON** : la réponse doit être un
   objet JSON au format exact.
5. Le JSON est converti en objet `TicketLu` (montants en millimes).
6. L'écran de **vérification** montre la photo, les champs lus et l'**écart**
   éventuel entre la somme des lignes et le total.
7. L'utilisateur **confirme** ou corrige, puis la dépense est créée.

### 8.3 La consigne donnée à l'IA

```dart
// lib/services/lecture_ticket.dart
Tu lis la photo d'un ticket de caisse tunisien.
Réponds uniquement avec un objet JSON valide, sans texte autour, au format :
{"commerce": "...", "date": "AAAA-MM-JJ", "total": 47.350, "devise": "TND",
 "categorie": "courses", "lignes": [{"libelle": "article", "montant": 8.400}]}
Règles :
- tous les montants sont en dinars, avec exactement 3 décimales ;
- la date est au format AAAA-MM-JJ et ne peut pas être dans le futur ;
- n'invente aucun montant : si une valeur est illisible, laisse-la absente.
```

### 8.4 Le schéma JSON imposé

Pour éviter les réponses fantaisistes, on décrit à l'avance la **forme** attendue :

```dart
// lib/services/lecture_ticket.dart
static final Schema _schemaTicket = Schema.object(properties: {
  'commerce': Schema.string(),
  'date': Schema.string(),
  'total': Schema.number(),
  'devise': Schema.string(),
  'categorie': Schema.enumString(enumValues: libellesCategories.keys.toList()),
  'lignes': Schema.array(items: Schema.object(properties: {
    'libelle': Schema.string(),
    'montant': Schema.number(),
  })),
});
```

### 8.5 Le modèle et ses paramètres

- Modèle utilisé : **`gemini-2.5-flash`**.
- `temperature: 0.1` : la réponse est **très peu créative**, donc plus fiable.
- Un **délai** limite le temps d'attente.

### 8.6 Les garde-fous (ce qui protège l'utilisateur)

| Garde-fou | Rôle |
|---|---|
| Schéma JSON imposé | Force une structure de réponse |
| Température basse | Réduit l'invention de valeurs |
| Consigne « n'invente aucun montant » | Limite les hallucinations |
| Conversion en millimes | Évite les erreurs de virgule flottante |
| Champs « douteux » signalés | L'IA indique ce qu'elle n'a pas lu avec certitude |
| Écran de vérification | L'utilisateur **valide** avant enregistrement |
| Contrôle de l'écart lignes/total | Détecte une incohérence |

### 8.7 Les limites de l'IA (à dire honnêtement)

- **Code non éprouvé sur un vrai ticket.** La chaîne complète existe, mais la
  fonctionnalité F7 n'a **pas été testée sur une photo réelle** dans le cadre de
  ce projet.
- **L'IA peut se tromper** : chiffres mal lus, date fausse, catégorie mal
  choisie.
- **Dépendance à Internet** et au **quota gratuit** du service.
- **Pas de disponibilité partout** : certaines régions ne sont pas desservies.
- **La répartition par ligne (F9) n'est pas faite** : l'IA lit les articles, mais
  on ne les attribue pas individuellement à des personnes.
- **Aucune image n'est stockée** : la photo reste en mémoire et n'est jamais
  écrite dans Firestore.

### 8.8 Écran de vérification

[CAPTURE À INSÉRER : écran « Vérification du ticket » (photo + champs lus)]

[CAPTURE À INSÉRER : écran « Écart détecté » entre la somme des lignes et le total]

---

## 9. Sécurité

### 9.1 Deux niveaux de protection

1. **Les règles Firestore** (`firestore.rules`) : c'est le **serveur** qui décide
   qui a le droit de lire ou d'écrire. Impossible à contourner depuis
   l'application.
2. **App Check** : vérifie que les requêtes viennent bien de l'application
   officielle et non d'un script malveillant.

### 9.2 Les grands principes des règles

| Ressource | Lecture | Écriture |
|---|---|---|
| `users/{uid}` | Tout utilisateur connecté | **Seulement son propre** profil |
| `groupes/{id}` | Connecté (pour rejoindre) ; liste = ses groupes | Créateur pour renommer/archiver ; adhésion/départ contrôlés |
| `depenses` | **Membres du groupe** | Membres ; modifier/supprimer = **auteur** (ou créateur) |
| `remboursements` | **Membres du groupe** | Membres ; **jamais modifiables** (on supprime et recrée) |

```javascript
// firestore.rules
match /groupes/{groupeId} {
  allow get: if estConnecte();
  allow list: if estConnecte() && request.auth.uid in resource.data.membres;
  allow delete: if estCreateurDuGroupe(groupeId);
}
```

### 9.3 Les règles « fines »

- Un **non-membre** peut seulement **s'ajouter lui-même** à la liste des membres
  (`adhesionSeule`) — et uniquement si le groupe est **actif**.
- Un membre peut seulement **retirer son propre uid** (`departSeul`).
- Un **groupe archivé** refuse toute nouvelle dépense (`groupeActif`).

```javascript
// firestore.rules
// Un membre peut seulement retirer son propre uid de `membres`.
function departSeul() {
  return request.auth.uid in resource.data.membres
      && !(request.auth.uid in request.resource.data.membres)
      && resource.data.membres.hasAll(request.resource.data.membres)
      && request.resource.data.membres.size() == resource.data.membres.size() - 1;
}
```

### 9.4 Limites connues des règles (honnêteté)

Firestore ne sait **pas additionner** les valeurs d'une map dans une règle. Donc :

- **« somme des parts = montant »** n'est **pas vérifiée côté serveur** ; elle
  l'est dans le modèle (`assert`) et dans le dépôt (contrôle en release).
- Les champs **`payeur`** et les **clés de `parts`** ne sont **pas** contrôlés
  par les règles.
- Le **départ à solde nul** n'est imposé que par **l'interface**, pas par le
  serveur.
- La **suppression d'un groupe** n'est pas atomique (les sous-collections sont
  vidées d'abord).

---

## 10. Interface et design

### 10.1 Principes

- **Material 3** : la charte graphique récente de Google.
- **Palette pastel** : lavande, menthe et pêche, douces et lisibles.
- **Tout est centralisé** dans `lib/theme/app_theme.dart` : aucune couleur codée
  « en dur » dans les écrans.
- **Thèmes clair et sombre** fournis.

```dart
// lib/theme/app_theme.dart
abstract final class Palette {
  static const Color primaire    = Color(0xFF8B7CF6); // lavande
  static const Color secondaire  = Color(0xFF6FCFAE); // menthe
  static const Color tertiaire   = Color(0xFFFFB59E); // pêche
  static const Color fond        = Color(0xFFF8F7FF); // fond très clair
}
```

### 10.2 Tableau de la palette

| Rôle | Nom | Code | Aperçu |
|---|---|---|---|
| Couleur principale | Lavande | `#8B7CF6` | pastille violette |
| Lavande claire | Primaire clair | `#E9E5FF` | fond de pastille |
| Couleur secondaire | Menthe | `#6FCFAE` | pastille verte |
| Menthe foncée | Secondaire foncé | `#1F7A5C` | texte sur menthe |
| Couleur tertiaire | Pêche | `#FFB59E` | pastille orangée |
| Fond général | Fond | `#F8F7FF` | très clair |
| Surface (cartes) | Surface | `#FFFFFF` | blanc |
| Bordure douce | Bordure | `#ECE9FB` | — |
| Texte principal | Texte | `#2B2A3A` | gris très foncé |
| Texte secondaire | Texte secondaire | `#6E6B85` | gris |
| Solde positif | Solde positif | `#2E9E7A` | vert |
| Solde négatif | Solde négatif | `#D9576B` | rouge |
| Erreur | Erreur | `#D9576B` | rouge |
| Avertissement | Avertissement | `#E8A33D` | orange |

### 10.3 Éléments récurrents

- **Avatars à initiales** : chaque personne ou groupe reçoit une pastille de
  couleur **stable** (calculée à partir du nom), donc toujours la même.
- **Couleurs de catégories** : chaque catégorie garde la même couleur d'un
  graphique à l'autre (courses, restauration, transport…).
- **États vides** (`etat_vide.dart`) : quand une liste est vide, un message
  explique quoi faire au lieu d'afficher un écran blanc.

```dart
// lib/theme/app_theme.dart
Color couleurAvatar(String cle) {
  if (cle.isEmpty) return _pastelsAvatars.first;
  final somme = cle.codeUnits.fold<int>(0, (total, code) => total + code);
  return _pastelsAvatars[somme % _pastelsAvatars.length];
}
```

---

## 11. Tests effectués et difficultés rencontrées

### 11.1 Tests

- **73 tests unitaires**, tous réussis (`flutter test`).
- 10 fichiers de test, environ 710 lignes, dans le dossier `test/`.
- Les tests portent surtout sur la **logique pure** : calculs de soldes,
  virements, partage égal, conversion des montants, lecture d'un ticket (sans
  réseau), génération et validation des codes.

```dart
// test/ (extrait représentatif)
test('partageEgal ne perd aucun millime', () {
  final parts = partageEgal(10000, 3);   // 10,000 DT entre 3
  expect(parts, [3334, 3333, 3333]);
  expect(parts.reduce((a, b) => a + b), 10000); // somme exacte
});
```

- **`flutter analyze`** : 18 `info` seulement, toutes du même type
  (`deprecated_member_use` sur l'import `package:flutter/material.dart`, renommé
  `material_ui` par Flutter 3.50). **Aucune erreur, aucun avertissement.**

### 11.2 Difficultés rencontrées

| Difficulté | Comment elle a été traitée |
|---|---|
| **Erreurs d'arrondi des montants** | Tout stocker en **entiers de millimes** |
| **Synchronisation temps réel** | Utiliser les `Stream` Firestore (`snapshots`) |
| **Le QR code dans une boîte de dialogue (web)** | Bug connu, non résolu : `RenderBox was not laid out` |
| **Sécurité Firestore complexe** | Écrire des **fonctions de règles** réutilisables |
| **Coût d'un index composite** | Trier **côté client** (petit volume) |
| **Messages d'erreur techniques** | Un traducteur `messageErreurFirestore` |
| **L'IA peut inventer des valeurs** | Consigne stricte + schéma + vérification humaine |

---

## 12. Limites et perspectives

### 12.1 Limites actuelles

- **F7 non validé** sur un vrai ticket.
- **F9 (répartition par ligne) non réalisé.**
- **Virements non optimaux** (algorithme glouton).
- **Départ à solde nul** imposé seulement par l'interface.
- **Pas de vérification serveur** de la somme des parts.
- **Cache des noms jamais invalidé** : si un nom change, l'ancien peut rester.
- **Suppression de groupe non atomique.**
- Un **message d'erreur brut** subsiste dans l'écran profil.
- `intl` et `cupertino_icons` **déclarés mais inutilisés**.
- **Bug du dialogue d'invitation en web.**

### 12.2 Perspectives

- **Répartir les lignes d'un ticket** entre les personnes (F9).
- **Algorithme de virements optimal** (moins de transferts).
- **Valider F7** sur de vrais tickets et améliorer les consignes.
- **Historique des dépenses supprimées** (corbeille).
- **Notifications** quand une dépense est ajoutée.
- **Export PDF / CSV** des comptes d'un groupe.
- **Validation renforcée côté serveur** (Cloud Functions).
- **Plusieurs devises** par groupe (aujourd'hui TND par défaut).

---

## 13. Conclusion

Ce projet a permis de construire, de bout en bout, une application mobile
**fonctionnelle** de gestion de dépenses partagées. Les fonctions **obligatoires
F1 à F6** sont réalisées et testées ; la fonction **bonus F8** (statistiques)
l'est aussi. La lecture de ticket par IA (**F7**) est **codée** mais n'a pas
encore été éprouvée sur une photo réelle, et la répartition par ligne (**F9**)
reste à faire.

Au-delà du résultat, le projet a surtout permis de mettre en pratique :

- une **architecture en couches** claire, où aucun widget ne parle directement à
  Firebase ;
- une **modélisation Firestore** réfléchie (code = identifiant de groupe,
  montants en millimes) ;
- des **règles de sécurité** solides côté serveur ;
- une **gestion honnête de l'incertitude** : tests, traduction des erreurs, et
  documentation explicite des limites.

Le travail a été mené **individuellement**, de la conception à la rédaction des
tests et de ce rapport.

---

## 14. Annexes

### 14.1 Glossaire

| Terme | Explication simple |
|---|---|
| **Flutter** | Outil de Google pour créer des applications mobiles avec un seul code |
| **Dart** | Le langage de programmation utilisé avec Flutter |
| **Firebase** | Les services en ligne de Google (comptes, base de données, IA) |
| **Firestore** | La base de données en ligne, en temps réel (le « classeur géant ») |
| **Widget** | Un morceau d'interface (bouton, carte, écran) |
| **Stream** | Un flux de données qui se met à jour tout seul |
| **Repository (dépôt)** | Classe qui centralise l'accès aux données |
| **Millime** | La plus petite pièce du dinar : 1 DT = 1 000 millimes |
| **TND** | Le dinar tunisien, devise par défaut du projet |
| **JSON** | Un format texte pour structurer des données |
| **IA / Gemini** | Le modèle d'intelligence artificielle qui lit les tickets |
| **App Check** | Le « tampon de sécurité » qui vérifie l'origine des requêtes |
| **QR code** | Un carré noir et blanc qui contient un code d'invitation |
| **Règle Firestore** | Une condition écrite côté serveur qui autorise ou refuse un accès |
| **Clé API / quota** | Le droit d'utiliser un service, avec une limite d'usage |

### 14.2 Commandes utiles

```bash
# Installer les dépendances
flutter pub get

# Lancer l'application (web)
flutter run -d chrome

# Lancer les tests
flutter test

# Vérifier le code
flutter analyze

# Construire la version web
flutter build web
```

### 14.3 Arborescence simplifiée du projet

```text
depenses_partagees/
├─ lib/
│  ├─ main.dart                 # point de départ de l'application
│  ├─ theme/app_theme.dart      # palette et thèmes (clair / sombre)
│  ├─ models/                   # Groupe, Depense, Remboursement, TicketLu
│  ├─ repositories/             # accès Firestore (groupes, dépenses…)
│  ├─ services/                 # calculs, sécurité, IA, codes, erreurs
│  ├─ screens/                  # écrans (auth, accueil, groupe, profil…)
│  ├─ widgets/                  # morceaux d'interface réutilisables
│  ├─ providers/                # état partagé (session)
│  └─ utils/                    # montants et dates
├─ test/                        # 73 tests unitaires
├─ firestore.rules              # règles de sécurité
├─ firestore.indexes.json       # index (vide)
└─ pubspec.yaml                 # dépendances du projet
```

---

### Éléments restant à compléter

Cette section liste **toutes** les mentions `[À COMPLÉTER]` du rapport. Elles
correspondent à des informations qui ne figurent **pas** dans le code source et
qui ne doivent donc pas être inventées.

- `[À COMPLÉTER : nom de l'encadrant]` (page de garde).
- `[CAPTURE À INSÉRER : dialogue « Inviter des amis »]` — **aucune capture** :
  bug d'affichage en web.
- `[CAPTURE À INSÉRER : écran « Vérification du ticket »]` — **aucune capture** :
  F7 non éprouvé sur un vrai ticket.
- `[CAPTURE À INSÉRER : écran « Écart détecté »]` — **aucune capture**.

Les 14 autres écrans sont illustrés par de **vraies captures** (figures 1 à 14).
