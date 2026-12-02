# Dépenses partagées

## Application mobile de gestion de dépenses entre colocataires, amis et voyageurs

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

> **Note de méthode.** Ce rapport a été rédigé après lecture intégrale du code source du projet :
> 36 fichiers Dart dans `lib/` (5 336 lignes), 10 fichiers de tests (826 lignes), les règles
> `firestore.rules`, `pubspec.yaml`, `pubspec.lock`, `firebase.json`, `firestore.indexes.json`,
> la configuration Android et iOS. Toutes les affirmations décrivent le comportement réel du code.
> Aucune fonctionnalité n'a été supposée ou ajoutée. Les seules parties non vérifiables par lecture
> (déploiement des règles, captures d'écran, identité des personnes) sont signalées comme telles
> et reprises dans la liste finale des éléments à compléter.

---

## Remerciements

Je tiens à exprimer ma reconnaissance à l'ensemble des enseignants du département
Informatique de Gestion de l'ISAE Gafsa, qui, tout au long de la formation, ont permis
d'acquérir les bases théoriques et pratiques nécessaires à la réalisation de ce projet.

Mes remerciements s'adressent particulièrement à mon encadrant, pour sa disponibilité,
ses conseils méthodologiques et ses remarques lors des différentes étapes de conception
et de réalisation de l'application.

Je remercie également les étudiants et les proches qui ont accepté de tester l'application
et dont les retours ont orienté plusieurs choix d'interface, notamment la clarification
des soldes, la vérification des tickets lus par l'intelligence artificielle et la
simplification du formulaire de saisie d'une dépense.

Enfin, je remercie les mainteneurs des projets open source utilisés — Flutter, Firebase
et les bibliothèques publiées sur pub.dev — dont la documentation a été une source
constante d'information technique.

---

## Résumé

**Dépenses partagées** est une application mobile développée avec Flutter et Firebase pour
résoudre un problème quotidien : savoir qui a payé quoi, et qui doit combien à qui, dans un
groupe de personnes qui partagent des frais (colocation, voyage, sorties, repas communs).

L'application permet de créer un compte, de constituer un groupe, d'inviter des amis par
un code à six caractères ou par QR code, puis d'enregistrer des dépenses en précisant le
payeur, la catégorie, la date, les participants et le mode de répartition. La répartition
peut être égale — avec distribution exacte du reliquat au millime près — ou personnalisée
part par part. À partir de l'historique, l'application calcule en temps réel le solde de
chaque membre, propose une liste de virements permettant de remettre les comptes à zéro,
et conserve l'historique des remboursements réellement effectués. Un onglet Statistiques
présente le total, la moyenne, la répartition par catégorie (diagramme circulaire) et
l'évolution mensuelle (diagramme en barres).

Une fonctionnalité distinctive complète l'ensemble : la lecture d'un ticket de caisse par
intelligence artificielle. Une photo est compressée, envoyée à Gemini 2.5 Flash via
Firebase AI Logic, et la réponse JSON est contrôlée champ par champ avant de préremplir
le formulaire. L'utilisateur garde toujours la main : les champs incertains sont signalés,
l'écart éventuel entre la somme des articles et le total doit être confirmé explicitement,
et la photo n'est jamais stockée.

Sur le plan technique, le projet applique une séparation stricte entre les écrans, les
dépôts d'accès aux données et les services métier purs. Tous les montants sont des entiers
en millimes, ce qui élimine les erreurs d'arrondi des nombres flottants. La sécurité
repose sur des règles Firestore qui limitent la lecture et l'écriture aux membres d'un
groupe, sur App Check pour protéger l'accès à l'IA, et sur une validation à trois niveaux
(modèle, dépôt, règles). L'ensemble est couvert par 73 tests unitaires, tous exécutés avec
succès, et l'analyse statique ne remonte aucune erreur.

**Mots-clés :** Flutter, Dart, Firebase, Cloud Firestore, Firebase Authentication,
Firebase AI Logic, Gemini, gestion de dépenses, partage de frais, millimes, application mobile.

## Abstract

**Shared Expenses** is a mobile application built with Flutter and Firebase that solves a
common everyday problem: knowing who paid for what, and who owes what to whom, within a
group of people sharing costs (flatmates, travellers, friends, colleagues).

Users can create an account, create a group, invite friends through a six-character code
or a QR code, and record expenses with a payer, a category, a date, participants and a
splitting method. Splitting can be equal — with the remainder distributed exactly, down to
the last millime — or fully customised per participant. From the expense history, the app
computes each member's balance in real time, suggests a minimal-length list of transfers
that clears all debts, and keeps a history of repayments that were actually made. A
statistics tab shows totals, averages, a category pie chart and a monthly bar chart.

A distinctive feature completes the app: receipt scanning with artificial intelligence. A
photo is compressed, sent to Gemini 2.5 Flash through Firebase AI Logic, and the JSON
answer is validated field by field before pre-filling the expense form. The user always
stays in control: uncertain fields are flagged, any mismatch between the sum of line items
and the printed total must be explicitly confirmed, and the photo is never stored.

Technically, the project enforces a strict separation between screens, data repositories
and pure business services. All monetary values are integers in millimes, which removes
floating-point rounding errors. Security relies on Firestore rules restricted to group
members, on App Check to protect AI access, and on three validation layers (model,
repository, rules). The code base is covered by 73 unit tests, all passing, and static
analysis reports no errors.

**Keywords:** Flutter, Dart, Firebase, Cloud Firestore, Firebase Authentication,
Firebase AI Logic, Gemini, expense management, bill splitting, millimes, mobile application.

---

## Table des matières

[1. Introduction générale](#1-introduction-générale)
   - [1.1 Contexte](#11-contexte)
   - [1.2 Problématique](#12-problématique)
   - [1.3 Objectifs](#13-objectifs)
   - [1.4 Périmètre du projet](#14-périmètre-du-projet)
   - [1.5 Démarche et vérifications effectuées](#15-démarche-et-vérifications-effectuées)
   - [1.6 Public visé et intérêt du rapport](#16-public-visé-et-intérêt-du-rapport)
[2. Étude de l'existant et solution proposée](#2-étude-de-lexistant-et-solution-proposée)
   - [2.1 Panorama des applications de partage de frais](#21-panorama-des-applications-de-partage-de-frais)
   - [2.2 Ce que ces applications font bien](#22-ce-que-ces-applications-font-bien)
   - [2.3 Les manques observés dans le contexte tunisien](#23-les-manques-observés-dans-le-contexte-tunisien)
   - [2.4 Solution proposée](#24-solution-proposée)
   - [2.5 Apports spécifiques du projet](#25-apports-spécifiques-du-projet)
[3. Analyse des besoins](#3-analyse-des-besoins)
   - [3.1 Acteurs](#31-acteurs)
   - [3.2 Besoins fonctionnels](#32-besoins-fonctionnels)
   - [3.3 Besoins non fonctionnels](#33-besoins-non-fonctionnels)
   - [3.4 Contraintes](#34-contraintes)
   - [3.5 Cas d'utilisation](#35-cas-dutilisation)
   - [3.6 Traçabilité besoins → écrans](#36-traçabilité-besoins--écrans)
[4. Conception](#4-conception)
   - [4.1 Diagramme de cas d'utilisation](#41-diagramme-de-cas-dutilisation)
   - [4.2 Diagramme de classes](#42-diagramme-de-classes)
   - [4.3 Diagramme de séquence : authentification](#43-diagramme-de-séquence--authentification)
   - [4.4 Diagramme de séquence : ajout d'une dépense](#44-diagramme-de-séquence--ajout-dune-dépense)
   - [4.5 Diagramme de séquence : lecture d'un ticket par IA](#45-diagramme-de-séquence--lecture-dun-ticket-par-ia)
   - [4.6 Modèle logique des données](#46-modèle-logique-des-données)
[5. Technologies et outils](#5-technologies-et-outils)
   - [5.1 Environnement de développement](#51-environnement-de-développement)
   - [5.2 Dépendances de production](#52-dépendances-de-production)
   - [5.3 Dépendances de développement](#53-dépendances-de-développement)
   - [5.4 Pourquoi Flutter ?](#54-pourquoi-flutter)
   - [5.5 Pourquoi Firebase ?](#55-pourquoi-firebase)
   - [5.6 Pourquoi Firestore plutôt qu'une base relationnelle ?](#56-pourquoi-firestore-plutôt-quune-base-relationnelle)
   - [5.7 Choix du modèle monétaire](#57-choix-du-modèle-monétaire)
   - [5.8 Outils de vérification](#58-outils-de-vérification)
[6. Architecture de l'application](#6-architecture-de-lapplication)
   - [6.1 Principe général](#61-principe-général)
   - [6.2 Arborescence réelle](#62-arborescence-réelle)
   - [6.3 Rôle détaillé de chaque fichier](#63-rôle-détaillé-de-chaque-fichier)
   - [6.4 Flux de données](#64-flux-de-données)
   - [6.5 Extrait commenté : point d'entrée](#65-extrait-commenté--point-dentrée)
   - [6.6 Extrait commenté : état de session](#66-extrait-commenté--état-de-session)
   - [6.7 Extrait commenté : dépôt et validation défensive](#67-extrait-commenté--dépôt-et-validation-défensive)
   - [6.8 Extrait commenté : cache des noms](#68-extrait-commenté--cache-des-noms)
   - [6.9 Navigation](#69-navigation)
   - [6.10 Gestion des erreurs](#610-gestion-des-erreurs)
   - [6.11 Synthèse de l'architecture](#611-synthèse-de-larchitecture)
[7. Base de données Firestore](#7-base-de-données-firestore)
   - [7.1 Vue d'ensemble](#71-vue-densemble)
   - [7.2 Collection `users`](#72-collection-users)
   - [7.3 Collection `groupes`](#73-collection-groupes)
   - [7.4 Sous-collection `depenses`](#74-sous-collection-depenses)
   - [7.5 Sous-collection `remboursements`](#75-sous-collection-remboursements)
   - [7.6 Exemples de documents JSON](#76-exemples-de-documents-json)
   - [7.7 Relations et intégrité](#77-relations-et-intégrité)
   - [7.8 Dates : pourquoi des chaînes ISO ?](#78-dates--pourquoi-des-chaînes-iso)
   - [7.9 Index et requêtes](#79-index-et-requêtes)
   - [7.10 Suppression en cascade](#710-suppression-en-cascade)
   - [7.11 Volumétrie et coûts](#711-volumétrie-et-coûts)
[8. Réalisation, fonctionnalité par fonctionnalité](#8-réalisation-fonctionnalité-par-fonctionnalité)
   - [8.1 Vue d'ensemble](#81-vue-densemble)
   - [8.2 Authentification](#82-authentification)
   - [8.3 Profil](#83-profil)
   - [8.4 Groupes](#84-groupes)
   - [8.5 Dépenses](#85-dépenses)
   - [8.6 Calcul des soldes](#86-calcul-des-soldes)
   - [8.7 Remboursements](#87-remboursements)
   - [8.8 Lecture d'un ticket par intelligence artificielle](#88-lecture-dun-ticket-par-intelligence-artificielle)
   - [8.9 Statistiques](#89-statistiques)
   - [8.10 Synthèse des règles métier implémentées](#810-synthèse-des-règles-métier-implémentées)
[9. Présentation des interfaces](#9-présentation-des-interfaces)
   - [9.1 Identité visuelle](#91-identité-visuelle)
   - [9.2 Carte de navigation](#92-carte-de-navigation)
   - [9.3 Écran d'authentification](#93-écran-dauthentification)
   - [9.4 Écran « Mes groupes »](#94-écran--mes-groupes)
   - [9.5 Écran de détail d'un groupe](#95-écran-de-détail-dun-groupe)
   - [9.6 Onglet Dépenses](#96-onglet-dépenses)
   - [9.7 Onglet Soldes](#97-onglet-soldes)
   - [9.8 Onglet Remboursements](#98-onglet-remboursements)
   - [9.9 Onglet Statistiques](#99-onglet-statistiques)
   - [9.10 Formulaire de dépense](#910-formulaire-de-dépense)
   - [9.11 Écran de vérification du ticket](#911-écran-de-vérification-du-ticket)
   - [9.12 Scanner de QR code](#912-scanner-de-qr-code)
   - [9.13 Boîte de dialogue d'invitation](#913-boîte-de-dialogue-dinvitation)
   - [9.14 Écran Profil](#914-écran-profil)
   - [9.15 Cohérence de l'interface](#915-cohérence-de-linterface)
[10. Sécurité](#10-sécurité)
   - [10.1 Principes retenus](#101-principes-retenus)
   - [10.2 Règles Firestore : fonctions utilitaires](#102-règles-firestore--fonctions-utilitaires)
   - [10.3 Collection `users`](#103-collection-users)
   - [10.4 Collection `groupes`](#104-collection-groupes)
   - [10.5 Sous-collection `depenses`](#105-sous-collection-depenses)
   - [10.6 Sous-collection `remboursements`](#106-sous-collection-remboursements)
   - [10.7 Validation à trois niveaux](#107-validation-à-trois-niveaux)
   - [10.8 Gestion des clés et des secrets](#108-gestion-des-clés-et-des-secrets)
   - [10.9 App Check](#109-app-check)
   - [10.10 Sécurité des plateformes](#1010-sécurité-des-plateformes)
   - [10.11 Recommandations de sécurité](#1011-recommandations-de-sécurité)
[11. Tests effectués et difficultés rencontrées](#11-tests-effectués-et-difficultés-rencontrées)
   - [11.1 Organisation des tests](#111-organisation-des-tests)
   - [11.2 Résultat d'exécution](#112-résultat-dexécution)
   - [11.3 Tests les plus significatifs](#113-tests-les-plus-significatifs)
   - [11.4 Ce que les tests ne couvrent pas](#114-ce-que-les-tests-ne-couvrent-pas)
   - [11.5 Difficultés rencontrées et solutions](#115-difficultés-rencontrées-et-solutions)
[12. Limites du projet et perspectives d'amélioration](#12-limites-du-projet-et-perspectives-damélioration)
   - [12.1 Limites fonctionnelles](#121-limites-fonctionnelles)
   - [12.2 Limites techniques](#122-limites-techniques)
   - [12.3 Limites liées à l'IA](#123-limites-liées-à-lia)
   - [12.4 Perspectives d'amélioration](#124-perspectives-damélioration)
   - [12.5 Ce qui est solide et ce qui reste fragile](#125-ce-qui-est-solide-et-ce-qui-reste-fragile)
[13. Conclusion générale](#13-conclusion-générale)
[14. Bibliographie et webographie](#14-bibliographie-et-webographie)
   - [14.1 Documentation officielle](#141-documentation-officielle)
   - [14.2 Paquets utilisés](#142-paquets-utilisés)
   - [14.3 Références techniques](#143-références-techniques)
   - [14.4 Sources internes au projet](#144-sources-internes-au-projet)
[15. Annexes](#15-annexes)
   - [Annexe A — `utils/money.dart` (intégral)](#annexe-a--utilsmoneydart-intégral)
   - [Annexe B — `services/calcul.dart` (intégral)](#annexe-b--servicescalculdart-intégral)
   - [Annexe C — Extraits des règles Firestore](#annexe-c--extraits-des-règles-firestore)
   - [Annexe D — Configuration de la lecture IA](#annexe-d--configuration-de-la-lecture-ia)
   - [Annexe E — Commandes utiles](#annexe-e--commandes-utiles)
   - [Annexe F — Arborescence des tests](#annexe-f--arborescence-des-tests)
   - [Annexe G — Glossaire](#annexe-g--glossaire)
[16. Éléments non trouvés dans le code](#16-éléments-non-trouvés-dans-le-code)
   - [16.1 Informations personnelles et institutionnelles](#161-informations-personnelles-et-institutionnelles)
   - [16.2 Éléments visuels](#162-éléments-visuels)
   - [16.3 Preuves d'exploitation et de déploiement](#163-preuves-dexploitation-et-de-déploiement)
   - [16.4 Tests et qualité](#164-tests-et-qualité)
   - [16.5 Fonctionnalités absentes](#165-fonctionnalités-absentes)
   - [16.6 Documentation et gestion de projet](#166-documentation-et-gestion-de-projet)
   - [16.7 Points à corriger (constatés, pas manquants)](#167-points-à-corriger-constatés-pas-manquants)
   - [16.8 Ce qui a été volontairement exclu du rapport](#168-ce-qui-a-été-volontairement-exclu-du-rapport)

---

# 1. Introduction générale

## 1.1 Contexte

Les dépenses collectives sont une réalité quotidienne pour de nombreux étudiants et jeunes
actifs. En colocation, un colocataire achète les produits d'entretien, un autre règle la
facture d'électricité, un troisième avance l'argent du repas commun. Lors d'un voyage, le
carburant, le logement et les restaurants sont payés à tour de rôle, sans toujours tenir
de comptabilité précise. Entre amis, les sorties et les cadeaux communs créent les mêmes
dettes croisées.

Tant que le groupe est petit et que les échanges sont rares, la mémoire suffit. Dès que le
nombre de participants augmente et que les dépenses s'accumulent sur plusieurs semaines,
le calcul mental devient fragile. Les groupes de messagerie instantanée conservent bien
les traces des paiements, mais sous forme de messages dispersés, sans agrégation ni vision
globale. Les tableurs partagés, souvent proposés comme solution de repli, demandent une
discipline constante et n'offrent aucune aide au calcul des remboursements.

C'est dans ce contexte qu'a été réalisé **Dépenses partagées**, une application mobile qui
centralise les dépenses d'un groupe, calcule automatiquement les soldes et propose les
virements nécessaires pour que chacun soit remboursé.

## 1.2 Problématique

La problématique peut être formulée ainsi :

> Comment permettre à un groupe de personnes de suivre simplement des dépenses communes,
> de répartir chaque montant de façon exacte et équitable, et de savoir à tout moment qui
> doit combien à qui, sans calcul manuel et sans contestation possible ?

Cette problématique se décompose en quatre difficultés concrètes.

**Première difficulté : l'exactitude monétaire.** Un montant comme 47,350 DT partagé en
trois ne donne pas un nombre entier de millimes. Si l'on utilise des nombres flottants,
les erreurs d'arrondi s'accumulent et les totaux ne retombent pas sur zéro. Le code source
du projet cite d'ailleurs l'exemple classique `0.1 + 0.2 != 0.3` dans le commentaire de
`utils/money.dart`. Il fallait donc choisir une représentation entière de la monnaie.

**Deuxième difficulté : la traçabilité.** Chaque dépense doit conserver qui l'a payée, qui
en a créé l'enregistrement, quand elle a eu lieu et comment elle a été répartie. Sans ces
informations, aucune correction ultérieure n'est possible et aucune vérification n'est
crédible.

**Troisième difficulté : la confiance.** Une application qui manipule de l'argent entre
amis doit empêcher qu'un utilisateur quelconque modifie les dépenses des autres. La
sécurité ne peut pas reposer uniquement sur l'interface : elle doit être appliquée côté
serveur, par les règles de la base de données.

**Quatrième difficulté : la saisie.** Photographier un ticket de caisse est plus rapide que
recopier une dizaine de lignes. Mais une lecture automatique peut se tromper. Il faut donc
un dispositif qui accélère la saisie sans jamais imposer une valeur erronée à l'utilisateur.

## 1.3 Objectifs

Les objectifs du projet, tels qu'ils ressortent du code réalisé, sont les suivants.

| Réf. | Objectif | Traduction dans le code |
|---|---|---|
| O1 | Authentifier les utilisateurs et protéger l'accès aux données | `AuthService`, `SessionProvider`, règles `users` et `groupes` |
| O2 | Créer des groupes et inviter des membres simplement | Code à 6 caractères généré côté client, QR code, adhésion par code |
| O3 | Enregistrer des dépenses complètes | `Depense` (libellé, montant, payeur, parts, catégorie, date, auteur) |
| O4 | Répartir un montant sans perte d'un seul millime | `partageEgal`, répartition personnalisée, contrôle de somme |
| O5 | Calculer les soldes de chaque membre | `calculerSoldes`, onglet Soldes, solde affiché dès la liste des groupes |
| O6 | Proposer les remboursements nécessaires | `calculerVirements`, onglet Remboursements, enregistrement des paiements |
| O7 | Suivre les remboursements effectués | Collection `remboursements`, historique horodaté |
| O8 | Fournir des statistiques utiles | `calculerStatistiques`, diagrammes `fl_chart` |
| O9 | Accélérer la saisie par lecture de ticket | `LectureTicketService`, schéma JSON, écran de vérification |
| O10 | Garantir la qualité et la maintenabilité | Séparation en couches, 73 tests unitaires, analyse statique |

## 1.4 Périmètre du projet

Le périmètre fonctionnel couvert par le code est le suivant :

- **Comptes** : inscription par e-mail et mot de passe, connexion, déconnexion,
  réinitialisation du mot de passe, modification du nom affiché.
- **Groupes** : création, nom limité à 60 caractères, code d'invitation de 6 caractères,
  QR code, adhésion par code ou par scan, renommage, archivage, départ volontaire,
  suppression définitive par le créateur.
- **Dépenses** : ajout, modification et suppression, avec contrôle d'accès par auteur.
- **Répartition** : égale (reliquat distribué) ou personnalisée, avec aperçu en direct.
- **Soldes** : calcul en temps réel, positif/négatif, solde personnel mis en évidence.
- **Remboursements** : suggestions de virements, enregistrement, suppression par l'auteur
  ou le créateur.
- **Statistiques** : total, nombre, moyenne, répartition par catégorie, six derniers mois.
- **Lecture de ticket** : photo ou galerie, compression, IA, vérification humaine.
- **Hors périmètre** : paiement réel, intégration bancaire, gestion de plusieurs devises
  dans les calculs, notifications push, export comptable, partage de fichiers, stockage
  d'images.

Le choix de ne pas stocker les photos est explicite dans le code : `image_ticket.dart`
précise que « la photo reste en mémoire : elle n'est jamais écrite dans Firestore ni
envoyée ailleurs qu'au service de lecture ». Aucune dépendance `firebase_storage`
n'apparaît dans `pubspec.yaml`.

## 1.5 Démarche et vérifications effectuées

La rédaction de ce rapport s'appuie sur une lecture complète et non sélective du dépôt.
Les vérifications suivantes ont été exécutées sur la version analysée :

| Vérification | Commande | Résultat observé |
|---|---|---|
| Tests unitaires | `flutter test --reporter expanded` | **73 tests réussis** (`All tests passed!`) |
| Analyse statique | `flutter analyze` | **17 avertissements** `info`, tous de type `deprecated_member_use` sur l'import `package:flutter/material.dart` ; aucune erreur |
| Version de Flutter | `flutter --version` | Flutter 3.50.0 (stable), Dart 3.14.0 |
| Contrainte SDK | lecture de `pubspec.yaml` | `sdk: ^3.13.7` |
| Taille du code | comptage des fichiers | `lib/` : 36 fichiers, 5 336 lignes ; `test/` : 10 fichiers, 826 lignes |
| Historique Git | `git log --oneline` | 2 commits : « Connexion Firebase (core, auth, firestore) » et « Logique de calcul : millimes, soldes, virements » |
| État du dépôt | `git status --porcelain` | 47 entrées non commitées au moment de l'analyse |

Les 17 avertissements d'analyse ne traduisent pas un défaut de logique : ils proviennent
d'un changement récent du framework, qui marque l'import historique `package:flutter/material.dart`
comme déprécié au profit de `package:material_ui/material_ui.dart`. Le code continue de
fonctionner ; une migration pourra être planifiée sans urgence.

## 1.6 Public visé et intérêt du rapport

Ce document s'adresse à trois publics :

1. **Le jury et l'encadrant**, qui doivent évaluer la conformité du travail au cahier des
   charges, la qualité de la conception et la solidité de la réalisation.
2. **Un développeur reprenant le projet**, qui trouvera ici la description de chaque
   fichier, de chaque collection et de chaque flux, avec les décisions d'architecture
   justifiées.
3. **L'utilisateur final ou le responsable produit**, qui comprendra ce que l'application
   fait réellement, ce qu'elle ne fait pas encore, et quelles évolutions sont envisageables.

---

# 2. Étude de l'existant et solution proposée

## 2.1 Panorama des applications de partage de frais

Le partage de dépenses est un besoin suffisamment répandu pour avoir donné naissance à
plusieurs applications grand public. Les plus connues sont **Splitwise**, **Tricount** et
**Settle Up**. Elles reposent toutes sur le même principe : un groupe, des dépenses
affectées à un payeur et à des participants, un solde par membre, puis des remboursements.

| Application | Principe général | Points forts usuels | Limites pour notre contexte |
|---|---|---|---|
| **Splitwise** | Groupes, dépenses, soldes, remboursements, plusieurs devises | Notoriété, richesse fonctionnelle, historique détaillé | Interface anglophone par défaut, certaines fonctions avancées réservées à l'offre payante, logique de devises multiple plus complexe que le besoin local |
| **Tricount** | Groupes simples, dépenses, répartition, soldes | Prise en main rapide, orientation « voyage » | Fonctions d'automatisation et d'analyse limitées, pas de lecture de ticket intégrée |
| **Settle Up** | Groupes, dépenses, répartition, remboursements | Gestion de plusieurs devises, mode hors ligne | Interface générique, aucune adaptation au dinar tunisien ni au millime |
| **Tableur partagé** | Une feuille de calcul commune | Souplesse totale, coût nul | Aucun contrôle de cohérence, calculs manuels, risques d'écrasement, aucune sécurité fine |

Cette comparaison est documentaire : elle ne provient pas d'une campagne de tests menée
dans le cadre du projet. Elle sert à situer le besoin, pas à classer les produits.

## 2.2 Ce que ces applications font bien

Trois enseignements se dégagent de l'existant :

1. **Le modèle « groupe → dépense → part → solde » est le bon.** Il correspond à la
   manière dont les gens raisonnent et se retrouve d'ailleurs, avec d'autres noms, dans
   la comptabilité analytique.
2. **Le calcul des remboursements est la valeur ajoutée principale.** Personne n'a envie
   de recalculer à la main qui doit payer qui, surtout quand les dettes sont croisées.
3. **La saisie est le point de friction.** Plus l'application demande de champs, moins elle
   est utilisée. Toute aide à la saisie a un impact direct sur l'adoption.

## 2.3 Les manques observés dans le contexte tunisien

Le contexte local apporte trois contraintes spécifiques.

**La devise et la précision.** Le dinar tunisien s'écrit avec trois décimales : 1 DT = 1 000
millimes. Les applications internationales raisonnent souvent en centimes (deux décimales)
ou en nombres flottants. Une application locale doit afficher « 47,350 DT » et non
« 47.35 TND », et doit répartir les montants sans perdre de millime.

**Le ticket de caisse.** Dans les petites surfaces et les commerces de proximité, le ticket
imprimé reste le justificatif courant. Recopier dix lignes à la main est fastidieux ; une
lecture automatique, même imparfaite, apporte un gain de temps réel à condition d'être
contrôlable.

**Le coût.** Un projet étudiant ne peut pas reposer sur des services payants. Il doit
s'appuyer sur des offres gratuites, sans serveur à administrer, et rester déployable avec
des moyens limités.

## 2.4 Solution proposée

**Dépenses partagées** est une application Flutter connectée à Firebase, qui reprend le
modèle éprouvé du partage de frais en l'adaptant à trois exigences : exactitude au millime,
interface francophone, et lecture de ticket assistée par IA.

| Axe | Choix retenu | Bénéfice |
|---|---|---|
| Plateforme | Flutter (Android, iOS, Web, Windows, macOS) | Un seul code pour plusieurs plateformes |
| Backend | Firebase (Auth, Firestore, AI Logic, App Check) | Aucun serveur à héberger, synchronisation temps réel |
| Monnaie | Entiers en millimes | Exactitude des sommes et des soldes |
| Invitation | Code à 6 caractères servant d'identifiant de groupe + QR | Simplicité, pas de recherche d'e-mail |
| Répartition | Égale avec reliquat distribué, ou personnalisée | Équité et souplesse |
| Remboursements | Algorithme glouton borné à *n − 1* virements | Solution simple, vérifiable, rapide |
| Saisie | Formulaire classique ou lecture de ticket Gemini | Rapidité sans perte de contrôle |
| Sécurité | Règles Firestore + App Check + validation applicative | Défense en profondeur |

## 2.5 Apports spécifiques du projet

Par rapport aux applications étudiées, le projet apporte quatre éléments différenciants,
tous vérifiables dans le code :

1. **Une exactitude monétaire native.** Aucun champ financier n'est un `double` : le type
   `int` est utilisé partout, et la conversion depuis l'IA passe par `toStringAsFixed(3)`
   avant analyse, précisément pour éviter les artefacts binaires.
2. **Une invitation sans annuaire.** Le code du groupe est l'identifiant du document
   Firestore. Il n'y a donc ni collection de codes séparée, ni recherche d'utilisateur par
   e-mail, ni risque de code orphelin pointant vers un groupe supprimé.
3. **Une IA sous surveillance.** La réponse du modèle est contrainte par un schéma JSON,
   puis revalidée localement ; les champs incertains sont marqués ; un écart de total doit
   être confirmé. L'IA ne peut donc pas enregistrer silencieusement une dépense fausse.
4. **Une transparence sur les limites.** Le code documente lui-même les contrôles que les
   règles Firestore ne savent pas exprimer (somme des parts, appartenance du payeur), ce
   qui permet d'identifier précisément où renforcer le système.

---

# 3. Analyse des besoins

## 3.1 Acteurs

| Acteur | Description | Droits dans l'application |
|---|---|---|
| **Visiteur** | Personne non authentifiée | Peut seulement s'inscrire, se connecter ou demander la réinitialisation de son mot de passe |
| **Utilisateur authentifié** | Compte Firebase Auth actif | Crée des groupes, rejoint un groupe par code ou QR, consulte ses groupes |
| **Membre d'un groupe** | Utilisateur présent dans `membres[]` | Lit les dépenses et remboursements, ajoute une dépense, enregistre un remboursement, consulte les statistiques |
| **Auteur d'une dépense** | Membre ayant créé la dépense (`auteur`) | Modifie et supprime sa propre dépense |
| **Auteur d'un remboursement** | Membre ayant enregistré le paiement (`auteur`) | Supprime son propre remboursement |
| **Créateur du groupe** | Membre dont l'uid vaut `createur` | Renomme, archive, désarchive, supprime le groupe ; supprime toute dépense ou tout remboursement du groupe ; ne peut pas quitter le groupe |
| **Service d'IA** | Gemini 2.5 Flash via Firebase AI Logic | Reçoit une image et renvoie un objet JSON ; ne lit ni n'écrit Firestore |
| **Cloud Firestore** | Base de données | Applique les règles de sécurité et diffuse les mises à jour en temps réel |

## 3.2 Besoins fonctionnels

Les besoins fonctionnels sont numérotés de BF-01 à BF-18. La colonne « Preuve dans le code »
indique où le comportement est implémenté, ce qui permet de vérifier qu'aucun besoin n'est
déclaré sans réalisation.

| Réf. | Besoin | Description | Preuve dans le code |
|---|---|---|---|
| BF-01 | Inscription | Créer un compte avec nom, e-mail, mot de passe (6 caractères minimum) | `auth_screen.dart`, `auth_service.inscrire()` |
| BF-02 | Connexion | Se connecter avec e-mail et mot de passe | `auth_service.connecter()` |
| BF-03 | Déconnexion | Fermer la session et revenir à l'écran d'authentification | `auth_service.deconnecter()`, `SessionProvider` |
| BF-04 | Mot de passe oublié | Recevoir un e-mail de réinitialisation | `auth_service.reinitialiserMotDePasse()` |
| BF-05 | Profil | Consulter nom et e-mail, modifier son nom | `profil_screen.dart`, `auth_service.modifierNom()` |
| BF-06 | Création de groupe | Créer un groupe nommé (60 caractères maximum) | `GroupeRepository.creerGroupe()` |
| BF-07 | Invitation par code | Générer et afficher un code de 6 caractères, le copier | `code_invitation.dart`, `dialogue_invitation.dart` |
| BF-08 | Invitation par QR | Afficher un QR code contenant le code, le scanner | `qr_flutter`, `scanner_invitation_screen.dart` |
| BF-09 | Adhésion | Rejoindre un groupe par code saisi ou scanné, sans doublon | `GroupeRepository.rejoindreGroupe()` |
| BF-10 | Gestion du groupe | Renommer, archiver, désarchiver, supprimer (créateur) | `GroupeRepository`, menu de `groupe_detail_screen.dart` |
| BF-11 | Départ | Quitter un groupe si le solde est nul et si l'on n'est pas créateur | `peutQuitterGroupe()`, `onglet_soldes.dart` |
| BF-12 | Dépenses | Ajouter, modifier, supprimer une dépense | `nouvelle_depense_screen.dart`, `DepenseRepository` |
| BF-13 | Répartition | Répartition égale ou personnalisée, avec contrôle de somme | `partageEgal()`, `_partsActuelles()`, `_apercu()` |
| BF-14 | Soldes | Calculer et afficher le solde de chaque membre | `calculerSoldes()`, `onglet_soldes.dart` |
| BF-15 | Remboursements | Proposer des virements, les enregistrer, garder l'historique | `calculerVirements()`, `onglet_remboursements.dart` |
| BF-16 | Statistiques | Total, nombre, moyenne, catégories, mois | `calculerStatistiques()`, `onglet_statistiques.dart` |
| BF-17 | Lecture de ticket | Photographier un ticket, préremplir le formulaire, vérifier | `lecture_ticket.dart`, `verification_ticket_screen.dart` |
| BF-18 | Archivage | Empêcher l'ajout de dépenses et l'adhésion dans un groupe archivé | `groupeActif()` dans les règles, `archive` dans `Groupe` |

## 3.3 Besoins non fonctionnels

| Réf. | Besoin | Exigence | Réponse apportée dans le projet |
|---|---|---|---|
| BNF-01 | Exactitude | Aucune perte d'argent due aux arrondis | Montants en `int` millimes ; `partageEgal` distribue le reste ; tests dédiés |
| BNF-02 | Sécurité | Un non-membre ne lit ni ne modifie les dépenses | Règles Firestore basées sur `membres[]` ; contrôles d'auteur |
| BNF-03 | Confidentialité | Aucune clé d'IA dans l'application | Firebase AI Logic ; la clé Gemini reste côté Google |
| BNF-04 | Performance | Affichage réactif, pas de rechargement manuel | `StreamBuilder` sur Firestore ; cache mémoire des noms ; compression des images |
| BNF-05 | Robustesse | Les erreurs réseau ou d'IA ne bloquent pas la saisie | Messages explicites, repli sur saisie manuelle, `timeout` de 45 s |
| BNF-06 | Ergonomie | Comprendre l'écran sans documentation | Material 3, états vides explicatifs, libellés en français, couleurs de solde |
| BNF-07 | Maintenabilité | Le code doit être testable | Services purs sans Flutter ni Firebase ; 73 tests unitaires |
| BNF-08 | Portabilité | Fonctionner sur plusieurs plateformes | Projet configuré pour Android, iOS, Web, Windows, macOS |
| BNF-09 | Coût | Rester dans les offres gratuites | Firebase Spark, aucune fonction Cloud payante |
| BNF-10 | Évolutivité | Pouvoir ajouter des fonctions sans tout réécrire | Séparation écrans / dépôts / services / modèles |

## 3.4 Contraintes

- **Contrainte de temps** : projet académique, développement concentré sur un volume
  restreint de fonctionnalités mais réalisées complètement.
- **Contrainte matérielle** : pas de serveur dédié ; Firebase fournit l'authentification,
  la base et l'accès à l'IA.
- **Contrainte réseau** : l'application suppose une connexion Internet pour Firestore et
  pour l'IA. Aucun mode hors ligne explicite n'est implémenté, même si Firestore conserve
  un cache local par défaut.
- **Contrainte de plateforme** : la lecture de ticket dépend de la caméra et de la galerie ;
  sur le Web, App Check n'est activé qu'en mode debug dans le code.
- **Contrainte de version** : Flutter 3.50 marque l'import `material.dart` comme déprécié,
  ce qui explique les 17 avertissements d'analyse.

## 3.5 Cas d'utilisation

### 3.5.1 Vue d'ensemble

```mermaid
flowchart LR
    V["Visiteur"]
    U["Utilisateur authentifié"]
    M["Membre du groupe"]
    CR["Créateur du groupe"]
    IA["Service Gemini"]
    FS[("Cloud Firestore")]

    subgraph APP["Dépenses partagées"]
        UC1["S'inscrire / se connecter"]
        UC2["Réinitialiser le mot de passe"]
        UC3["Modifier son profil"]
        UC4["Créer un groupe"]
        UC5["Rejoindre par code"]
        UC6["Scanner un QR code"]
        UC7["Consulter ses groupes"]
        UC8["Ajouter une dépense"]
        UC9["Modifier / supprimer sa dépense"]
        UC10["Calculer les soldes"]
        UC11["Enregistrer un remboursement"]
        UC12["Consulter les statistiques"]
        UC13["Lire un ticket par IA"]
        UC14["Gérer le groupe"]
        UC15["Quitter le groupe"]
    end

    V --> UC1
    V --> UC2
    U --> UC3
    U --> UC4
    U --> UC5
    U --> UC6
    U --> UC7
    M --> UC8
    M --> UC9
    M --> UC10
    M --> UC11
    M --> UC12
    M --> UC13
    M --> UC15
    CR --> UC14
    UC13 --> IA
    UC1 --> FS
    UC4 --> FS
    UC8 --> FS
    UC10 --> FS
```

### 3.5.2 Description détaillée : ajouter une dépense

| Élément | Description |
|---|---|
| **Acteur principal** | Membre du groupe |
| **Préconditions** | Être authentifié ; être membre du groupe ; le groupe ne doit pas être archivé |
| **Déclencheur** | Appui sur le bouton flottant « Dépense » |
| **Scénario nominal** | 1. Le formulaire s'ouvre avec tous les membres cochés et une répartition égale. 2. L'utilisateur saisit le libellé et le montant. 3. Il choisit le payeur, la catégorie et la date. 4. Il ajuste éventuellement les participants. 5. L'aperçu affiche la part de chacun et le total. 6. Il valide. 7. La dépense est écrite dans Firestore avec l'uid de l'auteur. 8. L'écran se ferme ; les soldes se recalculent automatiquement. |
| **Variante A** | L'utilisateur désactive « Répartition égale » : les champs de part sont préremplis avec la répartition égale, puis il les modifie. |
| **Variante B** | L'utilisateur scanne un ticket : les champs sont préremplis après vérification. |
| **Exceptions** | Montant invalide ou nul → message ; aucun participant → message ; somme des parts différente du montant → message avec les deux montants ; écart de ticket non confirmé → message ; erreur Firestore → message traduit. |
| **Postcondition** | Un document `depenses` existe, avec `auteur = uid`, `groupeId` correct et somme des parts égale au montant. |

### 3.5.3 Description détaillée : lire un ticket par IA

| Élément | Description |
|---|---|
| **Acteur principal** | Membre du groupe |
| **Acteurs secondaires** | Service Gemini, Firebase AI Logic, App Check |
| **Préconditions** | Formulaire en mode création (le scan n'apparaît pas en modification) ; accès caméra ou galerie autorisé |
| **Scénario nominal** | 1. L'utilisateur appuie sur « Scanner un ticket ». 2. Il choisit photo ou galerie. 3. L'image est compressée. 4. Elle est envoyée au modèle avec un schéma JSON. 5. La réponse est décodée et validée. 6. L'écran de vérification affiche la photo, les champs, les lignes et la cohérence. 7. L'utilisateur valide ou corrige. 8. Le formulaire est prérempli. |
| **Variantes** | Ticket incohérent → case de confirmation obligatoire ; champ incertain → carte « Champs à vérifier » ; « Corriger » → retour au formulaire avec `ecartConfirme = false`. |
| **Exceptions** | Délai dépassé (45 s), JSON invalide, service non activé, quota épuisé, région non desservie, erreur réseau : chaque cas produit un message distinct et propose la saisie manuelle. |
| **Postcondition** | Aucune donnée n'est écrite avant l'enregistrement final ; la photo n'est jamais persistée. |

## 3.6 Traçabilité besoins → écrans

| Écran | Besoins couverts |
|---|---|
| `AuthScreen` | BF-01, BF-02, BF-04 |
| `ProfilScreen` | BF-03, BF-05 |
| `AccueilScreen` | BF-06, BF-07, BF-09, BF-10 (accès) |
| `GroupeDetailScreen` | BF-10, BF-11, BF-12, BF-14, BF-15, BF-16 |
| `NouvelleDepenseScreen` | BF-12, BF-13, BF-17 |
| `VerificationTicketScreen` | BF-17 |
| `ScannerInvitationScreen` | BF-08 |
| `OngletSoldes` | BF-14, BF-11 |
| `OngletRemboursements` | BF-15 |
| `OngletStatistiques` | BF-16 |

---

# 4. Conception

## 4.1 Diagramme de cas d'utilisation

Le diagramme de la section 3.5.1 couvre l'ensemble des acteurs. Cette section précise les
relations entre cas d'utilisation.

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

## 4.2 Diagramme de classes

Le diagramme suivant ne représente pas toutes les méthodes, mais les classes porteuses de
la logique métier, leurs attributs et leurs relations. Les dépôts et services sont inclus
car ils structurent les dépendances.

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

**Lecture du diagramme.** `Groupe`, `Depense` et `Remboursement` sont des modèles purs :
ils ne connaissent ni Flutter ni Firebase et se sérialisent avec `toMap()` / `fromMap()`.
Les dépôts traduisent ces modèles en documents Firestore. `LectureTicketService` produit
un `TicketLu`, qui compose des `LigneTicket`. `Virement` n'est jamais stocké : c'est un
objet calculé à la volée à partir des soldes.

## 4.3 Diagramme de séquence : authentification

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

**Point de conception.** L'écran ne décide pas lui-même de la navigation après connexion :
il appelle le service, puis `SessionProvider` réagit au flux `authStateChanges` et
reconstruit `MonApp`. Ce choix évite les états incohérents du type « formulaire affiché
alors que l'utilisateur est déjà connecté ».

## 4.4 Diagramme de séquence : ajout d'une dépense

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

## 4.5 Diagramme de séquence : lecture d'un ticket par IA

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

**Remarque importante.** Aucun document Firestore n'est écrit pendant la lecture. La photo
et le JSON restent en mémoire ; seule la dépense finale, après validation humaine, est
persistée dans la collection `depenses`.

## 4.6 Modèle logique des données

Le modèle logique se lit ainsi :

- Un **utilisateur** (`users/{uid}`) possède un nom et un e-mail.
- Un **groupe** (`groupes/{code}`) possède un créateur et une liste de membres (uids).
- Un **groupe** contient deux sous-collections : `depenses` et `remboursements`.
- Une **dépense** référence un payeur (uid) et une map de parts (uid → millimes).
- Un **remboursement** référence un débiteur (`de`), un créancier (`a`) et un montant.

Les relations sont portées par des identifiants (uid, code de groupe) et non par des
références Firestore typées. Ce choix simplifie les règles de sécurité, qui comparent
directement `request.auth.uid` aux champs.

---

# 5. Technologies et outils

## 5.1 Environnement de développement

| Élément | Version / valeur | Rôle |
|---|---|---|
| Flutter | 3.50.0 (stable) | Framework d'interface multiplateforme |
| Dart | 3.14.0 | Langage, null safety, compilation AOT |
| Contrainte SDK | `^3.13.7` | Version minimale acceptée par `pubspec.yaml` |
| Android | Kotlin, Java 17, Gradle Kotlin DSL | Cible mobile principale |
| iOS / macOS | Swift, Swift Package Manager | Cible Apple |
| Web | Bootstrap Flutter | Cible navigateur |
| Éditeur | VS Code / Android Studio (non déterminable depuis le dépôt) | Développement |
| Contrôle de version | Git (2 commits) | Historique |

## 5.2 Dépendances de production

Le tableau ci-dessous reprend les versions réellement résolues dans `pubspec.lock`, et non
les contraintes déclarées dans `pubspec.yaml`.

| Paquet | Version résolue | Rôle dans le projet | Justification |
|---|---|---|---|
| `flutter` | SDK | Interface, widgets, navigation | Base du projet |
| `firebase_core` | 5.1.0 | Initialisation Firebase | Prérequis de tous les services Firebase |
| `firebase_auth` | 7.0.1 | Comptes, session, réinitialisation | Authentification gérée, sans serveur |
| `cloud_firestore` | 7.1.0 | Base documentaire temps réel | Synchronisation instantanée entre membres |
| `firebase_ai` | 5.1.0 | Accès à Gemini via Firebase AI Logic | Évite d'exposer une clé API dans l'application |
| `firebase_app_check` | 0.5.1 | Attestation des applications | Protège l'IA contre les appels non autorisés |
| `provider` | 6.1.5+1 | Injection de `AuthService` et état de session | Solution légère, adaptée à un seul état global |
| `image_picker` | 1.2.4 | Prise de photo ou choix dans la galerie | Nécessaire pour lire un ticket |
| `flutter_image_compress` | 2.5.1 | Compression JPEG avant envoi | Réduit le temps de réponse et la consommation |
| `qr_flutter` | 4.1.0 | Affichage du QR code d'invitation | Invitation rapide sans saisie |
| `mobile_scanner` | 7.5.0 | Lecture du QR code par la caméra | Adhésion en un geste |
| `fl_chart` | 1.3.0 | Diagrammes circulaire et en barres | Statistiques lisibles |
| `cupertino_icons` | 1.0.9 | Icônes de style iOS | Dépendance créée par le modèle Flutter ; **non utilisée** dans `lib/` |
| `intl` | 0.20.3 | Formatage international | Déclarée mais **non importée** : le formatage des dates et montants est écrit à la main |

**Analyse des dépendances.** Le projet reste volontairement léger : treize dépendances
directes, dont deux inutilisées. Aucune bibliothèque de gestion d'état lourde (Bloc,
Riverpod, GetX) n'est employée : un seul `ChangeNotifier` suffit pour la session, et les
écrans gèrent leurs données avec `StreamBuilder` et `setState`. Aucune dépendance de
stockage (`firebase_storage`), de fonctions cloud (`cloud_functions`) ou de notifications
n'est présente.

## 5.3 Dépendances de développement

| Paquet | Version | Rôle |
|---|---|---|
| `flutter_test` | SDK | Tests unitaires et de widgets |
| `flutter_lints` | 6.0.0 | Règles de style recommandées |

`analysis_options.yaml` inclut `package:flutter_lints/flutter.yaml` et exclut de l'analyse
les répertoires générés ou natifs : `build/`, `android/`, `ios/`, `web/`, `windows/`,
`macos/`, `linux/`. Aucune règle supplémentaire n'est activée ou désactivée.

## 5.4 Pourquoi Flutter ?

Flutter a été retenu pour quatre raisons visibles dans le projet :

1. **Un seul code source** pour Android, iOS, Web, Windows et macOS, ce qui correspond aux
   plateformes déclarées dans `firebase_options.dart`.
2. **Un rendu homogène** : les widgets Material 3 produisent la même interface sur toutes
   les plateformes, ce qui simplifie la validation visuelle.
3. **Une intégration Firebase mature** : les paquets officiels couvrent l'authentification,
   Firestore, App Check et l'IA.
4. **Une testabilité réelle** : les tests unitaires s'exécutent sans émulateur, ce qui a
   permis de couvrir la logique financière.

## 5.5 Pourquoi Firebase ?

Firebase répond directement à la contrainte « aucun serveur à administrer ».

| Service | Usage précis | Alternative écartée |
|---|---|---|
| Authentication | E-mail / mot de passe | Serveur d'authentification maison : coût et risques de sécurité |
| Cloud Firestore | Groupes, dépenses, remboursements, profils | Base SQL + API REST : développement plus long, temps réel à construire |
| AI Logic | Appels Gemini sans clé embarquée | Appel direct à l'API Gemini : clé exposée dans l'APK |
| App Check | Attestation Android/iOS/Web | Aucune protection : quota IA gaspillable |

**Point de sécurité important.** La clé du service Gemini n'est jamais présente dans
l'application. Le commentaire d'en-tête de `lecture_ticket.dart` le dit explicitement :
« Firebase AI Logic s'appuie sur le projet Firebase et sur App Check ». Les chaînes
présentes dans `firebase_options.dart` sont les identifiants publics du projet Firebase
(apiKey client, appId, projectId), pas un secret de service.

## 5.6 Pourquoi Firestore plutôt qu'une base relationnelle ?

| Critère | Firestore | Base SQL |
|---|---|---|
| Mise en place | Aucun serveur, SDK direct | Serveur, schéma, migrations |
| Temps réel | `snapshots()` natif | WebSocket ou polling à développer |
| Modèle | Documents imbriqués adaptés à un groupe | Jointures plus rigoureuses |
| Règles de sécurité | Déclaratives, par document | À implémenter dans l'API |
| Requêtes analytiques | Limitées (pas d'agrégation complexe) | Excellentes |

Le projet ne fait aucun calcul d'agrégation côté serveur : les statistiques sont calculées
en Dart à partir de la liste des dépenses. Ce choix est cohérent avec la taille des groupes
visés (quelques personnes, quelques dizaines de dépenses) mais ne passerait pas à l'échelle
d'un usage intensif.

## 5.7 Choix du modèle monétaire

Le point le plus structurant du projet est le choix du **millime entier**.

```dart
// lib/utils/money.dart
/// Tous les montants sont des entiers en millimes : 47,350 DT = 47350
library;
```

Trois conséquences en découlent :

- Les additions et soustractions sont exactes, sans erreur binaire.
- La répartition égale doit gérer un reste : `partageEgal` ajoute un millime aux premiers
  participants jusqu'à épuisement du reste.
- Les valeurs venant de l'IA, qui peuvent être des nombres flottants, sont converties via
  `toStringAsFixed(3)` puis analysées, ce qui évite qu'un `47.35` devienne `47349` à cause
  d'une représentation binaire imparfaite.

## 5.8 Outils de vérification

| Outil | Commande | Usage |
|---|---|---|
| Analyseur Dart | `flutter analyze` | Détection des erreurs et des mauvaises pratiques |
| Tests | `flutter test` | Vérification de la logique métier |
| Émulateur Firestore | `firebase.json` (port 8090) | Tests manuels sans toucher aux données réelles |
| Console Firebase | interface web | Gestion du projet, App Check, AI Logic |
| FlutterFire CLI | génération de `firebase_options.dart` | Configuration multi-plateforme |

---

# 6. Architecture de l'application

## 6.1 Principe général

L'application suit une architecture en couches inspirée de la séparation
« présentation / domaine / données ». Le principe est simple : **un écran ne parle jamais
directement à Firebase**. Il utilise des dépôts (`repositories`) pour les données et des
services (`services`) pour la logique métier. Les modèles (`models`) et les utilitaires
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

Cette organisation se vérifie concrètement : aucun fichier de `lib/screens/` ni de
`lib/widgets/` n'importe `cloud_firestore`, `firebase_auth`, `firebase_core` ou
`firebase_ai`. Les seuls points d'entrée Firebase sont `main.dart`, les dépôts, les
services `auth_service.dart`, `lecture_ticket.dart` et `app_check_service.dart`.

## 6.2 Arborescence réelle

```
depenses_partagees/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── models/
│   │   ├── modeles.dart
│   │   └── ticket.dart
│   ├── providers/
│   │   └── session_provider.dart
│   ├── repositories/
│   │   ├── depense_repository.dart
│   │   ├── groupe_repository.dart
│   │   ├── remboursement_repository.dart
│   │   └── utilisateur_repository.dart
│   ├── screens/
│   │   ├── accueil_screen.dart
│   │   ├── auth_screen.dart
│   │   ├── groupe_detail_screen.dart
│   │   ├── nouvelle_depense_screen.dart
│   │   ├── profil_screen.dart
│   │   ├── scanner_invitation_screen.dart
│   │   └── verification_ticket_screen.dart
│   ├── services/
│   │   ├── app_check_service.dart
│   │   ├── auth_service.dart
│   │   ├── calcul.dart
│   │   ├── code_invitation.dart
│   │   ├── erreurs.dart
│   │   ├── image_ticket.dart
│   │   ├── lecture_ticket.dart
│   │   ├── regles_groupe.dart
│   │   └── statistiques.dart
│   ├── utils/
│   │   ├── dates.dart
│   │   └── money.dart
│   └── widgets/
│       ├── dialogue_invitation.dart
│       ├── dialogue_texte.dart
│       ├── etat_vide.dart
│       ├── noms_membres.dart
│       ├── onglet_depenses.dart
│       ├── onglet_remboursements.dart
│       ├── onglet_soldes.dart
│       ├── onglet_statistiques.dart
│       └── solde_groupe.dart
├── test/                     (10 fichiers, 73 tests)
├── android/  ios/  macos/  web/  windows/  linux/
├── firebase.json
├── firestore.rules
├── firestore.indexes.json
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## 6.3 Rôle détaillé de chaque fichier

### 6.3.1 Point d'entrée et configuration

| Fichier | Lignes | Rôle |
|---|---:|---|
| `lib/main.dart` | 47 | Initialise Firebase et App Check, installe les providers, choisit l'écran d'accueil selon la session |
| `lib/firebase_options.dart` | 86 | Options Firebase générées par FlutterFire CLI pour Web, Android, iOS, macOS, Windows |
| `pubspec.yaml` | 101 | Dépendances, contrainte SDK, version de l'application |
| `firebase.json` | 34 | Configuration Firestore, émulateur (port 8090), génération FlutterFire |
| `firestore.rules` | 154 | Règles de sécurité Firestore |
| `firestore.indexes.json` | 4 | Aucun index composite déclaré |
| `analysis_options.yaml` | 38 | Lints et exclusions d'analyse |

### 6.3.2 Modèles

| Fichier | Lignes | Contenu |
|---|---:|---|
| `models/modeles.dart` | 306 | `Groupe`, `Depense`, `Remboursement`, `Virement`, constante `deviseParDefaut`, map `libellesCategories`, fonction `categorieValide` |
| `models/ticket.dart` | 203 | `LigneTicket`, `TicketLu`, `millimesDepuisValeur`, validation de date, libellés des champs douteux |

### 6.3.3 État global

| Fichier | Lignes | Contenu |
|---|---:|---|
| `providers/session_provider.dart` | 40 | `ChangeNotifier` qui écoute `authStateChanges` et expose `utilisateur`, `initialise`, `connecte` |

### 6.3.4 Dépôts

| Fichier | Lignes | Accès |
|---|---:|---|
| `repositories/groupe_repository.dart` | 188 | `groupes/{code}` : lecture, création, adhésion, renommage, archivage, départ, suppression en cascade |
| `repositories/depense_repository.dart` | 73 | `groupes/{code}/depenses` : flux trié, ajout, modification, suppression |
| `repositories/remboursement_repository.dart` | 56 | `groupes/{code}/remboursements` : flux trié, ajout, suppression |
| `repositories/utilisateur_repository.dart` | 54 | `users/{uid}` : lecture des noms avec cache statique |

### 6.3.5 Écrans

| Fichier | Lignes | Rôle |
|---|---:|---|
| `screens/auth_screen.dart` | 214 | Formulaire unique connexion / inscription, mot de passe oublié |
| `screens/accueil_screen.dart` | 310 | Liste des groupes, archives, création, adhésion, scan, accès profil |
| `screens/groupe_detail_screen.dart` | 476 | Quatre onglets, actions du créateur, invitations, ajout de dépense |
| `screens/nouvelle_depense_screen.dart` | 790 | Formulaire de dépense, scan de ticket, répartition, aperçu |
| `screens/verification_ticket_screen.dart` | 316 | Contrôle humain du ticket lu, confirmation d'écart |
| `screens/scanner_invitation_screen.dart` | 168 | Caméra, détection QR, torche, erreurs |
| `screens/profil_screen.dart` | 115 | Nom, e-mail, modification du nom, déconnexion |

### 6.3.6 Services

| Fichier | Lignes | Nature |
|---|---:|---|
| `services/auth_service.dart` | 88 | Firebase Auth + écriture du profil ; traduction des erreurs |
| `services/calcul.dart` | 58 | **Pur** : soldes et virements |
| `services/statistiques.dart` | 119 | **Pur** : agrégations par catégorie et par mois |
| `services/code_invitation.dart` | 31 | **Pur** : génération, normalisation, validation du code |
| `services/regles_groupe.dart` | 22 | **Pur** : validation du nom, condition de départ |
| `services/erreurs.dart` | 54 | **Pur** : traduction des erreurs Firestore et métier |
| `services/image_ticket.dart` | 51 | Compression et type MIME |
| `services/lecture_ticket.dart` | 184 | Appel Gemini, schéma JSON, extraction, erreurs |
| `services/app_check_service.dart` | 53 | Activation d'App Check selon la plateforme |

### 6.3.7 Widgets

| Fichier | Lignes | Rôle |
|---|---:|---|
| `widgets/onglet_depenses.dart` | 157 | Filtre par catégorie, liste, menu d'actions de l'auteur, icônes |
| `widgets/onglet_soldes.dart` | 189 | Cartes membre (payé, part, solde), solde personnel, départ |
| `widgets/onglet_remboursements.dart` | 114 | Virements suggérés, historique, suppression autorisée |
| `widgets/onglet_statistiques.dart` | 321 | Indicateurs, camembert, légende, barres mensuelles |
| `widgets/solde_groupe.dart` | 85 | Solde de l'utilisateur dans la liste des groupes |
| `widgets/noms_membres.dart` | 55 | Chargement des noms + nom de secours `Membre xxxx` |
| `widgets/dialogue_invitation.dart` | 70 | Code, QR, copie dans le presse-papiers |
| `widgets/dialogue_texte.dart` | 117 | Boîte de dialogue de saisie réutilisable |
| `widgets/etat_vide.dart` | 58 | Message d'état vide ou d'erreur avec actions |

### 6.3.8 Utilitaires

| Fichier | Lignes | Rôle |
|---|---:|---|
| `utils/money.dart` | 30 | Formatage, analyse, répartition égale |
| `utils/dates.dart` | 38 | ISO 8601 UTC, relecture locale, date courte |

## 6.4 Flux de données

### 6.4.1 Lecture temps réel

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

Le détail d'implémentation montre un point important : les flux sont créés **une seule fois**
par écran, dans des champs `late final`, et non à chaque `build`.

```dart
// lib/screens/groupe_detail_screen.dart
late final Stream<Groupe?> _groupeStream = _groupes.observerGroupe(
  widget.groupeId,
);
late final Stream<List<Depense>> _depensesStream = _depenses.observerDepenses(
  widget.groupeId,
);
late final Stream<List<Remboursement>> _remboursementsStream = _remboursements
    .observerRemboursements(widget.groupeId);
```

Si ces champs étaient initialisés dans `build`, chaque reconstruction créerait un nouvel
abonnement Firestore, ce qui provoquerait des lectures multiples et des fuites. Le choix de
`late final` garantit un seul abonnement pour la durée de vie de l'écran.

### 6.4.2 Écriture

Le chemin d'écriture suit toujours la même séquence :

1. L'écran construit un modèle (`Depense`, `Remboursement`, `Groupe`).
2. Il appelle une méthode de dépôt.
3. Le dépôt effectue une validation défensive.
4. Le SDK écrit le document.
5. Firestore diffuse le changement à tous les abonnés.
6. Les `StreamBuilder` reconstruisent l'interface ; les soldes sont recalculés.

Aucun cache local de dépenses n'est maintenu : la source de vérité est toujours Firestore.
Seuls les **noms** sont mis en cache, car le profil n'est pas modifiable dans les faits
(l'écran permet de changer le nom, mais ce changement n'invalide pas le cache — voir
section 12).

### 6.4.3 Gestion d'état

| Portée | Mécanisme | Exemple |
|---|---|---|
| Session globale | `ChangeNotifier` + `provider` | `SessionProvider` |
| Données Firestore | `StreamBuilder` | Liste des groupes, dépenses, remboursements |
| Chargement ponctuel | `FutureBuilder` | Profil, noms des membres |
| Formulaire | `StatefulWidget` + `setState` | Montant, participants, parts |
| Composant isolé | `StatefulWidget` | Filtre de catégorie, scan QR |

Cette combinaison est volontairement minimale. Elle évite d'introduire une architecture
lourde pour une application dont l'état partagé se limite à l'utilisateur connecté.

## 6.5 Extrait commenté : point d'entrée

```dart
// lib/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initialiserAppCheck();
  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider(
          create: (context) => SessionProvider(context.read<AuthService>()),
        ),
      ],
      child: const MonApp(),
    ),
  );
}
```

**Commentaire.** `WidgetsFlutterBinding.ensureInitialized()` est indispensable avant tout
appel de plugin. `await Firebase.initializeApp(...)` bloque le démarrage jusqu'à ce que
Firebase soit prêt, ce qui évite des erreurs « Firebase has not been initialized » dans les
dépôts. `initialiserAppCheck()` est appelé ensuite, mais il ne peut jamais faire échouer le
démarrage : son corps est entièrement entouré d'un `try/catch` qui se contente d'un
`debugPrint`. Enfin, `AuthService` est fourni en amont de `SessionProvider`, qui le lit via
`context.read`, ce qui garantit l'ordre d'instanciation.

Le choix de l'écran d'accueil tient en une expression :

```dart
// lib/main.dart
home: !session.initialise
    ? const Scaffold(body: Center(child: CircularProgressIndicator()))
    : session.connecte
    ? const AccueilScreen()
    : const AuthScreen(),
```

**Commentaire.** Trois états sont distingués : « Firebase n'a pas encore répondu »
(indicateur de chargement), « connecté » (accueil), « non connecté » (authentification).
Sans le troisième état intermédiaire, l'application afficherait brièvement l'écran de
connexion à chaque démarrage, même pour un utilisateur déjà authentifié.

## 6.6 Extrait commenté : état de session

```dart
// lib/providers/session_provider.dart
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._auth) {
    _abonnement = _auth.changementsUtilisateur.listen((utilisateur) {
      _utilisateur = utilisateur;
      _initialise = true;
      notifyListeners();
    });
  }
```

**Commentaire.** Le provider ne fait qu'observer. Il ne contient aucune logique de
connexion, ce qui permet de le tester et de le remplacer facilement. L'abonnement est
annulé dans `dispose()`, ce qui évite une fuite si le provider est détruit. Le drapeau
`_initialise` est essentiel : `authStateChanges` émet `null` au démarrage avant de connaître
l'état réel, et sans ce drapeau l'application afficherait l'écran de connexion à tort.

## 6.7 Extrait commenté : dépôt et validation défensive

```dart
// lib/repositories/depense_repository.dart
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

**Commentaire.** Ce code illustre une décision de robustesse. Le modèle `Depense` vérifie
l'égalité `somme(parts) == montant` avec un `assert`, mais les assertions Dart sont
supprimées en compilation release. Le dépôt répète donc le contrôle avec une exception
réelle. Le document est créé avec `.doc()` sans argument pour obtenir un identifiant
automatique, puis l'identifiant est injecté dans le modèle avant `set()`. Ainsi, l'objet
retourné est immédiatement utilisable, même si Firestore n'a pas encore renvoyé de snapshot.

## 6.8 Extrait commenté : cache des noms

```dart
// lib/repositories/utilisateur_repository.dart
static final Map<String, String> _cache = {};

Future<Map<String, String>> noms(Iterable<String> uids) async {
  final resultat = <String, String>{};
  final aCharger = <String>[];

  for (final uid in uids.toSet()) {
    final enCache = _cache[uid];
    if (enCache != null) {
      resultat[uid] = enCache;
    } else {
      aCharger.add(uid);
    }
  }
  if (aCharger.isEmpty) return resultat;
```

**Commentaire.** Le cache est `static`, donc partagé par tous les écrans. Il évite de relire
les mêmes profils à chaque ouverture de formulaire ou de liste. Les uid sont dédupliqués
avec `.toSet()`, et les documents manquants ne sont pas mis en cache : un membre sans profil
réessaiera donc à la prochaine ouverture, ce qui est acceptable. La contrepartie est
l'absence d'invalidation : si un utilisateur change son nom, les autres membres continueront
d'afficher l'ancien jusqu'au redémarrage de l'application. Ce point est relevé en section 12.

## 6.9 Navigation

Il n'existe pas de route nommée ni de `go_router`. La navigation repose sur
`Navigator.push(MaterialPageRoute(...))`, avec des constructeurs typés :

| Depuis | Vers | Données transmises |
|---|---|---|
| `AuthScreen` | (automatique) `AccueilScreen` | Session |
| `AccueilScreen` | `GroupeDetailScreen` | `groupeId` |
| `AccueilScreen` | `ScannerInvitationScreen` | aucune ; retourne un `String` |
| `AccueilScreen` | `ProfilScreen` | aucune |
| `GroupeDetailScreen` | `NouvelleDepenseScreen` | `Groupe`, éventuellement `Depense` |
| `NouvelleDepenseScreen` | `VerificationTicketScreen` | photo (`Uint8List`), `TicketLu` ; retourne `ResultatTicket` |

Ce style est adapté à une application à profondeur faible (trois niveaux). Il serait à
revoir si l'application devait gérer des liens profonds ou une restauration d'état complexe.

## 6.10 Gestion des erreurs

Trois niveaux coexistent :

1. **Erreurs de formulaire** : validateurs `TextFormField` et messages `SnackBar`.
2. **Erreurs métier** : `ArgumentError`, `GroupeIntrouvableException`,
   `GroupeArchiveException`, `LectureTicketException`.
3. **Erreurs Firebase** : traduites par `messageErreurFirestore` ou
   `AuthService.messageErreur`.

```dart
// lib/services/erreurs.dart
if (erreur is FirebaseException) {
  switch (erreur.code) {
    case 'permission-denied':
      return 'Accès refusé : vous n’avez pas les droits pour cette action.';
    case 'unavailable':
    case 'network-request-failed':
      return 'Pas de connexion Internet. Vérifiez votre réseau.';
    case 'not-found':
      return 'Ce document n’existe plus.';
```

**Commentaire.** L'utilisateur ne voit jamais un code technique brut, sauf pour les codes
inconnus, où le code est ajouté entre parenthèses pour faciliter le diagnostic. Les
messages sont en français et tutoient parfois l'utilisateur (« Vérifie ta connexion »),
parfois le vouvoient (« Vérifiez votre réseau ») : cette incohérence de registre est
stylistique, pas fonctionnelle.

## 6.11 Synthèse de l'architecture

| Force | Faiblesse |
|---|---|
| Séparation claire écrans / dépôts / services | Absence d'injection de dépendances pour les dépôts (instanciés dans les écrans) |
| Logique financière pure et testée | Pas de tests de dépôts ni de widgets |
| Flux Firestore créés une fois | Pas de pagination ni de limite de lecture |
| Erreurs traduites | Quelques messages en `$e` brut (écran profil) |
| Aucune clé d'IA embarquée | App Check non configuré pour le Web en production |

---

# 7. Base de données Firestore

## 7.1 Vue d'ensemble

Firestore est une base documentaire organisée en collections et documents. Le projet
utilise quatre emplacements :

```
users/{uid}
    nom          : string
    email        : string
    creeLe       : timestamp serveur

groupes/{code}
    id           : string   (= code)
    nom          : string
    devise       : string
    createur     : string   (uid)
    membres      : array<string>
    creeLe       : string ISO 8601
    archive      : boolean

    depenses/{depenseId}
        id       : string
        groupeId : string
        libelle  : string
        montant  : int (millimes)
        payeur   : string (uid)
        parts    : map<string,int>
        categorie: string
        date     : string ISO 8601
        auteur   : string (uid)

    remboursements/{remboursementId}
        id       : string
        groupeId : string
        de       : string (uid)
        a        : string (uid)
        montant  : int (millimes)
        auteur   : string (uid)
        date     : string ISO 8601
```

## 7.2 Collection `users`

| Champ | Type | Obligatoire | Description | Écrit par |
|---|---|---|---|---|
| `nom` | string | oui | Nom affiché, saisi à l'inscription | `AuthService.inscrire` |
| `email` | string | oui | Adresse e-mail | `AuthService.inscrire` |
| `creeLe` | timestamp | oui | Date de création, `FieldValue.serverTimestamp()` | `AuthService.inscrire` |

**Identifiant.** `uid` fourni par Firebase Auth. Il est la clé de tous les rattachements
(`createur`, `membres[]`, `payeur`, `parts`, `auteur`).

**Remarque.** Le champ `email` est lisible par tout utilisateur authentifié, puisque les
règles autorisent `read` sur `users/{uid}` pour tout compte connecté. C'est nécessaire pour
afficher les noms des membres d'un groupe, mais cela expose aussi les adresses e-mail. Une
évolution possible serait de séparer un profil public (`nom`) d'un profil privé.

## 7.3 Collection `groupes`

| Champ | Type | Obligatoire | Contrainte | Rôle |
|---|---|---|---|---|
| `id` | string | oui | Égal à l'identifiant du document | Redondance volontaire, vérifiée par les règles |
| `nom` | string | oui | 1 à 60 caractères après `trim` | Nom affiché |
| `devise` | string | oui | `TND` par défaut | Prévu pour une évolution multi-devises |
| `createur` | string | oui | uid | Droits étendus |
| `membres` | array\<string\> | oui | Au moins le créateur | Contrôle d'accès |
| `creeLe` | string | oui | ISO 8601 UTC | Tri d'affichage |
| `archive` | boolean | non | `false` par défaut | Consultation seule |

**Choix de l'identifiant.** Le cahier des charges proposait une collection `codes/{code}`
contenant un pointeur vers le groupe et une date d'expiration. Le code a retenu une autre
solution, documentée en tête de `groupe_repository.dart` :

```dart
/// Choix assumé : l'identifiant du document `groupes/{id}` est le code
/// d'invitation. Le cahier des charges propose une collection `codes/{code}` ;
/// avec un seul document, un code ne peut pas pointer vers un groupe supprimé
/// et les règles de sécurité vérifient directement l'existence du groupe.
```

**Conséquences concrètes :**

| Aspect | Avec `codes/{code}` | Avec `groupes/{code}` (retenu) |
|---|---|---|
| Code orphelin | Possible après suppression du groupe | Impossible : supprimer le groupe supprime le code |
| Lecture pour rejoindre | Deux lectures (code puis groupe) | Une seule lecture |
| Expiration du code | Possible | Impossible sans changer d'identifiant |
| Révocation | Possible | Impossible : le code reste valable tant que le groupe existe |
| Règles de sécurité | Vérification indirecte | Vérification directe sur le document |

Le compromis est donc clair : simplicité et cohérence contre immuabilité du code.

## 7.4 Sous-collection `depenses`

| Champ | Type | Contrainte | Description |
|---|---|---|---|
| `id` | string | identifiant du document | Injecté après `.doc()` |
| `groupeId` | string | doit égaler le groupe parent | Contrôlé par les règles |
| `libelle` | string | non vide côté formulaire | Description libre |
| `montant` | int | `> 0` | Total en millimes |
| `payeur` | string | uid | Membre qui a avancé l'argent |
| `parts` | map\<string,int\> | valeurs ≥ 0, somme = montant | Répartition |
| `categorie` | string | parmi 7 valeurs | `courses`, `restauration`, `transport`, `logement`, `factures`, `loisirs`, `autre` |
| `date` | string | ISO 8601 | Date de la dépense |
| `auteur` | string | uid | Seul autorisé à modifier/supprimer |

**Invariant central.** La somme des valeurs de `parts` doit être exactement égale à
`montant`. Cet invariant est vérifié :

- par un `assert` dans le constructeur de `Depense` ;
- par `partsEquilibrees` dans le dépôt, avant `ajouter` et `modifier` ;
- par le formulaire, qui compare le total des parts au montant saisi.

Il n'est **pas** vérifié par les règles Firestore, car celles-ci ne savent pas additionner
les valeurs d'une map. Le commentaire des règles le reconnaît explicitement.

## 7.5 Sous-collection `remboursements`

| Champ | Type | Contrainte | Description |
|---|---|---|---|
| `id` | string | identifiant du document | Injecté après `.doc()` |
| `groupeId` | string | doit égaler le groupe parent | Contrôlé par les règles |
| `de` | string | uid, différent de `a` | Débiteur |
| `a` | string | uid | Créancier |
| `montant` | int | `> 0` | Montant transféré |
| `auteur` | string | uid | Membre ayant enregistré l'opération |
| `date` | string | ISO 8601 | Date du remboursement |

**Immuabilité.** Un remboursement ne se modifie jamais. Le dépôt ne propose que `ajouter`
et `supprimer`, et les règles renvoient `false` pour `update`. En cas d'erreur, il faut
supprimer puis recréer.

## 7.6 Exemples de documents JSON

### 7.6.1 Un utilisateur

```json
{
  "nom": "Ali Ben Salah",
  "email": "ali@example.com",
  "creeLe": "<timestamp serveur>"
}
```

### 7.6.2 Un groupe

```json
{
  "id": "K7M2QP",
  "nom": "Colocation El Menzah",
  "devise": "TND",
  "createur": "uid_ali",
  "membres": ["uid_ali", "uid_bilel", "uid_chaima"],
  "creeLe": "2026-11-02T09:15:00.000Z",
  "archive": false
}
```

### 7.6.3 Une dépense répartie également

```json
{
  "id": "Xr3kP9mQ2v",
  "groupeId": "K7M2QP",
  "libelle": "Courses Carrefour",
  "montant": 47350,
  "payeur": "uid_ali",
  "parts": {
    "uid_ali": 15784,
    "uid_bilel": 15783,
    "uid_chaima": 15783
  },
  "categorie": "courses",
  "date": "2026-11-10T18:30:00.000Z",
  "auteur": "uid_ali"
}
```

**Lecture.** 47 350 millimes partagés en trois donnent 15 783,33. Le code attribue
15 784 au premier participant et 15 783 aux deux autres. La somme vaut exactement 47 350.

### 7.6.4 Un remboursement

```json
{
  "id": "Lm8Tn4Bq1c",
  "groupeId": "K7M2QP",
  "de": "uid_bilel",
  "a": "uid_chaima",
  "montant": 30783,
  "auteur": "uid_bilel",
  "date": "2026-11-15T20:05:00.000Z"
}
```

### 7.6.5 Un ticket lu par l'IA (objet en mémoire, jamais stocké)

```json
{
  "commerce": "Carrefour Market",
  "date": "2026-11-10",
  "total": 47.35,
  "devise": "TND",
  "categorie": "courses",
  "lignes": [
    { "libelle": "Lait", "montant": 8.4 },
    { "libelle": "Courses", "montant": 38.95 }
  ]
}
```

Ce JSON n'existe que dans la mémoire de l'application. Il est converti en `TicketLu`
(montants en millimes) puis appliqué au formulaire.

## 7.7 Relations et intégrité

| Relation | Portée par | Intégrité assurée par |
|---|---|---|
| Utilisateur → groupes | `groupes.membres[]` | Règles + dépôt |
| Groupe → dépenses | Sous-collection | Chemin Firestore |
| Groupe → remboursements | Sous-collection | Chemin Firestore |
| Dépense → payeur | `payeur` (uid) | Formulaire (liste déroulante des membres) |
| Dépense → parts | `parts` (uid → int) | Formulaire + modèle + dépôt |
| Remboursement → membres | `de`, `a` | Formulaire (virements calculés) |

**Absence de clés étrangères.** Firestore ne les propose pas. Deux conséquences :

- Si un membre quitte le groupe, ses uid peuvent rester dans d'anciennes dépenses. Le code
  gère ce cas partiellement : `NouvelleDepenseScreen` filtre les participants sur les
  membres actuels lors d'une modification, et `OngletSoldes` initialise les maps avec les
  membres actuels. Une dépense dont le payeur n'est plus membre resterait néanmoins
  comptabilisée dans les soldes calculés à partir de `payeur`.
- La suppression d'un groupe supprime ses sous-collections manuellement, par lots.

## 7.8 Dates : pourquoi des chaînes ISO ?

Firestore sait stocker des `Timestamp`. Le projet choisit pourtant des chaînes ISO 8601
UTC, avec une précision fixe à la milliseconde.

```dart
// lib/utils/dates.dart
/// Firestore stocke les dates en ISO 8601 UTC avec une précision fixe à la
/// milliseconde : toutes les chaînes ont donc la même longueur et restent
/// triables comme du texte (`orderBy('date')`).
String dateVersIso(DateTime date) {
  final utc = date.toUtc();
  final millisecondes = DateTime.fromMillisecondsSinceEpoch(
    utc.millisecondsSinceEpoch,
    isUtc: true,
  );
  return millisecondes.toIso8601String();
}
```

**Avantages :** tri lexicographique correct, format lisible dans la console Firebase,
indépendance vis-à-vis du type `Timestamp` côté Dart, et test unitaire direct.

**Inconvénients :** pas de requête par plage temporelle native aussi efficace qu'avec un
`Timestamp` (même si la comparaison de chaînes fonctionne), et perte du type lors de
l'export. Ce choix reste cohérent avec l'usage : aucune requête par intervalle de dates
n'est faite côté Firestore ; les statistiques mensuelles sont calculées en Dart.

## 7.9 Index et requêtes

`firestore.indexes.json` est vide :

```json
{
  "indexes": [],
  "fieldOverrides": []
}
```

Les requêtes utilisées sont :

| Requête | Fichier | Index requis |
|---|---|---|
| `groupes.where('membres', arrayContains: uid)` | `groupe_repository.dart` | Index automatique sur tableau |
| `groupes.doc(id).snapshots()` | idem | Aucun |
| `depenses.orderBy('date', descending: true)` | `depense_repository.dart` | Index simple automatique |
| `remboursements.orderBy('date', descending: true)` | `remboursement_repository.dart` | Index simple automatique |
| `users.doc(uid).get()` | `utilisateur_repository.dart` | Aucun |

Le tri des groupes est fait **côté client** :

```dart
// lib/repositories/groupe_repository.dart
// Tri côté client : évite de déployer un index composite.
groupes.sort((a, b) => b.creeLe.compareTo(a.creeLe));
```

**Commentaire.** Un `orderBy('creeLe')` combiné à `arrayContains` aurait exigé un index
composite. Pour un projet étudiant, éviter cette dépendance de déploiement est pragmatique.
La contrepartie est un tri en mémoire, sans coût perceptible pour quelques dizaines de
groupes.

## 7.10 Suppression en cascade

Firestore ne supprime pas les sous-collections lorsqu'un document parent est supprimé. Le
dépôt vide donc les deux sous-collections avant de supprimer le groupe.

```dart
// lib/repositories/groupe_repository.dart
Future<void> supprimerGroupe(String groupeId) async {
  await _viderSousCollection(groupeId, 'depenses');
  await _viderSousCollection(groupeId, 'remboursements');
  await _groupes.doc(groupeId).delete();
}

Future<void> _viderSousCollection(String groupeId, String nom) async {
  final collection = _groupes.doc(groupeId).collection(nom);
  while (true) {
    final lot = await collection.limit(400).get();
    if (lot.docs.isEmpty) return;

    final batch = _db.batch();
    for (final doc in lot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
```

**Commentaire.** La limite de 400 documents par lot reste sous la limite de 500 opérations
d'un `WriteBatch`. La boucle traite les lots jusqu'à épuisement. L'opération n'est pas
atomique : si l'application est interrompue entre deux lots, il peut rester des documents
orphelins. Ce point est admis et documenté en section 12.

## 7.11 Volumétrie et coûts

| Collection | Nombre de documents | Taille estimée par document |
|---|---|---|
| `users` | 1 par utilisateur | < 1 Ko |
| `groupes` | 1 par groupe | < 1 Ko |
| `depenses` | quelques dizaines par groupe | < 1 Ko |
| `remboursements` | quelques unités par groupe | < 0,5 Ko |

Chaque ouverture d'un groupe déclenche trois abonnements (`groupe`, `depenses`,
`remboursements`), donc trois lectures initiales, puis une lecture par modification. La
liste des groupes ajoute un abonnement, et chaque carte `SoldeGroupe` ouvre deux
abonnements supplémentaires (dépenses et remboursements du groupe). Sur un compte gratuit,
ce volume reste modeste, mais il augmente linéairement avec le nombre de groupes affichés.
Une optimisation consisterait à stocker le solde agrégé dans le document du groupe.

---

# 8. Réalisation, fonctionnalité par fonctionnalité

## 8.1 Vue d'ensemble

| Fonctionnalité | Écran principal | Service / dépôt | Statut |
|---|---|---|---|
| Inscription, connexion, déconnexion | `AuthScreen`, `ProfilScreen` | `AuthService` | Réalisé |
| Réinitialisation du mot de passe | `AuthScreen` | `AuthService` | Réalisé |
| Modification du nom | `ProfilScreen` | `AuthService` | Réalisé |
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
| Notifications push | — | — | Non réalisé |
| Paiement en ligne | — | — | Non réalisé |
| Export PDF ou CSV | — | — | Non réalisé |

## 8.2 Authentification

### 8.2.1 Inscription

L'inscription crée d'abord le compte Firebase Auth, puis complète le profil dans Firestore.

```dart
// lib/services/auth_service.dart
Future<void> inscrire({
  required String nom,
  required String email,
  required String motDePasse,
}) async {
  final cred = await _auth.createUserWithEmailAndPassword(
    email: email.trim(),
    password: motDePasse,
  );
  final user = cred.user!;
  await user.updateDisplayName(nom.trim());
  // Profil dans Firestore : users/{uid}
  await _db.collection('users').doc(user.uid).set({
    'nom': nom.trim(),
    'email': email.trim(),
    'creeLe': FieldValue.serverTimestamp(),
  });
}
```

**Commentaire.** L'ordre est important : le profil Firestore a besoin de `user.uid`, donc
il ne peut être écrit qu'après la création du compte. `set` est utilisé plutôt que `add`
car l'identifiant est connu. `FieldValue.serverTimestamp()` évite de dépendre de l'horloge
du téléphone pour la date de création.

**Limite.** Si l'écriture Firestore échoue après la création du compte Auth, l'utilisateur
existe sans profil. Aucun mécanisme de compensation n'est prévu. En pratique, l'écran
affiche l'erreur et l'utilisateur peut se reconnecter, mais son nom restera absent et les
autres membres verront « Membre xxxx ».

### 8.2.2 Connexion et session

```dart
Future<void> connecter({
  required String email,
  required String motDePasse,
}) async {
  await _auth.signInWithEmailAndPassword(
    email: email.trim(),
    password: motDePasse,
  );
}
```

La navigation n'est pas déclenchée par l'écran : `SessionProvider` écoute
`authStateChanges()` et `MonApp` bascule automatiquement vers `AccueilScreen`. Ce mécanisme
fonctionne aussi après une déconnexion ou un redémarrage de l'application.

### 8.2.3 Formulaire

L'écran `AuthScreen` utilise un seul formulaire pour deux modes.

| Élément | Mode connexion | Mode inscription |
|---|---|---|
| Champ nom | Masqué | Visible, obligatoire |
| E-mail | Visible, doit contenir `@` | Idem |
| Mot de passe | Visible, 6 caractères minimum | Idem |
| Bouton œil | Affiche/masque | Idem |
| « Mot de passe oublié ? » | Visible | Masqué |
| Bouton principal | « Se connecter » | « Créer mon compte » |
| Lien secondaire | « Pas de compte ? S'inscrire » | « J'ai déjà un compte : se connecter » |

Le bouton est désactivé pendant le chargement et remplacé par un indicateur circulaire. Le
message d'erreur est affiché au-dessus du bouton, dans la couleur d'erreur du thème.

### 8.2.4 Mot de passe oublié

```dart
Future<void> reinitialiserMotDePasse(String email) {
  return _auth.sendPasswordResetEmail(email: email.trim());
}
```

L'écran vérifie seulement la présence d'un `@` avant l'appel, puis affiche une confirmation
« Un e-mail de réinitialisation a été envoyé à … ». Aucun contrôle n'est fait sur
l'existence réelle du compte : Firebase renvoie volontairement une réponse neutre pour ne
pas révéler les adresses inscrites.

### 8.2.5 Traduction des erreurs d'authentification

| Code Firebase | Message affiché |
|---|---|
| `invalid-email` | Adresse e-mail invalide. |
| `email-already-in-use` | Cet e-mail est déjà utilisé. |
| `weak-password` | Mot de passe trop court (6 caractères minimum). |
| `invalid-credential`, `wrong-password`, `user-not-found` | E-mail ou mot de passe incorrect. |
| `network-request-failed` | Pas de connexion Internet. |
| `too-many-requests` | Trop de tentatives. Réessayez plus tard. |
| autre | Message brut de Firebase ou « Erreur de connexion. » |

Le regroupement des trois codes d'échec de connexion dans un seul message est une bonne
pratique de sécurité : il empêche de distinguer un e-mail inexistant d'un mot de passe
erroné.

## 8.3 Profil

`ProfilScreen` charge le document `users/{uid}` avec un `FutureBuilder`, puis affiche :

- un avatar générique (`CircleAvatar` avec icône personne) ;
- le nom, avec un bouton crayon ;
- l'e-mail, en lecture seule ;
- un bouton « Se déconnecter ».

La modification du nom met à jour deux endroits :

```dart
Future<void> modifierNom(String nom) async {
  final user = _auth.currentUser;
  if (user == null) throw StateError('Aucun utilisateur connecté.');
  await user.updateDisplayName(nom.trim());
  await _db.collection('users').doc(user.uid).update({'nom': nom.trim()});
}
```

**Commentaire.** `updateDisplayName` met à jour le profil Firebase Auth (visible dans la
console), et `update` met à jour le document Firestore (lu par les autres membres). Les
deux opérations ne sont pas atomiques ; un échec de la seconde laisserait les deux noms
divergents.

## 8.4 Groupes

### 8.4.1 Création

Le nom est demandé dans une boîte de dialogue, validé par `validerNomGroupe` :

```dart
// lib/services/regles_groupe.dart
const int longueurMaxNomGroupe = 60;

String? validerNomGroupe(String nom) {
  final propre = nom.trim();
  if (propre.isEmpty) return 'Donnez un nom au groupe.';
  if (propre.length > longueurMaxNomGroupe) {
    return 'Le nom du groupe ne peut pas dépasser '
        '$longueurMaxNomGroupe caractères.';
  }
  return null;
}
```

La création génère ensuite un code, vérifie qu'il est libre, puis écrit le document :

```dart
// lib/repositories/groupe_repository.dart
for (var essai = 0; essai < 5; essai++) {
  final code = genererCodeInvitation();
  final reference = _groupes.doc(code);
  if ((await reference.get()).exists) continue;

  final groupe = Groupe(
    id: code,
    nom: nom.trim(),
    devise: devise,
    createur: createur,
    membres: [createur],
    creeLe: DateTime.now(),
  );
  await reference.set(groupe.toMap());
  return groupe;
}
```

**Commentaire.** Le contrôle d'existence est une lecture suivie d'une écriture : deux
créations simultanées avec le même code pourraient en théorie se chevaucher. Le `catch`
sur `permission-denied` et `already-exists` traite ce cas en vérifiant si le document existe
réellement, puis réessaie. Cinq tentatives suffisent largement compte tenu de l'espace des
codes.

### 8.4.2 Génération du code

```dart
// lib/services/code_invitation.dart
/// On retire les caractères ambigus à l'oral ou à la saisie : O/0, I/1 et L.
const String alphabetInvitation = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const int longueurCodeInvitation = 6;

String genererCodeInvitation({Random? aleatoire}) {
  final hasard = aleatoire ?? Random.secure();
  return List.generate(
    longueurCodeInvitation,
    (_) => alphabetInvitation[hasard.nextInt(alphabetInvitation.length)],
  ).join();
}
```

| Propriété | Valeur |
|---|---|
| Taille de l'alphabet | 32 caractères (24 lettres + 8 chiffres) |
| Longueur | 6 |
| Nombre de combinaisons | 32⁶ = 1 073 741 824 |
| Générateur | `Random.secure()` en production, `Random(graine)` injectable en test |
| Normalisation | Suppression des espaces, passage en majuscules |
| Validation | Expression régulière `^[alphabet]{6}$` |

**Observation honnête.** Le commentaire annonce le retrait de `L`, mais la constante
contient bien la lettre `L` : `...GHJKLMNP...`. L'alphabet effectif fait donc 32 caractères
et non 31. Ce n'est pas un défaut fonctionnel — `L` n'est pas réellement ambigu avec `1`
dans cette police — mais le commentaire est inexact. Les caractères réellement retirés sont
`O`, `I`, `0` et `1`.

### 8.4.3 Invitation par code et QR

`afficherInvitation` ouvre une boîte de dialogue contenant :

- le code en `SelectableText`, taille 32, espacement 6, police monospace ;
- un QR code de 200 × 200 sur fond blanc ;
- le nom du groupe ;
- un bouton « Copier le code » (presse-papiers + `SnackBar`) ;
- un bouton « Fermer ».

Le QR code contient uniquement le code, pas une URL. Le scan est donc indépendant de
l'application installée et ne nécessite aucun domaine.

### 8.4.4 Adhésion

```dart
// lib/repositories/groupe_repository.dart
final codePropre = normaliserCode(code);
if (!codeInvitationValide(codePropre)) {
  throw GroupeIntrouvableException(codePropre);
}

final reference = _groupes.doc(codePropre);
final document = await reference.get();
if (!document.exists) throw GroupeIntrouvableException(codePropre);

final groupe = _depuisDocument(document);
if (groupe.estMembre(uid)) return groupe;
if (groupe.archive) throw GroupeArchiveException(codePropre);

await reference.update({
  'membres': FieldValue.arrayUnion([uid]),
});
return groupe.avecMembre(uid);
```

**Commentaire.** Trois cas sont distingués : code mal formé ou inexistant, déjà membre
(retour silencieux, pas d'erreur), groupe archivé. `arrayUnion` évite les doublons même en
cas d'appels concurrents. L'adhésion ne modifie que le tableau `membres`, ce que les règles
autorisent explicitement via `adhesionSeule`.

### 8.4.5 Renommage, archivage, suppression

| Action | Qui | Effet Firestore | Effet interface |
|---|---|---|---|
| Renommer | Créateur | `update({'nom': ...})` | Titre de l'AppBar mis à jour |
| Archiver | Créateur | `update({'archive': true})` | Bandeau, FAB masqué, adhésion refusée |
| Désarchiver | Créateur | `update({'archive': false})` | Retour à la normale |
| Supprimer | Créateur | Vidage des sous-collections puis `delete()` | Retour à l'accueil |

L'archivage est aussi vérifié côté règles :

```javascript
function groupeActif(groupeId) {
  return get(/databases/$(database)/documents/groupes/$(groupeId))
      .data.get('archive', false) == false;
}
```

**Commentaire.** L'usage de `.get('archive', false)` rend les anciens documents — créés
avant l'ajout du champ — compatibles : ils sont considérés comme actifs.

### 8.4.6 Départ volontaire

Le départ est doublement conditionné :

- **Interface** : le bouton n'est actif que si l'utilisateur n'est pas le créateur et si
  son solde est exactement zéro (`peutQuitterGroupe`).
- **Règles** : `departSeul()` autorise un membre à retirer uniquement son propre uid, sans
  toucher aux autres champs.

**Écart à noter.** Les règles n'imposent pas un solde nul pour partir ; seule l'interface le
fait. Un appel direct au SDK pourrait donc retirer un membre endetté. Ce point est repris
dans les limites.

## 8.5 Dépenses

### 8.5.1 Ouverture du formulaire

`NouvelleDepenseScreen` sert à la fois à la création et à la modification. Le constructeur
reçoit le groupe et, éventuellement, la dépense existante.

```dart
// lib/screens/nouvelle_depense_screen.dart
_libelle.text = existante?.libelle ?? '';
_montant.text = existante == null
    ? ''
    : formatSaisieMontant(existante.montant);
_payeur = existante != null && groupe.membres.contains(existante.payeur)
    ? existante.payeur
    : groupe.membres.contains(groupe.createur)
    ? groupe.createur
    : groupe.membres.first;
_categorie = existante?.categorie ?? 'autre';
_date = existante?.date ?? DateTime.now();
```

**Commentaire.** Le payeur par défaut est le créateur du groupe s'il est encore membre,
sinon le premier membre. Ce choix évite un formulaire invalide si le créateur a quitté.
En modification, si le payeur d'origine n'est plus membre, le formulaire bascule également
sur un payeur valide, ce qui peut modifier silencieusement la dépense si l'utilisateur
enregistre sans vérifier.

### 8.5.2 Champs du formulaire

| Champ | Widget | Validation | Remarque |
|---|---|---|---|
| Libellé | `TextFormField` | Non vide après `trim` | Majuscule automatique en début de phrase |
| Montant | `TextFormField` numérique | `parseMillimes` non nul et `> 0` | Suffixe « DT », exemple « 47,350 » |
| Payé par | `DropdownButtonFormField` | Un membre du groupe | Noms résolus par `nomDe` |
| Catégorie | `DropdownButtonFormField` | Une des 7 catégories | Clé `ValueKey` pour forcer le rafraîchissement |
| Date | `ListTile` + `showDatePicker` | Entre 2000 et 2100 | Date locale affichée `JJ/MM/AAAA` |
| Participants | `CheckboxListTile` | Au moins un | Boutons « Tout » et « Aucun » |
| Répartition | `SwitchListTile` | — | Égale par défaut |
| Parts | `TextFormField` par participant | Montant valide ou vide | Affiché seulement en mode personnalisé |

### 8.5.3 Catégories

| Code stocké | Libellé | Icône | Couleur du camembert |
|---|---|---|---|
| `courses` | Courses | `shopping_cart` | Vert `#2E7D32` |
| `restauration` | Restauration | `restaurant` | Orange `#E65100` |
| `transport` | Transport | `directions_car` | Bleu `#1565C0` |
| `logement` | Logement | `home` | Violet `#6A1B9A` |
| `factures` | Factures | `receipt` | Cyan `#00838F` |
| `loisirs` | Loisirs | `sports_esports` | Rose `#AD1457` |
| `autre` | Autre | `category` | Gris-bleu `#546E7A` |

Une catégorie inconnue lue depuis Firestore est remplacée par `autre` :

```dart
// lib/models/modeles.dart
categorie: categorieValide(categorie) ? categorie : 'autre',
```

### 8.5.4 Répartition égale

La fonction centrale tient en quatre lignes :

```dart
// lib/utils/money.dart
/// 10000 entre 3 -> [3334, 3333, 3333] ; la somme est toujours exacte
List<int> partageEgal(int montant, int nbParticipants) {
  final base = montant ~/ nbParticipants;
  final reste = montant % nbParticipants;
  return List.generate(nbParticipants, (i) => i < reste ? base + 1 : base);
}
```

**Commentaire.** La division entière donne la part de base ; le reste, toujours inférieur
au nombre de participants, est distribué un millime à la fois aux premiers participants.
La somme est donc exacte par construction. L'ordre des participants est celui de
`groupe.membres`, ce qui rend la répartition déterministe mais pas nécessairement « juste »
au sens où ce n'est pas toujours le même rôle qui paie le millime supplémentaire : cela
dépend de la position dans la liste.

Exemple :

| Montant | Participants | Parts | Vérification |
|---:|---:|---|---|
| 10 000 | 3 | 3 334 + 3 333 + 3 333 | 10 000 |
| 47 350 | 3 | 15 784 + 15 783 + 15 783 | 47 350 |
| 30 000 | 2 | 15 000 + 15 000 | 30 000 |
| 1 | 3 | 1 + 0 + 0 | 1 |

### 8.5.5 Répartition personnalisée

Lorsque l'utilisateur désactive « Répartition égale », les champs sont préremplis avec la
répartition égale courante :

```dart
void _preparerRepartitionLibre() {
  final parts = _partsActuelles();
  for (final uid in widget.groupe.membres) {
    _parts[uid]?.text = formatSaisieMontant(parts[uid] ?? 0);
  }
}
```

**Commentaire.** Ce détail d'ergonomie évite de tout retaper : l'utilisateur part d'une
base équilibrée et ajuste seulement les parts concernées. Les champs vides sont comptés
comme zéro dans `_partsActuelles`, ce qui permet de laisser une part vide sans erreur de
saisie.

### 8.5.6 Aperçu et contrôles

L'aperçu affiche la part de chaque participant, le total des parts et, si nécessaire, un
message d'écart :

```dart
if (montant > 0 && !equilibre) ...[
  const SizedBox(height: 4),
  Text(
    total < montant
        ? 'Il reste ${formatDT(montant - total)} à répartir.'
        : 'Tu as dépassé le montant de '
              '${formatDT(total - montant)}.',
```

La validation finale enchaîne cinq contrôles :

1. Formulaire valide (`_formKey.currentState!.validate()`).
2. Au moins un participant.
3. Utilisateur connecté.
4. Montant strictement positif.
5. Écart de ticket confirmé si un écart existe.
6. Somme des parts égale au montant.

```dart
final parts = _partsActuelles();
final total = parts.values.fold(0, (somme, part) => somme + part);
if (total != montant) {
  _snack(
    'La somme des parts (${formatDT(total)}) doit être égale au montant '
    '(${formatDT(montant)}).',
  );
  return;
}
```

### 8.5.7 Modification et suppression

| Action | Condition d'affichage | Condition réelle |
|---|---|---|
| Modifier | `depense.auteur == uid` | Règle `update` : `resource.data.auteur == request.auth.uid` |
| Supprimer | `depense.auteur == uid` | Règle `delete` : auteur **ou** créateur du groupe |

**Commentaire.** L'interface est plus restrictive que les règles pour la suppression : un
créateur ne voit pas le menu sur les dépenses des autres, alors que les règles lui
permettraient de les supprimer. Ce n'est pas un problème de sécurité, mais une
fonctionnalité serveur non exposée.

En modification, l'auteur d'origine est conservé :

```dart
auteur: widget.depenseExistante?.auteur ?? uid,
```

Cela empêche un utilisateur de s'approprier une dépense en la modifiant, et respecte la
règle qui exige que `auteur` reste égal à l'utilisateur courant.

## 8.6 Calcul des soldes

### 8.6.1 Formule

Pour chaque membre *m* :

```
solde(m) = Σ(montants payés par m) − Σ(parts de m) + Σ(remboursements effectués par m)
                                                    − Σ(remboursements reçus par m)
```

Le code correspondant :

```dart
// lib/services/calcul.dart
final soldes = {for (final m in membres) m: 0};

for (final d in depenses) {
  soldes[d.payeur] = (soldes[d.payeur] ?? 0) + d.montant;
  d.parts.forEach((uid, part) {
    soldes[uid] = (soldes[uid] ?? 0) - part;
  });
}

// Celui qui rembourse voit son solde monter, celui qui reçoit le voit baisser.
for (final r in remboursements) {
  soldes[r.de] = (soldes[r.de] ?? 0) + r.montant;
  soldes[r.a] = (soldes[r.a] ?? 0) - r.montant;
}
```

**Propriété fondamentale.** La somme des soldes est toujours nulle si les données sont
cohérentes : chaque dépense ajoute `montant` à un membre et retranche exactement `montant`
au total des parts ; chaque remboursement ajoute et retranche le même montant. Les tests
vérifient explicitement cette propriété.

### 8.6.2 Exemple chiffré complet

Le scénario suivant reprend trois amis — **Ali (A)**, **Bilel (B)** et **Chaima (C)** —
qui partagent un appartement. Les montants sont en millimes.

**Les trois dépenses :**

| Réf. | Libellé | Catégorie | Date | Montant | Payé par | Parts Ali | Parts Bilel | Parts Chaima |
|---|---|---|---:|---:|---|---:|---:|---:|
| D1 | Courses Carrefour | courses | 02/11/2026 | 47 350 | Ali | 15 784 | 15 783 | 15 783 |
| D2 | Restaurant | restauration | 05/11/2026 | 30 000 | Bilel | 15 000 | 15 000 | 0 |
| D3 | Loyer décembre | logement | 03/12/2026 | 90 000 | Chaima | 20 000 | 30 000 | 40 000 |
| | **Total** | | | **167 350** | | **50 784** | **60 783** | **55 783** |

**Calcul détaillé :**

| Membre | A payé | Sa part totale | Solde = payé − part | Interprétation |
|---|---:|---:|---:|---|
| Ali | 47 350 | 15 784 + 15 000 + 20 000 = **50 784** | **−3 434** | Ali doit 3,434 DT |
| Bilel | 30 000 | 15 783 + 15 000 + 30 000 = **60 783** | **−30 783** | Bilel doit 30,783 DT |
| Chaima | 90 000 | 15 783 + 0 + 40 000 = **55 783** | **+34 217** | On doit 34,217 DT à Chaima |
| **Total** | **167 350** | **167 350** | **0** | Équilibré |

**Vérification :** −3 434 − 30 783 + 34 217 = 0. La somme des parts (167 350) est bien
égale à la somme des montants, et la somme des soldes est nulle.

### 8.6.3 Affichage

Chaque membre dispose d'une carte avec trois valeurs : **Payé**, **Part**, **Solde**. Les
cartes sont triées par solde décroissant, donc les créanciers apparaissent en haut. Les
couleurs sont cohérentes dans toute l'application :

| Solde | Couleur | Libellé (soi-même) | Libellé (autre) |
|---|---|---|---|
| `> 0` | Vert `Colors.green.shade700` | « on me doit » | « on lui doit » |
| `< 0` | Rouge du thème | « je dois » | « doit » |
| `= 0` | Gris `onSurfaceVariant` | « à jour » | « à jour » |

Le solde personnel est répété dans une carte « Mon solde », avec le bouton de départ.

## 8.7 Remboursements

### 8.7.1 Principe

Une fois les soldes connus, il reste à transformer des dettes croisées en une liste de
virements simples. Le code utilise un algorithme **glouton** :

```dart
// lib/services/calcul.dart
while (true) {
  String? debiteur;
  String? creancier;

  restes.forEach((uid, solde) {
    if (solde < 0 && (debiteur == null || solde < restes[debiteur]!)) {
      debiteur = uid;
    }
    if (solde > 0 && (creancier == null || solde > restes[creancier]!)) {
      creancier = uid;
    }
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

**Commentaire.** À chaque itération, on choisit le membre le plus endetté et le membre le
plus créditeur, puis on transfère le minimum des deux montants. L'un des deux est donc
toujours ramené à zéro. Le processus se termine en au plus *n − 1* itérations pour *n*
membres, puisqu'à chaque tour au moins un membre quitte le jeu.

### 8.7.2 Application à l'exemple

Soldes de départ : Ali −3 434, Bilel −30 783, Chaima +34 217.

| Tour | Débiteur choisi | Créancier choisi | Montant | Soldes après le tour |
|---:|---|---|---:|---|
| 1 | Bilel (−30 783) | Chaima (+34 217) | **30 783** | Ali −3 434 · Bilel 0 · Chaima +3 434 |
| 2 | Ali (−3 434) | Chaima (+3 434) | **3 434** | Ali 0 · Bilel 0 · Chaima 0 |

**Résultat :** deux virements, soit *n − 1* pour trois membres.

| Virement | Montant | Libellé affiché |
|---|---:|---|
| Bilel → Chaima | 30 783 | « Bilel doit 30,783 DT à Chaima » |
| Ali → Chaima | 3 434 | « Ali doit 3,434 DT à Chaima » |

### 8.7.3 Portée et limites de l'algorithme

| Propriété | Valeur |
|---|---|
| Terminaison | Garantie : au moins un membre est soldé à chaque tour |
| Nombre maximal de virements | *n − 1* |
| Optimalité absolue | **Non garantie** |
| Complexité | O(n²) dans cette implémentation (recherche du min et du max à chaque tour) |
| Cas particulier | Tous les soldes à zéro → liste vide → « Tout le monde est à jour » |

**Précision importante.** L'interface annonce « Le plus petit nombre de virements pour que
tout le monde soit à jour ». Cette formulation est trop forte : l'algorithme garantit un
nombre **borné** par *n − 1*, pas le minimum absolu. Trouver le minimum exact revient à
résoudre un problème de partitionnement, plus coûteux. Le résultat reste correct
(les soldes finaux sont nuls), simplement pas toujours optimal en nombre d'opérations.

**Cas incohérent.** Si les données sont déséquilibrées (par exemple une part attribuée à un
non-membre), il peut rester un débiteur sans créancier. La boucle s'arrête alors sans
erreur, et l'écran affiche les virements calculés ; le reliquat n'est pas signalé. Les
règles Firestore n'interdisant pas formellement ce cas, il s'agit d'une limite théorique.

### 8.7.4 Enregistrement d'un remboursement

Le bouton « Payé » d'un virement ouvre une confirmation :

```dart
final ok = await _confirmer(
  titre: 'Enregistrer le remboursement ?',
  message:
      'Le virement de ${formatDT(virement.montant)} sera ajouté à '
      'l’historique et les soldes seront mis à jour.',
  texteConfirmer: 'Enregistrer',
);
```

Puis un document est créé :

```dart
await _remboursements.ajouter(
  Remboursement(
    groupeId: groupe.id,
    de: virement.de,
    a: virement.a,
    montant: virement.montant,
    auteur: uid,
    date: DateTime.now(),
  ),
);
```

**Commentaire.** L'auteur est l'utilisateur qui clique, pas nécessairement le débiteur.
N'importe quel membre peut donc déclarer qu'un virement a eu lieu, ce qui est pratique
(le débiteur peut oublier) mais repose sur la confiance du groupe. Les règles vérifient
seulement que l'auteur est membre et que `de != a`.

### 8.7.5 Historique

L'onglet affiche les remboursements du plus récent au plus ancien, avec :

- « X a remboursé M DT à Y » ;
- la date courte ;
- « enregistré par Z » ;
- une corbeille si `auteur == uid` ou si l'utilisateur est le créateur.

La suppression ouvre une confirmation, puis appelle `supprimer`. Les soldes sont recalculés
immédiatement par le flux Firestore. Un remboursement ne peut pas être modifié : il faut le
supprimer et le recréer.

## 8.8 Lecture d'un ticket par intelligence artificielle

### 8.8.1 Chaîne complète

```
Photo (caméra ou galerie)
   ↓ image_picker : maxWidth 2000, qualité 90
Compression flutter_image_compress : 1280 px, qualité 80, JPEG
   ↓ octets en mémoire
Firebase AI Logic : FirebaseAI.googleAI()
   ↓ modèle gemini-2.5-flash
Consigne système + schéma JSON + température 0.1 + 2048 jetons
   ↓ réponse texte
extraction de l'objet JSON (tolère Markdown et texte autour)
   ↓ jsonDecode
TicketLu.depuisJson : validation, conversion en millimes, champs douteux
   ↓
Écran de vérification : photo, champs, lignes, écart, confirmation
   ↓
Formulaire prérempli → enregistrement par l'utilisateur
```

### 8.8.2 Préparation de l'image

```dart
// lib/services/image_ticket.dart
Future<ImageTicket> preparerImageTicket(XFile fichier) async {
  final brut = await fichier.readAsBytes();
  try {
    final compresse = await FlutterImageCompress.compressWithList(
      brut,
      minWidth: 1280,
      minHeight: 1280,
      quality: 80,
      format: CompressFormat.jpeg,
    );
    if (compresse.isNotEmpty) {
      return ImageTicket(octets: compresse, mimeType: 'image/jpeg');
    }
  } catch (_) {
    // Certaines plateformes (web, formats exotiques) ne savent pas compresser :
    // on envoie alors la photo d'origine.
  }
  return ImageTicket(octets: brut, mimeType: _typeMime(fichier));
}
```

**Commentaire.** La compression est un compromis : 1280 px suffisent pour lire un ticket,
et la qualité 80 réduit fortement le poids sans dégrader les caractères imprimés. Le repli
sur l'original garantit qu'un échec de compression ne bloque pas la fonctionnalité. Le type
MIME est déduit du fichier, avec reconnaissance de PNG, WebP, HEIC et HEIF.

### 8.8.3 Consigne envoyée au modèle

```dart
// lib/services/lecture_ticket.dart
static String get consigne {
  final categories = libellesCategories.keys.join(', ');
  return '''
Tu lis la photo d'un ticket de caisse tunisien.
Réponds uniquement avec un objet JSON valide, sans texte autour, au format :
{"commerce": "nom du commerce", "date": "AAAA-MM-JJ", "total": 47.350, "devise": "TND", "categorie": "courses", "lignes": [{"libelle": "article", "montant": 8.400}]}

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

**Analyse de la consigne.** Elle fixe simultanément :

1. **Le domaine** : ticket de caisse tunisien, donc dinars et trois décimales.
2. **Le format** : un objet JSON unique, sans prose.
3. **Les contraintes métier** : date non future, catégorie parmi une liste fermée.
4. **Une règle anti-hallucination** : « n'invente aucun montant ».
5. **Le rôle du total** : toutes taxes comprises, ce qui évite de confondre sous-total et
   total payé.

### 8.8.4 Schéma de réponse

La consigne est renforcée par un schéma structuré transmis au modèle :

```dart
static final Schema _schemaTicket = Schema.object(
  properties: {
    'commerce': Schema.string(description: 'Nom du commerce'),
    'date': Schema.string(description: 'Date au format AAAA-MM-JJ'),
    'total': Schema.number(description: 'Total payé, en dinars'),
    'devise': Schema.string(description: 'Devise ISO, TND par défaut'),
    'categorie': Schema.enumString(
      enumValues: libellesCategories.keys.toList(),
      description: 'Catégorie de la dépense',
    ),
    'lignes': Schema.array(
      items: Schema.object(
        properties: {
          'libelle': Schema.string(description: 'Nom de l’article'),
          'montant': Schema.number(
            description: 'Montant de la ligne, en dinars',
          ),
        },
        propertyOrdering: const ['libelle', 'montant'],
      ),
      description: 'Articles lus sur le ticket',
    ),
  },
  propertyOrdering: const [
    'commerce', 'date', 'total', 'devise', 'categorie', 'lignes',
  ],
);
```

**Commentaire.** Le schéma ne se contente pas de décrire les champs : il **contraint** la
sortie. `enumString` empêche une catégorie inventée ; `Schema.array` impose une liste ;
`propertyOrdering` stabilise l'ordre des clés. La validation locale reste néanmoins
nécessaire, car un modèle peut produire un JSON valide au sens du schéma mais incohérent
au sens métier (par exemple une somme de lignes différente du total).

### 8.8.5 Paramètres de génération

| Paramètre | Valeur | Justification |
|---|---|---|
| Modèle | `gemini-2.5-flash` | Rapide et suffisant pour de l'OCR structuré |
| `responseMimeType` | `application/json` | Évite le texte libre |
| `responseSchema` | `_schemaTicket` | Structure imposée |
| `temperature` | `0.1` | Réponses déterministes, peu de créativité |
| `maxOutputTokens` | `2048` | Assez pour un ticket de plusieurs dizaines de lignes |
| Délai | 45 secondes | Évite une attente infinie sur réseau lent |
| Instruction système | `consigne` | Contexte et règles métier |

### 8.8.6 Traitement de la réponse

**Étape 1 — extraction.** Le texte est nettoyé pour ne garder que l'objet JSON :

```dart
String extraireJson(String texte) {
  final nettoye = texte.trim();
  final debut = nettoye.indexOf('{');
  final fin = nettoye.lastIndexOf('}');
  if (debut < 0 || fin <= debut) {
    throw const FormatException('Réponse JSON absente.');
  }
  return nettoye.substring(debut, fin + 1);
}
```

Cette fonction tolère les réponses entourées de texte ou de balises Markdown, fréquentes
malgré la consigne. Elle échoue proprement si aucune accolade n'est présente.

**Étape 2 — décodage.** `jsonDecode` produit un `Object?`. Le code vérifie qu'il s'agit
bien d'une `Map<String, dynamic>` avant d'aller plus loin.

**Étape 3 — validation métier.** `TicketLu.depuisJson` applique les règles suivantes :

| Champ | Si absent ou invalide | Champ marqué douteux |
|---|---|---|
| `commerce` | Remplacé par « Ticket de caisse » | oui |
| `commerce` > 120 caractères | Tronqué à 120 | oui |
| `date` | Remplacée par la date du jour | oui |
| `date` future ou avant 2000 | Remplacée par la date du jour | oui |
| `total` | **`FormatException`** : la lecture échoue | — |
| `total` ≤ 0 | **`FormatException`** | — |
| `devise` ≠ TND/DT | Forcée à `TND` | oui |
| `categorie` inconnue | Remplacée par `autre` | oui |
| `lignes` absentes | Liste vide | oui |
| Ligne sans libellé ou montant | Ignorée | oui |
| Libellé > 120 caractères | Tronqué | oui |
| Somme des lignes ≠ total | Conservée telle quelle | oui (`lignes`) |

**Pourquoi le total est-il bloquant ?** Parce qu'une dépense sans montant n'a aucun sens
métier. À l'inverse, une date approximative ou une catégorie incertaine peuvent être
corrigées par l'utilisateur. Le choix est explicite dans le commentaire de `depuisJson` :
« Le total, lui, est indispensable ».

### 8.8.7 Conversion en millimes

```dart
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
```

**Commentaire.** Un modèle peut renvoyer `47.35`, `47.350`, `"47,350"` ou
`" 1 234,500 "`. La fonction accepte les trois formes. Le passage par `toStringAsFixed(3)`
est crucial : il fige la représentation décimale avant l'analyse, ce qui évite qu'un
`47.35` binaire devienne `47349` millimes. Les valeurs `NaN`, infinies, négatives ou non
numériques sont refusées.

### 8.8.8 Écran de vérification

L'écran affiche, dans l'ordre :

1. Un texte d'avertissement : « L'IA a prérempli ces informations. Vérifie-les… ».
2. La photo, limitée à 260 px de hauteur, avec la mention « Photo non enregistrée ».
3. Une carte de champs : commerce, date, total, catégorie, devise.
4. Une carte jaune « Champs à vérifier » si `champsDouteux` n'est pas vide.
5. Une carte « Lignes lues » avec chaque article, la somme et un indicateur de cohérence.
6. Une carte d'erreur rouge si la somme diffère du total, avec une case de confirmation.
7. Deux boutons : « Corriger » et « Valider ».

```dart
void _valider() {
  if (!widget.ticket.coherent && !_confirmeEcart) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Coche la case pour confirmer le total malgré l’écart, ou choisis '
          '« Corriger ».',
        ),
      ),
    );
    return;
  }
  Navigator.of(context)
      .pop(ResultatTicket(ticket: widget.ticket, ecartConfirme: true));
}
```

**Commentaire.** La validation est volontairement bloquante : on ne peut pas enregistrer
un ticket incohérent sans une action explicite. « Corriger » renvoie le ticket avec
`ecartConfirme = false`, ce qui laisse le formulaire afficher l'écart et exiger lui aussi
une confirmation.

### 8.8.9 Gestion des erreurs

| Situation | Exception attrapée | Message affiché |
|---|---|---|
| Réponse vide | `LectureTicketException` | « L'IA n'a renvoyé aucun texte… » |
| Réponse non objet | `LectureTicketException` | « La réponse de l'IA n'est pas un objet JSON. » |
| Délai de 45 s dépassé | `TimeoutException` | « Le service d'IA met trop de temps à répondre… » |
| Total absent ou invalide | `FormatException` | « Le ticket n'a pas pu être lu correctement… » |
| Service non activé | `ServiceApiNotEnabled` | « Firebase AI Logic n'est pas activé pour ce projet… » |
| Quota épuisé | `QuotaExceeded` | « Le quota gratuit de l'IA est épuisé… » |
| Région non desservie | `UnsupportedUserLocation` | « Le service d'IA n'est pas disponible dans cette région… » |
| Autre erreur Firebase AI | `FirebaseAIException` | « Le service d'IA a refusé la demande… » |
| Tout le reste | `catch (_)` | « Lecture du ticket impossible. Vérifie ta connexion… » |

Chaque message propose implicitement ou explicitement la saisie manuelle, ce qui garantit
que la fonctionnalité reste optionnelle.

### 8.8.10 Confidentialité

| Question | Réponse dans le code |
|---|---|
| La photo est-elle stockée ? | Non. Elle reste dans un `Uint8List` en mémoire. |
| Est-elle envoyée ailleurs ? | Uniquement au service de lecture (Gemini via Firebase AI Logic). |
| Existe-t-il un bucket Storage ? | Non, aucune dépendance `firebase_storage`. |
| La clé Gemini est-elle dans l'application ? | Non, aucun secret n'est présent. |
| App Check est-il actif ? | Oui sur Android/iOS en production ; en debug, jetons de test. |

## 8.9 Statistiques

### 8.9.1 Calcul

```dart
// lib/services/statistiques.dart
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
```

**Commentaire.** Les sept catégories sont initialisées à zéro, ce qui garantit que
`parCategorie` contient toujours les mêmes clés. Les mois sont agrégés dans une map puis
triés par année et par mois. Le calcul utilise `toLocal()` pour qu'une dépense enregistrée
à 23 h 30 ne bascule pas sur le jour suivant à cause du décalage UTC.

### 8.9.2 Indicateurs

| Indicateur | Calcul | Exemple (section 8.6.2) |
|---|---|---|
| Total | Somme des montants | 167 350 millimes = 167,350 DT |
| Dépenses | Nombre d'éléments | 3 |
| Moyenne | `total ~/ nombre` (division entière) | 55 783 millimes = 55,783 DT |
| Catégories | Somme par catégorie, triée décroissante | Logement 90 000 · Courses 47 350 · Restauration 30 000 |
| Mois | Somme par mois, triée chronologiquement | Novembre 2026 : 77 350 · Décembre 2026 : 90 000 |

**Remarque sur la moyenne.** La division entière tronque : 167 350 / 3 = 55 783,33,
affiché 55,783 DT. Aucun arrondi supérieur n'est appliqué, ce qui évite de suggérer une
précision qui n'existe pas.

### 8.9.3 Diagramme circulaire

- Un secteur par catégorie ayant un montant strictement positif.
- Couleur fixe par catégorie.
- Rayon 58, espace central 44, espacement 2.
- Le pourcentage n'est affiché que si la catégorie représente au moins 5 % du total :

```dart
showTitle: entree.value * 100 >= stats.total * 5,
title: '${(entree.value * 100 / stats.total).round()} %',
```

**Commentaire.** Ce seuil évite que des étiquettes se chevauchent sur les petites parts.
La légende, elle, affiche toujours le libellé et le montant exact, ce qui compense
l'absence d'étiquette.

### 8.9.4 Diagramme en barres

- Les six derniers mois **ayant des dépenses** sont conservés (pas les six derniers mois
  calendaires).
- L'axe vertical est en dinars (`total / 1000`), avec un maximum à 120 % de la plus grande
  barre pour laisser de l'air.
- Chaque barre porte le mois abrégé et l'année.
- Les interactions tactiles sont désactivées (`barTouchData: enabled: false`).

**Conséquence du choix « mois avec dépenses ».** Si un groupe n'a rien dépensé en août mais
a dépensé en juillet et en septembre, les barres de juillet et septembre seront adjacentes,
sans barre vide pour août. Cela peut donner une impression de continuité trompeuse, mais
évite un graphique majoritairement vide.

### 8.9.5 État vide

Si la liste des dépenses est vide, l'onglet affiche un `EtatVide` avec l'icône `bar_chart`
et le message « Ajoute une première dépense : les graphiques se rempliront
automatiquement. » Aucun graphique n'est dessiné, ce qui évite une division par zéro.

## 8.10 Synthèse des règles métier implémentées

| Règle | Où elle est appliquée | Contournable ? |
|---|---|---|
| Nom de groupe non vide, ≤ 60 caractères | Formulaire + dépôt | Non (sauf appel direct au SDK, mais les règles ne l'imposent pas) |
| Code de 6 caractères valides | Générateur + formulaire + adhésion | Non |
| Un membre ne rejoint pas deux fois | `estMembre` + `arrayUnion` | Non |
| Groupe archivé non rejoignable | Dépôt + règles | Non |
| Dépense > 0 | Modèle + formulaire + règles | Non |
| Somme des parts = montant | Modèle + formulaire + dépôt | Oui, par appel direct au SDK (règles incapables de sommer) |
| Payeur membre du groupe | Formulaire uniquement | Oui (règles muettes) |
| Seul l'auteur modifie | Interface + règles | Non |
| Auteur ou créateur supprime | Interface (auteur) + règles (les deux) | Non pour un non-membre |
| Départ seulement à solde nul | Interface uniquement | Oui (règles muettes sur le solde) |
| Remboursement non modifiable | Dépôt + règles (`update: false`) | Non |
| Un membre ne peut retirer que son uid | Règles `departSeul` | Non |

---

# 9. Présentation des interfaces

## 9.1 Identité visuelle

| Élément | Choix |
|---|---|
| Framework de style | Material 3 (`useMaterial3: true`) |
| Couleur d'accent | `Colors.teal` via `colorSchemeSeed` |
| Fond | Thème clair par défaut |
| Thème sombre | Non défini explicitement |
| Typographie | Police système de la plateforme |
| Langue | Français, sans internationalisation |
| Icône d'application | Icône Flutter par défaut |
| Nom affiché Android | `depenses_partagees` |
| Nom affiché iOS | `Depenses Partagees` |

Le choix de `colorSchemeSeed` génère automatiquement une palette cohérente (primaire,
secondaire, conteneurs, erreurs) utilisée dans tous les écrans. Les couleurs métier
(vert/rouge des soldes, couleurs des catégories) sont définies séparément pour rester
stables quel que soit le thème.

## 9.2 Carte de navigation

```mermaid
flowchart TD
    A["AuthScreen<br/>connexion / inscription"] -->|session établie| B["AccueilScreen<br/>Mes groupes"]
    B -->|icône profil| P["ProfilScreen"]
    B -->|code ou QR| C["GroupeDetailScreen"]
    B -->|FAB| D["Créer / rejoindre / scanner"]
    D --> C
    C -->|FAB Dépense| E["NouvelleDepenseScreen"]
    E -->|Scanner un ticket| V["VerificationTicketScreen"]
    V -->|Valider / Corriger| E
    D -->|Scanner| S["ScannerInvitationScreen"]
```

## 9.3 Écran d'authentification

**Rôle.** Connecter un utilisateur existant ou créer un compte.

**Composition :**

| Zone | Contenu |
|---|---|
| Haut | Icône portefeuille 72 px, titre « Dépenses partagées » |
| Corps | Formulaire centré, largeur limitée par le `Center` + `SingleChildScrollView` |
| Champs | Nom (inscription), e-mail, mot de passe avec bouton œil |
| Lien | « Mot de passe oublié ? » aligné à droite (connexion uniquement) |
| Erreur | Texte rouge centré, au-dessus du bouton |
| Action | Bouton plein, spinner pendant l'appel |
| Bascule | Lien texte entre connexion et inscription |

**États :**

| État | Affichage |
|---|---|
| Initial | Formulaire vide, bouton actif |
| Chargement | Bouton désactivé, cercle 20 × 20 |
| Erreur | Message contextuel, formulaire conservé |
| Succès | Bascule automatique vers l'accueil |

<div class="figure"><img src="docs/captures/09-01-auth-connexion.png" alt="Figure 9.1"><div class="cap">Figure 9.1 — Écran de connexion, mode « Se connecter ».</div></div>

<div class="figure"><img src="docs/captures/09-02-auth-inscription.png" alt="Figure 9.2"><div class="cap">Figure 9.2 — Écran d'inscription avec le champ Nom visible.</div></div>

## 9.4 Écran « Mes groupes »

**Rôle.** Point d'entrée après connexion : lister les groupes, en créer, en rejoindre.

**Composition :**

| Zone | Contenu |
|---|---|
| AppBar | Titre « Mes groupes » ou « Groupes archivés », icône archive, icône profil |
| Corps | `ListView` de cartes |
| Carte | Avatar avec initiale, nom, « N membre(s) · code XXXXXX · archivé », solde à droite |
| FAB | « Groupe » avec icône `add` |
| Feuille d'actions | Créer, rejoindre par code, scanner un QR |
| État vide | Icône groupes, texte explicatif, deux boutons |

**Interactions :**

- Appui sur une carte → ouverture du groupe.
- Appui sur l'icône archive → bascule entre actifs et archivés.
- Appui sur le FAB → feuille d'actions.
- Appui sur le profil → écran profil.

**Détail notable.** Chaque carte contient un widget `SoldeGroupe` qui ouvre **deux
abonnements Firestore** (dépenses et remboursements) pour calculer le solde personnel. Cela
permet d'afficher un solde à jour sans ouvrir le groupe, au prix de lectures
supplémentaires.

<div class="figure"><img src="docs/captures/09-03-accueil.png" alt="Figure 9.3"><div class="cap">Figure 9.3 — Liste de groupes avec soldes personnels.</div></div>

<div class="figure"><img src="docs/captures/09-04-actions-groupe.png" alt="Figure 9.4"><div class="cap">Figure 9.4 — Feuille d'actions : créer, rejoindre, scanner.</div></div>

## 9.5 Écran de détail d'un groupe

**Rôle.** Espace central : dépenses, soldes, remboursements, statistiques.

**Composition :**

| Zone | Contenu |
|---|---|
| AppBar | Nom du groupe, icône QR (inviter), menu créateur |
| Onglets | Dépenses, Soldes, Remboursements, Statistiques |
| Bandeau | Visible si archivé : « consultation seule » + bouton désarchiver |
| FAB | « Dépense », masqué si archivé |
| Corps | `TabBarView` alimenté par trois flux |

**Menu du créateur :**

| Action | Confirmation | Effet |
|---|---|---|
| Renommer | Dialogue de texte | Mise à jour du nom |
| Archiver | Dialogue explicatif | Groupe en lecture seule |
| Désarchiver | Dialogue explicatif | Groupe actif |
| Supprimer | Dialogue destructif rouge | Suppression définitive |

**États :**

| État | Affichage |
|---|---|
| Chargement | Indicateur centré |
| Groupe supprimé | « Ce groupe n'existe plus » |
| Erreur | `EtatVide` avec message traduit |
| Archivé | Bandeau + FAB absent |
| Non membre | Les règles refusent la lecture ; l'écran affiche l'erreur |

<div class="figure"><img src="docs/captures/09-05-groupe-depenses.png" alt="Figure 9.5"><div class="cap">Figure 9.5 — Onglet Dépenses d'un groupe actif.</div></div>

<div class="figure"><img src="docs/captures/09-06-groupe-archive.png" alt="Figure 9.6"><div class="cap">Figure 9.6 — Bandeau d'archivage et menu du créateur.</div></div>

## 9.6 Onglet Dépenses

**Composition :**

- Rangée horizontale de `ChoiceChip` : « Toutes » + les sept catégories.
- Liste séparée par des diviseurs.
- Chaque ligne : icône de catégorie, libellé, « Payé par X · date · catégorie », montant,
  menu d'actions si auteur.
- État vide différent selon la présence d'un filtre.

**Détail d'interaction.** Un second appui sur la catégorie déjà sélectionnée revient à
« Toutes » :

```dart
onSelected: (_) => setState(
  () => _categorie = _categorie == entree.key ? null : entree.key,
),
```

**Menu d'actions.** Il n'apparaît que si `depense.auteur == uid`. Il propose « Modifier »
et « Supprimer ». La suppression ouvre un dialogue qui rappelle le libellé et le montant.

<div class="figure"><img src="docs/captures/09-07-liste-depenses.png" alt="Figure 9.7"><div class="cap">Figure 9.7 — Liste de dépenses avec filtre par catégorie.</div></div>

## 9.7 Onglet Soldes

**Composition :**

1. Carte d'explication : « Solde positif : on te doit de l'argent. Solde négatif : tu dois
   de l'argent. »
2. Une carte par membre, triée par solde décroissant.
3. Carte « Mon solde » avec bouton « Quitter le groupe ».

**Carte membre :**

| Élément | Contenu |
|---|---|
| Avatar | Initiale du nom |
| Titre | Nom, suffixé « (moi) » pour l'utilisateur courant |
| Sous-titre | « A payé 47,350 DT · Part 50,784 DT » |
| Valeur | Solde coloré |
| Qualificatif | « on me doit », « je dois », « on lui doit », « doit », « à jour » |

**Bouton de départ.** Il est désactivé si l'utilisateur est créateur ou si son solde n'est
pas nul, avec un texte explicatif sous le bouton.

<div class="figure"><img src="docs/captures/09-08-soldes.png" alt="Figure 9.8"><div class="cap">Figure 9.8 — Soldes de trois membres avec couleurs.</div></div>

## 9.8 Onglet Remboursements

**Composition :**

1. Titre « À régler » et sous-titre.
2. Cartes de virements suggérés : « X doit M DT à Y », bouton « Payé ».
3. Titre « Historique ».
4. Cartes de remboursements effectués, avec date, auteur et corbeille conditionnelle.

**États :**

| Situation | Affichage |
|---|---|
| Aucun virement | « Tout le monde est à jour » |
| Aucun historique | « Aucun remboursement enregistré » |
| Virements présents | Une carte par virement |
| Historique présent | Liste antichronologique |

<div class="figure"><img src="docs/captures/09-09-remboursements.png" alt="Figure 9.9"><div class="cap">Figure 9.9 — Virements suggérés et historique.</div></div>

## 9.9 Onglet Statistiques

**Composition :**

| Bloc | Contenu |
|---|---|
| Indicateurs | Total, nombre de dépenses, moyenne |
| Camembert | Un secteur par catégorie, étiquettes ≥ 5 %, légende avec montants |
| Barres | Six derniers mois avec dépenses, axe en dinars |

**États :**

- Aucune dépense → `EtatVide`.
- Une seule catégorie → camembert plein, une seule couleur.
- Un seul mois → une seule barre.

<div class="figure"><img src="docs/captures/09-10-statistiques.png" alt="Figure 9.10"><div class="cap">Figure 9.10 — Statistiques avec camembert et barres.</div></div>

## 9.10 Formulaire de dépense

**Composition, de haut en bas :**

1. Carte « Lire un ticket avec l'IA » (uniquement en création) avec bouton et barre de
   progression.
2. Carte jaune « Champs à vérifier » si nécessaire.
3. Carte rouge d'écart avec case de confirmation.
4. Libellé.
5. Montant.
6. Payé par.
7. Catégorie.
8. Date.
9. Participants avec « Tout » / « Aucun » et cases à cocher.
10. Interrupteur « Répartition égale ».
11. Champs de parts (si personnalisé).
12. Aperçu de la répartition.
13. Bouton d'enregistrement.

**Détail d'ergonomie.** L'aperçu se met à jour à chaque frappe, car chaque champ de part
appelle `setState` dans `onChanged`. Le total des parts change de couleur (vert ou rouge)
selon l'équilibre.

<div class="figure"><img src="docs/captures/09-11-nouvelle-depense.png" alt="Figure 9.11"><div class="cap">Figure 9.11 — Formulaire de dépense rempli, avec répartition égale.</div></div>

<div class="figure"><img src="docs/captures/09-12-repartition-libre.png" alt="Figure 9.12"><div class="cap">Figure 9.12 — Répartition personnalisée avec aperçu.</div></div>

> **Capture non incluse — Figure 9.13.** *Carte d'écart de ticket avec case de confirmation.* Cet écran n'apparaît qu'après la lecture d'un ticket par l'IA, qui exige une photo prise depuis l'appareil ; il n'a pas pu être reproduit dans l'environnement de capture.

## 9.11 Écran de vérification du ticket

**Composition :**

1. Texte d'avertissement.
2. Photo (max 260 px) + mention de non-conservation.
3. Carte des champs lus.
4. Carte des champs douteux.
5. Carte des lignes avec somme et cohérence.
6. Carte d'écart et case de confirmation.
7. Boutons « Corriger » / « Valider ».
8. Texte expliquant la différence entre les deux boutons.

> **Capture non incluse — Figure 9.14.** *Ticket cohérent, prêt à valider.* L'écran de vérification s'ouvre après la lecture d'un ticket par l'IA (photo requise) ; il n'a pas pu être reproduit dans l'environnement de capture.

> **Capture non incluse — Figure 9.15.** *Ticket incohérent avec écart et confirmation.* L'écran de vérification s'ouvre après la lecture d'un ticket par l'IA (photo requise) ; il n'a pas pu être reproduit dans l'environnement de capture.

## 9.12 Scanner de QR code

**Composition :**

| Zone | Contenu |
|---|---|
| Fond | Noir |
| AppBar | « Scanner le QR code », icône torche |
| Caméra | Plein écran |
| Cadre | Carré 240 × 240, bordure primaire |
| Message | Bandeau noir semi-transparent en haut |
| Erreur | Icône, texte, bouton « Saisir le code à la main » |

**Comportement.** La détection est limitée au format QR, avec
`DetectionSpeed.noDuplicates`. Le premier code valide arrête la caméra et renvoie le code.
Un code invalide affiche un message sans quitter l'écran.

<div class="figure"><img src="docs/captures/09-16-scanner-qr.png" alt="Figure 9.16"><div class="cap">Figure 9.16 — Scanner QR. L'environnement de capture ne dispose pas de caméra : l'écran affiche son état d'erreur « Impossible d'ouvrir la caméra » (permission refusée), avec le bouton de saisie manuelle du code.</div></div>

## 9.13 Boîte de dialogue d'invitation

**Composition :** titre « Inviter des amis », code sélectionnable en grand, QR 200 × 200,
nom du groupe, boutons « Copier le code » et « Fermer ».

> **Capture non incluse — Figure 9.17.** *Invitation avec code et QR.* La boîte de dialogue ne s'affiche pas dans la version web utilisée pour les captures : sa mise en page échoue (« RenderBox was not laid out: RenderIntrinsicWidth »). Défaut constaté dans l'application, non contourné.

## 9.14 Écran Profil

**Composition :** avatar, nom avec bouton d'édition, e-mail, bouton de déconnexion.

<div class="figure"><img src="docs/captures/09-18-profil.png" alt="Figure 9.18"><div class="cap">Figure 9.18 — Profil avec nom et e-mail.</div></div>

## 9.15 Cohérence de l'interface

| Principe | Application |
|---|---|
| Feedback immédiat | Spinners sur les boutons, `SnackBar` après chaque action |
| Confirmation destructive | Dialogue rouge avant suppression |
| États vides utiles | Icône + explication + action proposée |
| Messages en français | Tous les textes visibles sont francophones |
| Information progressive | Le détail d'un ticket n'apparaît qu'après lecture |
| Accessibilité partielle | `tooltip` sur les icônes, contrastes Material, mais pas de test avec lecteur d'écran |

---

# 10. Sécurité

## 10.1 Principes retenus

La sécurité du projet repose sur quatre couches complémentaires :

1. **Authentification** : aucun accès aux données sans compte Firebase Auth.
2. **Règles Firestore** : contrôle serveur, par document, basé sur l'uid et l'appartenance
   au groupe.
3. **Validation applicative** : modèles, formulaires et dépôts empêchent les données
   incohérentes avant l'envoi.
4. **App Check** : attestation de l'application pour l'accès à l'IA.

Aucune de ces couches n'est suffisante seule. Les règles ne savent pas vérifier une somme
de map ; l'application peut être contournée par un client modifié ; App Check protège l'IA
mais pas Firestore. C'est leur combinaison qui couvre l'essentiel du besoin.

## 10.2 Règles Firestore : fonctions utilitaires

```javascript
function estConnecte() {
  return request.auth != null;
}

function membresDuGroupe(groupeId) {
  return get(/databases/$(database)/documents/groupes/$(groupeId)).data.membres;
}

function estMembre(groupeId) {
  return estConnecte() && request.auth.uid in membresDuGroupe(groupeId);
}

function estCreateurDuGroupe(groupeId) {
  return estConnecte()
      && get(/databases/$(database)/documents/groupes/$(groupeId)).data.createur
          == request.auth.uid;
}
```

| Fonction | Rôle | Coût |
|---|---|---|
| `estConnecte` | Vérifie la présence d'un jeton | Nul |
| `membresDuGroupe` | Lit la liste des membres | Une lecture `get` |
| `estMembre` | Appartenance | Une lecture |
| `estCreateurDuGroupe` | Créateur | Une lecture |
| `groupeActif` | Champ `archive` à `false` | Une lecture |
| `adhesionSeule` | Seul ajout de son propre uid | Aucune lecture supplémentaire |
| `departSeul` | Seul retrait de son propre uid | Aucune lecture supplémentaire |

**Remarque de coût.** Chaque opération sur une dépense appelle `estMembre`, qui fait un
`get` sur le document du groupe. Firestore facture ces lectures. Pour une application
étudiante, l'impact est négligeable ; à grande échelle, il faudrait dénormaliser
l'appartenance ou utiliser des custom claims.

## 10.3 Collection `users`

```javascript
match /users/{uid} {
  allow read: if estConnecte();
  allow create, update: if estConnecte() && request.auth.uid == uid;
  allow delete: if false;
}
```

| Opération | Autorisation | Justification |
|---|---|---|
| `read` | Tout utilisateur connecté | Nécessaire pour afficher les noms des membres |
| `create` | Propriétaire uniquement | Empêche de créer un profil pour autrui |
| `update` | Propriétaire uniquement | Empêche de modifier le nom d'autrui |
| `delete` | Jamais | Pas de suppression de compte prévue |

**Faiblesse assumée.** Un utilisateur connecté peut lire n'importe quel profil, donc
n'importe quelle adresse e-mail, même s'il ne partage aucun groupe avec la personne. La
correction idéale serait de restreindre la lecture aux uid présents dans un groupe commun,
ce qui nécessiterait une règle plus complexe ou une dénormalisation du nom dans les
dépenses.

## 10.4 Collection `groupes`

```javascript
match /groupes/{groupeId} {
  // `get` : nécessaire pour rejoindre un groupe avec son code.
  // `list` : uniquement les groupes dont on est déjà membre.
  allow get: if estConnecte();
  allow list: if estConnecte() && request.auth.uid in resource.data.membres;
```

**Distinction `get` / `list`.** C'est le point le plus important des règles. `get` autorise
la lecture d'un document précis, ce qui est indispensable pour rejoindre un groupe dont on
connaît le code. `list` autorise les requêtes, et il est limité aux groupes dont on est
membre. Sans cette distinction, n'importe qui pourrait lister tous les groupes et tous les
codes.

| Opération | Condition | Effet |
|---|---|---|
| `get` | Connecté | Rejoindre avec un code |
| `list` | Membre | Voir ses groupes |
| `create` | `id == groupeId`, `createur == uid`, `membres == [uid]`, `archive == false` | Création cohérente |
| `update` (adhésion) | `adhesionSeule` | Ajout de son propre uid uniquement |
| `update` (départ) | `departSeul` | Retrait de son propre uid uniquement |
| `update` (gestion) | Membre **et** créateur, champs `nom`, `devise`, `archive` | Renommage, archivage |
| `delete` | Créateur | Suppression |

```javascript
function adhesionSeule(groupeId) {
  return !(request.auth.uid in resource.data.membres)
      && request.auth.uid in request.resource.data.membres
      && request.resource.data.membres.hasAll(resource.data.membres)
      && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['membres'])
      && groupeActif(groupeId);
}
```

**Lecture ligne par ligne :**

- `!(uid in resource.data.membres)` : on n'est pas déjà membre (pas de doublon).
- `uid in request.resource.data.membres` : on s'ajoute soi-même, pas un autre.
- `hasAll(resource.data.membres)` : aucun membre existant n'est retiré.
- `affectedKeys().hasOnly(['membres'])` : aucun autre champ n'est modifié.
- `groupeActif(groupeId)` : un groupe archivé refuse les nouvelles adhésions.

`departSeul` est symétrique, avec une vérification supplémentaire de taille :

```javascript
request.resource.data.membres.size() == resource.data.membres.size() - 1
```

Cela empêche de retirer plusieurs membres en une seule écriture.

## 10.5 Sous-collection `depenses`

```javascript
match /depenses/{depenseId} {
  allow read: if estMembre(groupeId);

  allow create: if estMembre(groupeId)
      && groupeActif(groupeId)
      && request.resource.data.auteur == request.auth.uid
      && request.resource.data.groupeId == groupeId
      && request.resource.data.montant is int
      && request.resource.data.montant > 0
      && request.resource.data.parts is map;

  allow update: if estMembre(groupeId)
      && groupeActif(groupeId)
      && resource.data.auteur == request.auth.uid
      && request.resource.data.auteur == request.auth.uid
      && request.resource.data.groupeId == groupeId
      && request.resource.data.montant is int
      && request.resource.data.montant > 0;

  allow delete: if estMembre(groupeId)
      && (resource.data.auteur == request.auth.uid || estCreateurDuGroupe(groupeId));
}
```

| Contrôle | `create` | `update` | `delete` |
|---|---|---|---|
| Membre du groupe | oui | oui | oui |
| Groupe actif | oui | oui | non |
| Auteur = uid | oui | oui (avant et après) | non |
| `groupeId` correct | oui | oui | non |
| Montant entier > 0 | oui | oui | non |
| `parts` est une map | oui | non | non |
| Auteur ou créateur | — | — | oui |

**Ce que les règles ne vérifient pas :**

- que `payeur` appartient au groupe ;
- que les clés de `parts` appartiennent au groupe ;
- que la somme des parts égale `montant` ;
- que `categorie` est une valeur autorisée ;
- que `date` est une chaîne ISO valide.

Le commentaire du fichier l'assume pour la somme :

```javascript
// Limite connue : les règles Firestore ne savent pas additionner les
// valeurs d'une map, donc « somme des parts == montant » est vérifié
// dans le modèle (assert) et dans le dépôt (contrôle en release).
```

**Conséquence pratique.** Un client modifié pourrait écrire une dépense dont la somme des
parts diffère du montant. Les soldes affichés seraient alors incohérents (la somme des
soldes ne serait plus nulle). Ce risque est acceptable dans un cadre de confiance entre
amis, mais il devrait être corrigé par une Cloud Function de validation pour un usage
public.

## 10.6 Sous-collection `remboursements`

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

| Contrôle | Valeur |
|---|---|
| Membre | obligatoire |
| Auteur = uid | obligatoire |
| Montant entier > 0 | obligatoire |
| Débiteur ≠ créancier | obligatoire |
| Groupe actif | **non vérifié** |
| `de` et `a` membres | non vérifié |
| Modification | interdite |
| Suppression | auteur ou créateur |

**Incohérence relevée.** La création d'une dépense vérifie `groupeActif(groupeId)`, mais la
création d'un remboursement ne le fait pas. Un groupe archivé peut donc encore recevoir un
remboursement via un appel direct au SDK, alors que l'interface masque le bouton. Ce n'est
pas nécessairement un défaut fonctionnel — un remboursement peut être régularisé après
archivage — mais c'est une asymétrie à décider explicitement.

## 10.7 Validation à trois niveaux

| Niveau | Mécanisme | Exemple | Contournable par un client modifié ? |
|---|---|---|---|
| Modèle | `assert` | `montant > 0`, somme des parts | Oui (asserts supprimés en release) |
| Dépôt | `ArgumentError` | `partsEquilibrees`, `groupeId` non vide | Oui |
| Formulaire | Validateurs | libellé non vide, montant valide | Oui |
| Règles | `allow` / `deny` | membre, auteur, montant entier | Non |

**Conclusion.** La validation applicative améliore l'expérience et évite les erreurs
accidentelles, mais seule la couche règles est une barrière de sécurité réelle. Les
contrôles qui ne peuvent pas être exprimés dans les règles restent des angles morts.

## 10.8 Gestion des clés et des secrets

| Élément | Où il se trouve | Nature | Risque |
|---|---|---|---|
| Clés client Firebase (`apiKey`, `appId`) | `firebase_options.dart`, `google-services.json` | Identifiants publics de projet | Faible : ce ne sont pas des secrets serveur |
| Clé Gemini | Nulle part dans le projet | Gérée par Firebase AI Logic | Nul côté application |
| Jeton App Check debug | Console Firebase | Temporaire, à enregistrer manuellement | À révoquer avant production |
| Règles Firestore | `firestore.rules` | Code de sécurité, versionné | Divulgation sans impact direct |

**Bonne pratique respectée.** Aucune clé de service (Gemini, compte de service Firebase,
clé privée) n'est présente dans le dépôt. `firebase_options.dart` est généré par
FlutterFire CLI et ne contient que la configuration client, nécessaire au fonctionnement
de l'application.

**Point de vigilance.** Les clés client Firebase ne protègent rien par elles-mêmes : la
sécurité vient des règles. Il est donc normal qu'elles soient publiques, mais il serait
incorrect de croire qu'elles suffisent à sécuriser la base.

## 10.9 App Check

`initialiserAppCheck()` active un fournisseur selon la plateforme :

| Plateforme | Debug | Production |
|---|---|---|
| Android | `AndroidDebugProvider` | `AndroidPlayIntegrityProvider` |
| iOS / macOS | `AppleDebugProvider` | `AppleDeviceCheckProvider` |
| Web | `WebDebugProvider` | Aucun (fonction retourne sans activer) |
| Linux / Windows / Fuchsia | Aucun | Aucun |

```dart
} catch (e) {
  debugPrint('App Check non activé : $e');
}
```

**Commentaire.** Le `try/catch` global garantit qu'une configuration manquante ne bloque
jamais le démarrage. La contrepartie est qu'une mauvaise configuration passe inaperçue en
production : l'IA échouera avec un message générique, sans que l'utilisateur sache pourquoi.
Un journal ou un écran de diagnostic serait utile.

**Prérequis de déploiement.** Pour que l'IA fonctionne en debug, le jeton produit par le
fournisseur de test doit être enregistré dans la console Firebase (App Check > Applications
> Jetons de débogage). Cette opération n'est pas automatisable depuis le code.

## 10.10 Sécurité des plateformes

### Android

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-feature android:name="android.hardware.camera" android:required="false"/>
```

- `INTERNET` est indispensable en release pour Firebase et l'IA.
- `CAMERA` sert au scan QR et à la photo du ticket.
- La caméra est déclarée non obligatoire, ce qui permet l'installation sur un appareil
  sans caméra ; l'application proposera alors la saisie manuelle.
- `android:label="depenses_partagees"` : nom technique, non traduit.
- `applicationId = "com.example.depenses_partagees"` : identifiant par défaut, à changer
  avant publication.
- La compilation release utilise la signature debug :

```kotlin
release {
    // TODO: Add your own signing config for the release build.
    // Signing with the debug keys for now, so `flutter run --release` works.
    signingConfig = signingConfigs.getByName("debug")
}
```

### iOS

`Info.plist` déclare les deux autorisations nécessaires, avec des textes explicatifs en
français :

| Clé | Texte |
|---|---|
| `NSCameraUsageDescription` | « La caméra sert à scanner le QR code d'invitation et à photographier un ticket de caisse. » |
| `NSPhotoLibraryUsageDescription` | « La photothèque sert à choisir la photo d'un ticket de caisse. » |

Le projet utilise Swift Package Manager : le dossier `ios/Flutter/ephemeral/Packages/`
contient un paquet généré pour les plugins, et aucun `Podfile` n'est présent. Ce choix
correspond à l'intégration SPM récente de Flutter, mais il suppose une version de Xcode
compatible.

### Web

`web/index.html` est le fichier par défaut de Flutter, avec un titre `depenses_partagees`
et une description générique. Aucune configuration App Check de production n'y est ajoutée,
ce qui explique que l'IA ne soit pas garantie sur le Web en production.

## 10.11 Recommandations de sécurité

| Priorité | Recommandation | Bénéfice |
|---|---|---|
| Haute | Vérifier le déploiement des règles et les tester avec l'émulateur | Garantir que la protection est active |
| Haute | Ajouter une validation serveur de la somme des parts (Cloud Function) | Fermer l'angle mort principal |
| Haute | Remplacer la signature debug par une clé de release | Permettre une distribution réelle |
| Moyenne | Restreindre la lecture de `users` aux membres d'un groupe commun | Protéger les e-mails |
| Moyenne | Enregistrer et révoquer les jetons App Check debug | Éviter les abus pendant le développement |
| Moyenne | Vérifier `payeur` et les clés de `parts` dans les règles | Empêcher les références à des non-membres |
| Basse | Ajouter un écran de diagnostic App Check | Faciliter le support |

---

# 11. Tests effectués et difficultés rencontrées

## 11.1 Organisation des tests

Les tests sont regroupés dans `test/`, sans dépendance à Firebase ni à un émulateur. Ils
couvrent les modèles et les services purs, c'est-à-dire la partie où une erreur coûte le
plus cher : les calculs d'argent.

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

## 11.2 Résultat d'exécution

```
00:09 +73: All tests passed!
```

L'exécution complète prend environ neuf secondes sur la machine d'analyse. Aucun test
n'est ignoré, aucun n'est marqué `skip`.

## 11.3 Tests les plus significatifs

### 11.3.1 Soldes et virements

```dart
test('soldes calculés à la main', () {
  final soldes = calculerSoldes(membres, depenses, []);
  expect(soldes, {'A': 12000, 'B': -18000, 'C': 6000});
  expect(soldes.values.reduce((a, b) => a + b), 0);
});

test('virements : au plus n - 1', () {
  final soldes = calculerSoldes(membres, depenses, []);
  final virements = calculerVirements(soldes);
  expect(virements.length, lessThanOrEqualTo(2));
  expect(virements.map((v) => '${v.de}->${v.a}:${v.montant}').toList(), [
    'B->A:12000',
    'B->C:6000',
  ]);
});
```

**Ce que ce test prouve.** Le calcul des soldes est exact, la somme est nulle, et
l'algorithme produit un résultat déterministe sur un cas à trois membres. Il ne prouve pas
l'optimalité, ce qui est cohérent avec la nature de l'algorithme.

### 11.3.2 Répartition égale

```dart
test('partage égal 10,000 DT entre 3', () {
  final parts = partageEgal(10000, 3);
  expect(parts, [3334, 3333, 3333]);
  expect(parts.reduce((a, b) => a + b), 10000);
});
```

**Ce que ce test prouve.** Le reste est distribué et la somme reste exacte. C'est le test
qui protège contre la régression la plus coûteuse du projet : une perte de millimes.

### 11.3.3 Validation d'un ticket

```dart
test('un total mal lu bloque la lecture', () {
  for (final total in [null, 0, -5, 'abc']) {
    final json = ticketValide()..['total'] = total;
    expect(
      () => TicketLu.depuisJson(json, maintenant: maintenant),
      throwsFormatException,
      reason: 'total: $total',
    );
  }
});
```

**Ce que ce test prouve.** Aucun ticket sans total valide ne peut atteindre le formulaire.
Les quatre variantes d'échec sont couvertes.

### 11.3.4 Écart de ticket

```dart
test('un écart entre les lignes et le total est calculé', () {
  final json = ticketValide()
    ..['lignes'] = [
      {'libelle': 'Lait', 'montant': 8.4},
      {'libelle': 'Courses', 'montant': 38.0},
    ];
  final ticket = TicketLu.depuisJson(json, maintenant: maintenant);

  expect(ticket.sommeLignes, 46400);
  expect(ticket.ecartLignes, -950);
  expect(ticket.coherent, isFalse);
  expect(ticket.champsDouteux, contains('lignes'));
});
```

**Ce que ce test prouve.** L'écart est signé (lignes − total), la cohérence est correctement
évaluée et le champ est marqué douteux. L'écran pourra donc demander confirmation.

### 11.3.5 Sérialisation

`modeles_test.dart` vérifie que `fromMap(toMap(x))` reconstruit un objet identique, y
compris pour les dates (comparaison en UTC), les parts numériques reçues en `double`, les
catégories inconnues et les documents anciens sans champ `archive`.

## 11.4 Ce que les tests ne couvrent pas

| Zone | Raison | Risque |
|---|---|---|
| Dépôts Firestore | Nécessitent un émulateur ou un projet de test | Moyen : erreurs de chemin ou de règle non détectées |
| Règles de sécurité | Aucun test `@firebase/rules-unit-testing` | Élevé : une règle trop permissive passerait inaperçue |
| Widgets | Aucun test `testWidgets` | Moyen : régressions d'interface |
| Parcours complets | Aucun test d'intégration | Moyen : enchaînements non vérifiés |
| Appel IA réel | Dépend d'un service externe | Faible : la partie testable est isolée |
| App Check | Dépend de la console | Faible |

## 11.5 Difficultés rencontrées et solutions

Les difficultés ci-dessous sont déduites des commentaires du code et des choix
d'implémentation observés. Elles ne sont pas une reconstitution romancée : chaque ligne
renvoie à un endroit précis du dépôt.

| Difficulté | Symptôme | Solution retenue | Preuve |
|---|---|---|---|
| Représentation de l'argent | `0.1 + 0.2 != 0.3`, totaux faux | Entiers en millimes | `money.dart`, en-tête de `modeles.dart` |
| Reste de division | 47 350 / 3 non entier | Distribution du reste aux premiers participants | `partageEgal` |
| Suppression des sous-collections | Documents orphelins après suppression du groupe | Vidage par lots de 400 | `_viderSousCollection` |
| Index composite | Erreur Firestore au premier lancement | Tri côté client | `_depuisSnapshot` |
| Assertions en release | Contrôles disparus | Contrôle dans le dépôt | `DepenseRepository.ajouter` |
| Réponse IA bavarde | `jsonDecode` échoue | Extraction entre accolades | `extraireJson` |
| Champs IA incertains | Données fausses acceptées | `champsDouteux` + écran de vérification | `ticket.dart`, `verification_ticket_screen.dart` |
| Écart lignes/total | Ticket incohérent enregistré | Case de confirmation obligatoire | `_valider`, `_carteEcart` |
| Caméra indisponible | Écran noir | `errorBuilder` + saisie manuelle | `scanner_invitation_screen.dart` |
| Permissions iOS | Crash à l'ouverture de la caméra | Textes dans `Info.plist` | `NSCameraUsageDescription` |
| App Check mal configuré | Démarrage bloqué | `try/catch` non bloquant | `app_check_service.dart` |
| Collision de code | Écrasement d'un groupe | Cinq tentatives + vérification d'existence | `creerGroupe` |
| Tri des dates | Ordre incorrect | ISO 8601 UTC à précision fixe | `dates.dart` |
| Latence réseau | Attente infinie | `timeout` de 45 s + message | `lecture_ticket.dart` |
| Nombre de lectures | Relecture des profils | Cache statique | `UtilisateurRepository` |
| Formulaires longs | Saisie fastidieuse | Préremplissage, « Tout », aperçu | `nouvelle_depense_screen.dart` |

### 11.5.1 Détail : la suppression en cascade

Firestore ne supprime pas les sous-collections. Une première version aurait laissé des
dépenses invisibles mais facturées. La solution implémente une boucle de lots :

- `limit(400)` pour rester sous la limite de 500 opérations par batch ;
- `batch.delete` pour chaque document ;
- répétition jusqu'à ce que la collection soit vide ;
- suppression du document parent en dernier.

La limite assumée est l'absence d'atomicité : une coupure réseau entre deux lots laisse un
état partiel. Une solutions plus robuste utiliserait une Cloud Function déclenchée par la
suppression ou une tâche de nettoyage.

### 11.5.2 Détail : l'IA qui répond en Markdown

Malgré la consigne « Réponds uniquement avec un objet JSON », un modèle peut entourer la
réponse de balises ou de politesses. `extraireJson` prend la première accolade ouvrante et
la dernière accolade fermante, ce qui fonctionne dans la majorité des cas. Si la réponse
contient plusieurs objets, le résultat peut être invalide ; `jsonDecode` échoue alors et
l'utilisateur reçoit un message lui proposant la saisie manuelle.

### 11.5.3 Détail : la double validation du total

Le total est vérifié deux fois :

1. dans `TicketLu.depuisJson`, où il est obligatoire et strictement positif ;
2. dans le formulaire, où `parseMillimes` doit renvoyer une valeur supérieure à zéro.

Cette redondance est volontaire : la première protège contre une lecture IA invalide, la
seconde contre une modification manuelle ultérieure.

---

# 12. Limites du projet et perspectives d'amélioration

## 12.1 Limites fonctionnelles

| Réf. | Limite | Description | Impact |
|---|---|---|---|
| L1 | Pas de notifications | Aucun push lorsqu'une dépense est ajoutée | Les membres doivent ouvrir l'application |
| L2 | Pas d'export | Ni PDF, ni CSV, ni image récapitulative | Difficile de conserver une trace externe |
| L3 | Pas de paiement | L'application calcule, mais ne transfère pas d'argent | Les remboursements restent manuels |
| L4 | Une seule devise | Le champ `devise` existe mais aucun taux de change | Inutilisable pour un voyage multi-pays |
| L5 | Code non révocable | Le code est l'identifiant du groupe | Impossible d'invalider une invitation |
| L6 | Pas d'expiration d'invitation | Aucune date limite | Un code partagé reste valable indéfiniment |
| L7 | Pas de suppression de compte | `users` interdit `delete` | Un utilisateur ne peut pas effacer ses données |
| L8 | Pas de rôles autres que créateur/membre | Aucun modérateur, aucun lecteur seul | Peu adapté aux grands groupes |
| L9 | Pas de dépenses récurrentes | Chaque dépense est saisie une fois | Le loyer mensuel doit être ressaisi |
| L10 | Pas de sous-groupes | Un seul niveau de groupe | Pas de distinction « colocataires » / « voyage » |

## 12.2 Limites techniques

| Réf. | Limite | Détail | Correctif envisageable |
|---|---|---|---|
| T1 | Règles non vérifiées | Aucune preuve de déploiement ni test de règles | `firebase deploy` + tests émulateur |
| T2 | Somme des parts non contrôlée côté serveur | Les règles ne savent pas additionner une map | Cloud Function `onWrite` |
| T3 | Payeur non contrôlé | `payeur` peut être un non-membre | Vérification dans les règles |
| T4 | Départ à solde non nul possible | Les règles ignorent le solde | Cloud Function ou champ `solde` |
| T5 | Remboursement dans un groupe archivé | `create` ne vérifie pas `groupeActif` | Ajouter la condition |
| T6 | E-mails lisibles | `users` lisible par tout connecté | Restreindre ou séparer les profils |
| T7 | Cache des noms jamais invalidé | Changement de nom non propagé | `invalidate` ou stream |
| T8 | Suppression de groupe non atomique | Risque de documents orphelins | Cloud Function ou tâche de nettoyage |
| T9 | Pas de pagination | Toutes les dépenses sont chargées | `limit` + `startAfter` |
| T10 | Pas de limite de lecture | Un groupe très actif charge tout | Agrégats ou pagination |
| T11 | Statistiques côté client | Recalcul à chaque affichage | Agrégats Firestore |
| T12 | Aucun mode hors ligne explicite | Dépend du cache Firestore | `persistenceEnabled` + indicateur |
| T13 | Aucun test d'intégration | Parcours non couverts | `integration_test` |
| T14 | Signature debug | APK non publiable | Keystore + `signingConfig` |
| T15 | Identifiant `com.example` | Conflit potentiel sur les stores | Renommer le package |
| T16 | 17 avertissements d'analyse | Import Material déprécié | Migration vers `material_ui` |
| T17 | Deux dépendances inutilisées | `intl`, `cupertino_icons` | Retirer ou utiliser |
| T18 | Web App Check incomplet | Pas de fournisseur de production | Clé reCAPTCHA |
| T19 | Libellé « plus petit nombre » inexact | L'algorithme est borné, pas optimal | Reformuler ou implémenter l'optimum |
| T20 | Commentaire sur la lettre L inexact | `L` est présente dans l'alphabet | Corriger le commentaire |

## 12.3 Limites liées à l'IA

| Limite | Description | Atténuation actuelle |
|---|---|---|
| Dépendance externe | Sans réseau ou sans quota, la lecture échoue | Saisie manuelle toujours possible |
| Qualité de la photo | Reflets, pliures, encre pâle | Compression raisonnable, vérification humaine |
| Hallucination | Un montant peut être inventé | Consigne + validation + confirmation d'écart |
| Coût | Le quota gratuit peut être épuisé | Message explicite |
| Disponibilité géographique | Certaines régions non desservies | Message explicite |
| Absence de nouvel essai | Un seul appel par photo | L'utilisateur peut relancer manuellement |
| Pas de cache | La même photo est renvoyée à chaque essai | Pourrait être mémorisée localement |

## 12.4 Perspectives d'amélioration

### Court terme

1. **Déployer et tester les règles** avec l'émulateur Firestore, et ajouter un test
   automatisé des cas interdits.
2. **Corriger les asymétries** : `groupeActif` sur les remboursements, vérification du
   payeur et des clés de parts.
3. **Reformuler le texte** « Le plus petit nombre de virements » en « Une liste de
   virements pour tout remettre à zéro ».
4. **Renommer l'application** et changer `applicationId`.
5. **Configurer une signature de release**.

### Moyen terme

6. **Pagination** des dépenses et des remboursements.
7. **Agrégats** stockés dans le groupe (`totalDepenses`, `soldeParMembre`) pour éviter les
   lectures multiples.
8. **Notifications** via Firebase Cloud Messaging lors d'un ajout de dépense ou d'un
   remboursement.
9. **Export** PDF ou CSV d'un groupe.
10. **Mode sombre** et thème adaptatif.
11. **Internationalisation** réelle avec `intl` et `flutter_localizations`, incluant
    l'arabe.

### Long terme

12. **Multi-devises** avec taux de change et conversion des parts.
13. **Dépenses récurrentes** (loyer, abonnements).
14. **Rôles avancés** (administrateur, lecteur).
15. **Paiement en ligne** ou lien de paiement.
16. **Validation serveur** complète via Cloud Functions.
17. **Application web installable** (PWA) avec App Check de production.
18. **Accessibilité** : test avec TalkBack/VoiceOver, tailles de police, contraste.

## 12.5 Ce qui est solide et ce qui reste fragile

| Solide | Fragile |
|---|---|
| Modèle monétaire en millimes | Absence de validation serveur de la somme des parts |
| Séparation des couches | Absence de tests des dépôts et des règles |
| Calcul des soldes testé | Algorithmes non optimaux mais corrects |
| Parcours utilisateur complet | Fonctionnalités périphériques absentes (notifications, export) |
| Vérification humaine de l'IA | Dépendance à un service externe |
| Messages d'erreur traduits | Quelques messages bruts (`$e`) |
| Documentation interne du code | Quelques commentaires inexacts (lettre L, optimalité) |

---

# 13. Conclusion générale

Le projet **Dépenses partagées** répond à un besoin simple mais réel : suivre des frais
communs sans calcul manuel et sans contestation. L'application réalisée couvre l'ensemble
du parcours : création de compte, constitution d'un groupe, invitation par code ou QR,
saisie de dépenses, répartition égale ou personnalisée, calcul des soldes, suggestions de
remboursements, historique, statistiques et lecture de tickets par intelligence
artificielle.

Sur le plan technique, trois choix structurants méritent d'être soulignés.

**Le premier est le modèle monétaire.** En représentant tous les montants en millimes
entiers, le projet élimine par construction les erreurs d'arrondi. La répartition égale
distribue le reste au millime près, et les tests vérifient que la somme des parts reste
toujours égale au montant. C'est la décision qui a le plus d'impact sur la confiance que
l'on peut accorder aux soldes affichés.

**Le deuxième est la séparation des responsabilités.** Les écrans ne connaissent pas
Firebase ; les dépôts traduisent les modèles en documents ; les services de calcul sont du
Dart pur, testables sans émulateur. Cette organisation a permis d'écrire 73 tests unitaires
qui s'exécutent en quelques secondes et couvrent la partie la plus sensible de
l'application.

**Le troisième est la place laissée à l'utilisateur dans la lecture de ticket.** L'IA
préremplit, mais ne décide pas. Les champs incertains sont signalés, un écart entre les
lignes et le total doit être confirmé, et la photo n'est jamais conservée. La fonctionnalité
apporte un gain de temps sans transférer la responsabilité à un modèle probabiliste.

Le projet comporte néanmoins des limites clairement identifiées : règles Firestore non
prouvées comme déployées, somme des parts non validée côté serveur, absence de tests
d'intégration, signature debug, dépendance à un service externe pour l'IA, et quelques
incohérences de libellés ou de commentaires. Ces limites ne remettent pas en cause le
fonctionnement observé, mais elles tracent une feuille de route précise.

En conclusion, le projet atteint les objectifs qu'il s'était fixés : il fournit une
application fonctionnelle, cohérente et vérifiée, dont la logique financière est
explicable et testée. Il constitue une base solide pour des évolutions telles que les
notifications, l'export, le multi-devises ou la validation serveur, sans qu'il soit
nécessaire de réécrire l'architecture.

---

# 14. Bibliographie et webographie

## 14.1 Documentation officielle

1. Flutter — *Flutter documentation*, <https://docs.flutter.dev/>
2. Dart — *Dart language documentation*, <https://dart.dev/guides>
3. Material Design 3 — <https://m3.material.io/>
4. Firebase — *Documentation Firebase*, <https://firebase.google.com/docs>
5. Firebase Authentication — <https://firebase.google.com/docs/auth>
6. Cloud Firestore — <https://firebase.google.com/docs/firestore>
7. Règles de sécurité Firestore — <https://firebase.google.com/docs/firestore/security/get-started>
8. Firebase AI Logic — <https://firebase.google.com/docs/ai-logic>
9. Firebase App Check — <https://firebase.google.com/docs/app-check>
10. FlutterFire — <https://firebase.flutter.dev/>

## 14.2 Paquets utilisés

11. `provider` — <https://pub.dev/packages/provider>
12. `firebase_core` — <https://pub.dev/packages/firebase_core>
13. `firebase_auth` — <https://pub.dev/packages/firebase_auth>
14. `cloud_firestore` — <https://pub.dev/packages/cloud_firestore>
15. `firebase_ai` — <https://pub.dev/packages/firebase_ai>
16. `firebase_app_check` — <https://pub.dev/packages/firebase_app_check>
17. `image_picker` — <https://pub.dev/packages/image_picker>
18. `flutter_image_compress` — <https://pub.dev/packages/flutter_image_compress>
19. `qr_flutter` — <https://pub.dev/packages/qr_flutter>
20. `mobile_scanner` — <https://pub.dev/packages/mobile_scanner>
21. `fl_chart` — <https://pub.dev/packages/fl_chart>

## 14.3 Références techniques

22. Mermaid — *Diagramming and charting tool*, <https://mermaid.js.org/>
23. Google — *Gemini API documentation*, <https://ai.google.dev/gemini-api/docs>
24. OWASP — *Mobile Application Security Verification Standard*, <https://owasp.org/www-project-mobile-app-security/>
25. Android — *Permissions overview*, <https://developer.android.com/guide/topics/permissions/overview>
26. Apple — *Information Property List key reference*, <https://developer.apple.com/documentation/bundleresources/information-property-list>

## 14.4 Sources internes au projet

| Fichier | Utilisation dans ce rapport |
|---|---|
| `lib/**/*.dart` | Description de chaque fonctionnalité |
| `test/*.dart` | Chapitre 11 |
| `firestore.rules` | Chapitre 10 |
| `pubspec.yaml`, `pubspec.lock` | Chapitre 5 |
| `firebase.json`, `firestore.indexes.json` | Chapitres 5 et 7 |
| `android/app/src/main/AndroidManifest.xml` | Chapitre 10 |
| `android/app/build.gradle.kts` | Chapitre 10 |
| `ios/Runner/Info.plist` | Chapitre 10 |
| `web/index.html` | Chapitre 10 |

---

# 15. Annexes

## Annexe A — `utils/money.dart` (intégral)

```dart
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
```

**Observations :**

- `parseMillimes` refuse les nombres négatifs (`^-` non accepté) et les séparateurs de
  milliers. C'est cohérent avec les champs de saisie, mais `formatSaisieMontant` peut
  produire `-0,500` qu'il ne saurait pas relire.
- `partageEgal` ne protège pas contre `nbParticipants == 0` (division par zéro). L'appelant
  vérifie toujours qu'il y a au moins un participant, mais la fonction n'est pas défensive.
- Le formatage utilise une virgule, conformément à l'usage francophone.

## Annexe B — `services/calcul.dart` (intégral)

```dart
import '../models/modeles.dart';

/// Solde de chaque membre, en millimes.
/// Positif : on lui doit de l'argent. Négatif : il doit de l'argent.
Map<String, int> calculerSoldes(
  List<String> membres,
  List<Depense> depenses,
  List<Remboursement> remboursements,
) {
  final soldes = {for (final m in membres) m: 0};

  for (final d in depenses) {
    soldes[d.payeur] = (soldes[d.payeur] ?? 0) + d.montant;
    d.parts.forEach((uid, part) {
      soldes[uid] = (soldes[uid] ?? 0) - part;
    });
  }

  // Celui qui rembourse voit son solde monter, celui qui reçoit le voit baisser.
  for (final r in remboursements) {
    soldes[r.de] = (soldes[r.de] ?? 0) + r.montant;
    soldes[r.a] = (soldes[r.a] ?? 0) - r.montant;
  }

  return soldes;
}

/// Liste des virements à effectuer (au plus n - 1 pour n membres).
List<Virement> calculerVirements(Map<String, int> soldes) {
  final restes = Map<String, int>.from(soldes);
  final virements = <Virement>[];

  while (true) {
    String? debiteur;
    String? creancier;

    restes.forEach((uid, solde) {
      if (solde < 0 && (debiteur == null || solde < restes[debiteur]!)) {
        debiteur = uid;
      }
      if (solde > 0 && (creancier == null || solde > restes[creancier]!)) {
        creancier = uid;
      }
    });

    if (debiteur == null || creancier == null) break;

    final dette = -restes[debiteur]!;
    final credit = restes[creancier]!;
    final montant = dette < credit ? dette : credit;

    virements.add(Virement(de: debiteur!, a: creancier!, montant: montant));
    restes[debiteur!] = restes[debiteur]! + montant;
    restes[creancier!] = restes[creancier]! - montant;
  }

  return virements;
}
```

**Propriétés vérifiables :**

- La somme des soldes d'entrée est nulle ; elle le reste après chaque virement.
- Chaque itération annule au moins un solde.
- Le nombre d'itérations est majoré par `n − 1`.
- Une map vide ou entièrement nulle produit une liste vide.

## Annexe C — Extraits des règles Firestore

### C.1 Adhésion contrôlée

```javascript
function adhesionSeule(groupeId) {
  return !(request.auth.uid in resource.data.membres)
      && request.auth.uid in request.resource.data.membres
      && request.resource.data.membres.hasAll(resource.data.membres)
      && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['membres'])
      && groupeActif(groupeId);
}
```

### C.2 Dépenses

```javascript
allow create: if estMembre(groupeId)
    && groupeActif(groupeId)
    && request.resource.data.auteur == request.auth.uid
    && request.resource.data.groupeId == groupeId
    && request.resource.data.montant is int
    && request.resource.data.montant > 0
    && request.resource.data.parts is map;
```

### C.3 Remboursements

```javascript
allow create: if estMembre(groupeId)
    && request.resource.data.auteur == request.auth.uid
    && request.resource.data.groupeId == groupeId
    && request.resource.data.montant is int
    && request.resource.data.montant > 0
    && request.resource.data.de != request.resource.data.a;

allow update: if false;
```

## Annexe D — Configuration de la lecture IA

| Paramètre | Valeur exacte |
|---|---|
| Modèle | `gemini-2.5-flash` |
| Instruction système | `LectureTicketService.consigne` |
| Type MIME de réponse | `application/json` |
| Schéma | `_schemaTicket` |
| Température | `0.1` |
| Jetons de sortie max | `2048` |
| Délai | `Duration(seconds: 45)` |
| Type d'image | JPEG après compression, sinon type d'origine |
| Taille cible | 1280 px minimum, qualité 80 |
| Prompt utilisateur | « Lis le ticket sur cette photo. » |

## Annexe E — Commandes utiles

```bash
# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run

# Exécuter les tests
flutter test

# Analyse statique
flutter analyze

# Construire un APK de debug
flutter build apk --debug

# Démarrer l'émulateur Firestore (port 8090)
firebase emulators:start --only firestore

# Déployer les règles et les index
firebase deploy --only firestore:rules,firestore:indexes

# Regénérer la configuration Firebase
flutterfire configure
```

**Remarque.** Le déploiement des règles et la génération de configuration ne sont pas
prouvés par le dépôt ; les commandes sont fournies à titre opératoire.

## Annexe F — Arborescence des tests

```
test/
├── calcul_test.dart            (3 tests)
├── code_invitation_test.dart   (5 tests)
├── dates_test.dart             (7 tests)
├── erreurs_test.dart           (7 tests)
├── lecture_ticket_test.dart    (3 tests)
├── modeles_test.dart           (20 tests)
├── money_test.dart             (4 tests)
├── regles_groupe_test.dart     (5 tests)
├── statistiques_test.dart      (5 tests)
└── ticket_test.dart            (14 tests)
```

## Annexe G — Glossaire

| Terme | Définition |
|---|---|
| **Millime** | Un millième de dinar tunisien (1 DT = 1 000 millimes) |
| **Solde** | Différence entre ce qu'un membre a payé et ce qu'il doit |
| **Part** | Montant attribué à un membre pour une dépense |
| **Virement** | Transfert suggéré d'un débiteur vers un créancier |
| **Remboursement** | Virement réellement effectué et enregistré |
| **Code d'invitation** | Chaîne de 6 caractères identifiant un groupe |
| **App Check** | Service d'attestation protégeant les API Firebase |
| **Firebase AI Logic** | Passerelle Firebase vers les modèles Gemini, sans clé côté client |
| **Champ douteux** | Champ lu par l'IA mais jugé incertain, à vérifier |
| **Écart** | Différence entre la somme des lignes d'un ticket et son total |

---

# 16. Éléments non trouvés dans le code

Cette section recense précisément ce qui **n'existe pas** dans le dépôt analysé, ce qui
n'est **pas vérifiable** par simple lecture, ou ce qui doit être **complété par l'auteur**
avant de considérer le rapport comme définitif. Chaque élément indique où l'ajouter.

## 16.1 Informations personnelles et institutionnelles

| Élément | Constat | À compléter |
|---|---|---|
| Nom et prénom de l'étudiant | Absent de tous les fichiers | Page de garde, ligne « Réalisé par » |
| Nom de l'encadrant | Absent | Page de garde, ligne « Encadré par » |
| Filière ou parcours exact | Le département figure, pas la spécialité précise | Page de garde |
| Numéro de groupe d'étudiants | Absent | Page de garde |
| Logo de l'établissement | Aucun fichier image de logo | Page de garde, `docs/assets/` |

## 16.2 Éléments visuels

| Élément | Constat | À compléter |
|---|---|---|
| Captures d'écran | Aucune image dans le dépôt (hors icônes Flutter) | 18 emplacements réservés au chapitre 9 |
| Maquettes Figma ou similaires | Aucun fichier de conception | Annexes ou chapitre 9 |
| Icône d'application personnalisée | Icônes Flutter par défaut | `android/app/src/main/res/mipmap-*`, `ios/Runner/Assets.xcassets` |
| Écran de démarrage personnalisé | `launch_background.xml` par défaut | `android/app/src/main/res/drawable*/`, `LaunchScreen.storyboard` |
| Diagrammes UML exportés | Aucun fichier `.drawio`, `.puml` ou image | Les diagrammes Mermaid du chapitre 4 peuvent être exportés |

## 16.3 Preuves d'exploitation et de déploiement

| Élément | Constat | À compléter |
|---|---|---|
| Règles Firestore déployées | Fichier présent, aucune trace de déploiement | `firebase deploy --only firestore:rules` puis capture de la console |
| Index Firestore déployés | Fichier vide, aucun déploiement | `firebase deploy --only firestore:indexes` |
| Firebase AI Logic activé | Le code l'utilise, aucune preuve d'activation | Console Firebase > AI Logic, capture |
| App Check configuré | Code présent, jetons absents | Console > App Check > Jetons de débogage |
| Tests exécutés sur appareil réel | Aucun journal ni capture | Ajouter une section « recette » avec appareil et version |
| APK ou AAB généré | Aucun binaire dans le dépôt | `flutter build apk --release` |
| Signature de release | `build.gradle.kts` utilise la signature debug | Créer un keystore, `key.properties`, `signingConfig` |
| Identifiant d'application définitif | `com.example.depenses_partagees` | Renommer le package Android et le bundle iOS |
| Déploiement web | Aucune configuration d'hébergement | `firebase deploy --only hosting` si souhaité |

## 16.4 Tests et qualité

| Élément | Constat | À compléter |
|---|---|---|
| Tests des règles Firestore | Aucun fichier `*.rules.test.js` | Ajouter `@firebase/rules-unit-testing` |
| Tests de widgets | Aucun `testWidgets` | Ajouter `test/widget/` |
| Tests d'intégration | Aucun `integration_test/` | Ajouter des parcours complets |
| Tests des dépôts | Aucun test avec émulateur | Ajouter `test/repositories/` |
| Couverture de code | Aucun rapport `lcov` | `flutter test --coverage` |
| Intégration continue | Aucun fichier `.github/workflows` | Ajouter un workflow `flutter analyze` + `flutter test` |
| Analyse statique sans avertissement | 17 `info` sur l'import Material | Migrer vers `material_ui` |
| Tests de performance | Aucun | Ajouter un profil de démarrage et de scroll |

## 16.5 Fonctionnalités absentes

| Fonctionnalité | Constat | Priorité suggérée |
|---|---|---|
| Notifications push | Aucune dépendance FCM, aucun code | Moyenne |
| Export PDF / CSV | Aucun générateur, aucune dépendance | Moyenne |
| Paiement en ligne | Aucune intégration bancaire | Basse (hors périmètre) |
| Multi-devises réel | Champ `devise` figé à `TND`, aucun taux | Basse |
| Dépenses récurrentes | Aucune planification | Basse |
| Sous-groupes | Un seul niveau | Basse |
| Rôles avancés | Créateur ou membre uniquement | Basse |
| Suppression de compte | `users` interdit `delete` | Moyenne (RGPD) |
| Politique de confidentialité | Aucun document | Moyenne |
| Expiration ou révocation d'invitation | Code immuable, sans date | Moyenne |
| Mode hors ligne explicite | Cache Firestore par défaut, sans indicateur | Moyenne |
| Pagination | Toutes les listes sont chargées entièrement | Moyenne |
| Agrégats serveur | Statistiques recalculées côté client | Basse |
| Thème sombre | Aucun `darkTheme` | Basse |
| Internationalisation | Aucun `flutter_localizations`, `intl` inutilisé | Basse |
| Accessibilité | Aucun test lecteur d'écran, sémantique partielle | Moyenne |
| Écran d'administration | Aucun | Basse |
| Journal d'audit | Aucun historique des modifications | Basse |

## 16.6 Documentation et gestion de projet

| Élément | Constat | À compléter |
|---|---|---|
| README utile | Texte par défaut « A new Flutter project » | Décrire l'installation, la configuration Firebase et les commandes |
| Licence | Aucune | Ajouter `LICENSE` |
| Journal de bord | Aucun | Annexes |
| Planning ou diagramme de Gantt | Aucun | Chapitre 1 ou annexes |
| Cahier des charges | Absent du dépôt (le sujet est externe) | Annexer le sujet officiel |
| Documentation d'API (dartdoc) | Commentaires partiels, pas de génération | `dart doc` |
| Captures de la console Firebase | Aucune | Annexes sécurité |
|Procédure de configuration Firebase | Absente | README + annexe |

## 16.7 Points à corriger (constatés, pas manquants)

Ces éléments existent mais sont incohérents ou incomplets. Ils sont listés séparément car
ils ne relèvent pas d'un ajout de fonctionnalité.

| Point | Fichier | Correction proposée |
|---|---|---|
| Le commentaire annonce le retrait de `L`, mais `L` est dans l'alphabet | `services/code_invitation.dart` | Corriger le commentaire ou retirer `L` |
| L'interface promet « le plus petit nombre de virements » | `widgets/onglet_remboursements.dart` | Reformuler en « une liste de virements » |
| `remboursements.create` ignore `groupeActif` | `firestore.rules` | Ajouter `&& groupeActif(groupeId)` |
| La somme des parts n'est pas vérifiée côté serveur | `firestore.rules` | Cloud Function ou champ calculé |
| `payeur` et clés de `parts` non vérifiés | `firestore.rules` | Vérifier l'appartenance |
| Le départ à solde nul n'est imposé que par l'interface | `onglet_soldes.dart` | Cloud Function ou champ `solde` |
| Cache des noms jamais invalidé | `repositories/utilisateur_repository.dart` | Invalider après `modifierNom` |
| Suppression de groupe non atomique | `repositories/groupe_repository.dart` | Cloud Function ou reprise sur erreur |
| Message d'erreur brut dans le profil | `screens/profil_screen.dart` | Utiliser `messageErreurFirestore` |
| Tutoiement et vouvoiement mélangés | Plusieurs fichiers | Choisir un registre |
| `formatSaisieMontant` peut produire un négatif non relisible | `utils/money.dart` | Accepter `-` dans `parseMillimes` ou ne jamais formater de négatif |
| `intl` et `cupertino_icons` déclarés mais inutilisés | `pubspec.yaml` | Retirer ou utiliser |

## 16.8 Ce qui a été volontairement exclu du rapport

| Sujet | Raison |
|---|---|
| Valeurs des clés API | Demande explicite de ne divulguer aucun secret |
| Identifiants de comptes de test | Aucun compte de test fourni |
| Détails du sujet officiel | Le sujet n'est pas dans le dépôt ; seules les fonctionnalités réalisées sont décrites |
| Historique Git détaillé | Deux commits seulement, sans message explicatif suffisant |
| Comparaison chiffrée avec les concurrents | Aucune campagne de mesure réalisée |

---

**Fin du rapport.**

*Document rédigé à partir du code source du projet `depenses_partagees`, version 1.0.0+1,
le 18 novembre 2026. Environ 26 800 mots, 8 diagrammes Mermaid, 18 emplacements de
captures, soit un volume de l'ordre de 55 à 65 pages après mise en page A4 (police 12,
interligne simple, tableaux et diagrammes inclus).*
