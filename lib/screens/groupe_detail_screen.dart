import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/modeles.dart';
import '../repositories/depense_repository.dart';
import '../repositories/groupe_repository.dart';
import '../repositories/remboursement_repository.dart';
import '../services/auth_service.dart';
import '../services/calcul.dart';
import '../services/erreurs.dart';
import '../services/regles_groupe.dart';
import '../utils/money.dart';
import '../widgets/dialogue_invitation.dart';
import '../widgets/dialogue_texte.dart';
import '../widgets/etat_vide.dart';
import '../widgets/noms_membres.dart';
import '../widgets/onglet_depenses.dart';
import '../widgets/onglet_remboursements.dart';
import '../widgets/onglet_soldes.dart';
import '../widgets/onglet_statistiques.dart';
import 'nouvelle_depense_screen.dart';

/// Détail d'un groupe : dépenses, soldes, remboursements et statistiques.
class GroupeDetailScreen extends StatefulWidget {
  const GroupeDetailScreen({super.key, required this.groupeId});

  final String groupeId;

  @override
  State<GroupeDetailScreen> createState() => _GroupeDetailScreenState();
}

class _GroupeDetailScreenState extends State<GroupeDetailScreen> {
  late final AuthService _auth = context.read<AuthService>();
  final _groupes = GroupeRepository();
  final _depenses = DepenseRepository();
  final _remboursements = RemboursementRepository();

  /// Vrai pendant et après le départ du groupe : évite d'afficher une erreur
  /// de permission quand le flux du groupe n'est plus lisible.
  bool _enSortie = false;

  String? get _uid => _auth.utilisateurActuel?.uid;

  late final Stream<Groupe?> _groupeStream = _groupes.observerGroupe(
    widget.groupeId,
  );
  late final Stream<List<Depense>> _depensesStream = _depenses.observerDepenses(
    widget.groupeId,
  );
  late final Stream<List<Remboursement>> _remboursementsStream = _remboursements
      .observerRemboursements(widget.groupeId);

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirmer({
    required String titre,
    required String message,
    String texteConfirmer = 'Confirmer',
    bool destructif = false,
  }) async {
    final reponse = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(titre),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: destructif
                  ? FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    )
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(texteConfirmer),
            ),
          ],
        );
      },
    );
    return reponse ?? false;
  }

  Future<void> _ajouterDepense(Groupe groupe) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NouvelleDepenseScreen(groupe: groupe)),
    );
  }

  Future<void> _modifierDepense(Groupe groupe, Depense depense) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            NouvelleDepenseScreen(groupe: groupe, depenseExistante: depense),
      ),
    );
  }

  Future<void> _supprimerDepense(Groupe groupe, Depense depense) async {
    final ok = await _confirmer(
      titre: 'Supprimer la dépense ?',
      message:
          '« ${depense.libelle} » (${formatDT(depense.montant)}) sera '
          'définitivement supprimée.',
      texteConfirmer: 'Supprimer',
      destructif: true,
    );
    if (!ok || !mounted) return;

    try {
      await _depenses.supprimer(groupeId: groupe.id, depenseId: depense.id);
      _snack('Dépense supprimée.');
    } catch (e) {
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _enregistrerVirement(Groupe groupe, Virement virement) async {
    final uid = _uid;
    if (uid == null) return;

    final ok = await _confirmer(
      titre: 'Enregistrer le remboursement ?',
      message:
          'Le virement de ${formatDT(virement.montant)} sera ajouté à '
          'l’historique et les soldes seront mis à jour.',
      texteConfirmer: 'Enregistrer',
    );
    if (!ok || !mounted) return;

    try {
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
      _snack('Remboursement enregistré.');
    } catch (e) {
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _supprimerRemboursement(Remboursement remboursement) async {
    final ok = await _confirmer(
      titre: 'Supprimer le remboursement ?',
      message:
          'Le remboursement de ${formatDT(remboursement.montant)} sera '
          'supprimé et les soldes seront recalculés.',
      texteConfirmer: 'Supprimer',
      destructif: true,
    );
    if (!ok || !mounted) return;

    try {
      await _remboursements.supprimer(
        groupeId: remboursement.groupeId,
        remboursementId: remboursement.id,
      );
      _snack('Remboursement supprimé.');
    } catch (e) {
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _renommerGroupe(Groupe groupe) async {
    final nom = await demanderTexte(
      context: context,
      titre: 'Renommer le groupe',
      label: 'Nom du groupe',
      valeurInitiale: groupe.nom,
      texteValider: 'Renommer',
      maxLength: longueurMaxNomGroupe,
      valider: validerNomGroupe,
    );
    if (nom == null || !mounted) return;

    try {
      await _groupes.renommerGroupe(groupeId: groupe.id, nom: nom);
      _snack('Groupe renommé.');
    } catch (e) {
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _changerArchivage(Groupe groupe, {required bool archive}) async {
    final ok = await _confirmer(
      titre: archive ? 'Archiver le groupe ?' : 'Désarchiver le groupe ?',
      message: archive
          ? '« ${groupe.nom} » restera consultable par ses membres, mais il '
                'ne sera plus possible d’y ajouter des dépenses ni de le '
                'rejoindre avec son code.'
          : '« ${groupe.nom} » redeviendra actif : les membres pourront de '
                'nouveau ajouter des dépenses.',
      texteConfirmer: archive ? 'Archiver' : 'Désarchiver',
    );
    if (!ok || !mounted) return;

    try {
      await _groupes.changerArchivage(groupeId: groupe.id, archive: archive);
      _snack(archive ? 'Groupe archivé.' : 'Groupe désarchivé.');
    } catch (e) {
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _quitterGroupe(
    Groupe groupe,
    List<Depense> depenses,
    List<Remboursement> remboursements,
  ) async {
    final uid = _uid;
    if (uid == null) return;

    if (groupe.estCreateur(uid)) {
      _snack(
        'Le créateur ne peut pas quitter le groupe. '
        'Tu peux le supprimer depuis le menu.',
      );
      return;
    }

    final soldes = calculerSoldes(groupe.membres, depenses, remboursements);
    final solde = soldes[uid] ?? 0;
    if (solde < 0) {
      _snack('Tu dois encore ${formatDT(-solde)}.');
      return;
    }
    if (solde > 0) {
      _snack('On te doit encore ${formatDT(solde)}.');
      return;
    }

    final ok = await _confirmer(
      titre: 'Quitter le groupe ?',
      message:
          'Tu ne verras plus les dépenses de « ${groupe.nom} ». Ton solde est '
          'nul, tu peux partir sans rien devoir.',
      texteConfirmer: 'Quitter',
    );
    if (!ok || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _enSortie = true);
    try {
      await _groupes.quitterGroupe(groupeId: groupe.id, uid: uid);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Tu as quitté le groupe.')),
      );
    } catch (e) {
      debugPrint('Erreur quitter groupe: $e');
      if (mounted) setState(() => _enSortie = false);
      _snack(messageErreurFirestore(e));
    }
  }

  /// Appelée depuis la barre du haut : charge les données puis vérifie le solde.
  Future<void> _quitterDepuisBarre(Groupe groupe) async {
    try {
      final depenses = await _depensesStream.first;
      final remboursements = await _remboursementsStream.first;
      if (!mounted) return;
      await _quitterGroupe(groupe, depenses, remboursements);
    } catch (e) {
      debugPrint('Erreur chargement avant départ: $e');
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _supprimerGroupe(Groupe groupe) async {
    final ok = await _confirmer(
      titre: 'Supprimer le groupe ?',
      message:
          '« ${groupe.nom} », ses dépenses et ses remboursements seront '
          'définitivement supprimés. Cette action est irréversible.',
      texteConfirmer: 'Supprimer',
      destructif: true,
    );
    if (!ok || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _groupes.supprimerGroupe(groupe.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Groupe supprimé.')));
    } catch (e) {
      _snack(messageErreurFirestore(e));
    }
  }

  Widget _corpsErreur(Object erreur) {
    return EtatVide(
      icone: Icons.cloud_off,
      titre: 'Impossible de charger le groupe',
      message: messageErreurFirestore(erreur),
    );
  }

  Widget _bandeauArchive(BuildContext context, Groupe groupe) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: theme.colorScheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.archive, color: theme.colorScheme.onSecondaryContainer),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Groupe archivé : consultation seule, les nouvelles dépenses '
              'sont désactivées.',
            ),
          ),
          if (groupe.estCreateur(_uid ?? ''))
            TextButton(
              onPressed: () => _changerArchivage(groupe, archive: false),
              child: const Text('Désarchiver'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null || _enSortie) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return StreamBuilder<Groupe?>(
      stream: _groupeStream,
      builder: (context, groupeSnapshot) {
        if (groupeSnapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Groupe')),
            body: _corpsErreur(groupeSnapshot.error!),
          );
        }
        if (groupeSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final groupe = groupeSnapshot.data;
        if (groupe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Groupe')),
            body: const EtatVide(
              icone: Icons.group_off,
              titre: 'Ce groupe n’existe plus',
              message: 'Il a peut-être été supprimé par son créateur.',
            ),
          );
        }

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(groupe.nom),
              actions: [
                IconButton(
                  tooltip: 'Inviter des amis',
                  icon: const Icon(Icons.qr_code_2),
                  onPressed: () => afficherInvitation(context, groupe),
                ),
                if (!groupe.estCreateur(uid))
                  IconButton(
                    tooltip: 'Quitter le groupe',
                    icon: const Icon(Icons.exit_to_app),
                    onPressed: () => _quitterDepuisBarre(groupe),
                  ),
                if (groupe.estCreateur(uid))
                  PopupMenuButton<String>(
                    tooltip: 'Gérer le groupe',
                    onSelected: (action) {
                      if (action == 'renommer') _renommerGroupe(groupe);
                      if (action == 'archiver') {
                        _changerArchivage(groupe, archive: true);
                      }
                      if (action == 'desarchiver') {
                        _changerArchivage(groupe, archive: false);
                      }
                      if (action == 'supprimer') _supprimerGroupe(groupe);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'renommer',
                        child: Text('Renommer le groupe'),
                      ),
                      PopupMenuItem(
                        value: groupe.archive ? 'desarchiver' : 'archiver',
                        child: Text(
                          groupe.archive
                              ? 'Désarchiver le groupe'
                              : 'Archiver le groupe',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'supprimer',
                        child: Text('Supprimer le groupe'),
                      ),
                    ],
                  ),
              ],
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Dépenses'),
                  Tab(text: 'Soldes'),
                  Tab(text: 'Remboursements'),
                  Tab(text: 'Statistiques'),
                ],
              ),
            ),
            floatingActionButton: groupe.archive
                ? null
                : FloatingActionButton.extended(
                    onPressed: () => _ajouterDepense(groupe),
                    icon: const Icon(Icons.add),
                    label: const Text('Dépense'),
                  ),
            body: Column(
              children: [
                if (groupe.archive) _bandeauArchive(context, groupe),
                Expanded(
                  child: StreamBuilder<List<Depense>>(
                    stream: _depensesStream,
                    builder: (context, depensesSnapshot) {
                      if (depensesSnapshot.hasError) {
                        return _corpsErreur(depensesSnapshot.error!);
                      }
                      return StreamBuilder<List<Remboursement>>(
                        stream: _remboursementsStream,
                        builder: (context, remboursementsSnapshot) {
                          if (remboursementsSnapshot.hasError) {
                            return _corpsErreur(remboursementsSnapshot.error!);
                          }
                          final chargementDepenses =
                              depensesSnapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !depensesSnapshot.hasData;
                          final chargementRemboursements =
                              remboursementsSnapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !remboursementsSnapshot.hasData;
                          if (chargementDepenses || chargementRemboursements) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          final depenses = depensesSnapshot.data ?? const [];
                          final remboursements =
                              remboursementsSnapshot.data ?? const [];

                          return NomsMembres(
                            uids: groupe.membres,
                            builder: (noms) {
                              return TabBarView(
                                children: [
                                  OngletDepenses(
                                    depenses: depenses,
                                    noms: noms,
                                    uid: uid,
                                    onModifier: (depense) =>
                                        _modifierDepense(groupe, depense),
                                    onSupprimer: (depense) =>
                                        _supprimerDepense(groupe, depense),
                                  ),
                                  OngletSoldes(
                                    groupe: groupe,
                                    depenses: depenses,
                                    remboursements: remboursements,
                                    noms: noms,
                                    uid: uid,
                                    onQuitter: () => _quitterGroupe(
                                      groupe,
                                      depenses,
                                      remboursements,
                                    ),
                                  ),
                                  OngletRemboursements(
                                    groupe: groupe,
                                    depenses: depenses,
                                    remboursements: remboursements,
                                    noms: noms,
                                    uid: uid,
                                    onEnregistrer: (virement) =>
                                        _enregistrerVirement(groupe, virement),
                                    onSupprimer: _supprimerRemboursement,
                                  ),
                                  OngletStatistiques(depenses: depenses),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}