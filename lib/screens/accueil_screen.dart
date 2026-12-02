import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/modeles.dart';
import '../repositories/groupe_repository.dart';
import '../services/auth_service.dart';
import '../services/code_invitation.dart';
import '../services/erreurs.dart';
import '../services/regles_groupe.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogue_invitation.dart';
import '../widgets/dialogue_texte.dart';
import '../widgets/etat_vide.dart';
import '../widgets/solde_groupe.dart';
import 'groupe_detail_screen.dart';
import 'profil_screen.dart';
import 'scanner_invitation_screen.dart';

/// Écran « Mes groupes » : liste des groupes du membre connecté.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  late final AuthService _auth = context.read<AuthService>();
  final _groupes = GroupeRepository();

  bool _afficherArchives = false;

  String? _streamUid;
  Stream<List<Groupe>>? _groupesStream;

  String? get _uid => _auth.utilisateurActuel?.uid;

  Stream<List<Groupe>>? _streamPour(String? uid) {
    if (uid == null) return null;
    if (_streamUid == uid && _groupesStream != null) return _groupesStream;
    _streamUid = uid;
    _groupesStream = _groupes.mesGroupes(uid);
    return _groupesStream;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _ouvrirActions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.group_add),
                title: const Text('Créer un groupe'),
                subtitle: const Text('Tu en seras le créateur.'),
                onTap: () {
                  Navigator.of(context).pop();
                  _creerGroupe();
                },
              ),
              ListTile(
                leading: const Icon(Icons.keyboard),
                title: const Text('Rejoindre avec un code'),
                subtitle: const Text('Saisir un code de 6 caractères.'),
                onTap: () {
                  Navigator.of(context).pop();
                  _rejoindreGroupe();
                },
              ),
              ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: const Text('Scanner un QR code'),
                subtitle: const Text('Avec la caméra du téléphone.'),
                onTap: () {
                  Navigator.of(context).pop();
                  _scannerGroupe();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _creerGroupe() async {
    final uid = _uid;
    if (uid == null) return;

    final nom = await demanderTexte(
      context: context,
      titre: 'Créer un groupe',
      label: 'Nom du groupe',
      hint: 'Ex. Colocation, Voyage à Djerba…',
      texteValider: 'Créer',
      maxLength: longueurMaxNomGroupe,
      valider: validerNomGroupe,
    );
    if (nom == null || !mounted) return;

    _afficherProgression();
    try {
      final groupe = await _groupes.creerGroupe(nom: nom, createur: uid);
      if (!mounted) return;
      Navigator.of(context).pop();
      await afficherInvitation(context, groupe);
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _snack(messageErreurFirestore(e));
    }
  }

  Future<void> _rejoindreGroupe() async {
    final uid = _uid;
    if (uid == null) return;

    final code = await demanderTexte(
      context: context,
      titre: 'Rejoindre un groupe',
      label: 'Code d’invitation',
      hint: 'Ex. K7M2QP',
      texteValider: 'Rejoindre',
      maxLength: longueurCodeInvitation,
      textCapitalization: TextCapitalization.characters,
      valider: (saisie) {
        if (!codeInvitationValide(normaliserCode(saisie))) {
          return 'Saisis les $longueurCodeInvitation caractères du code.';
        }
        return null;
      },
    );
    if (code == null || !mounted) return;
    await _rejoindreAvecCode(code);
  }

  /// Ouvre la caméra puis rejoint le groupe dont le QR code a été lu.
  Future<void> _scannerGroupe() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScannerInvitationScreen()),
    );
    if (code == null || !mounted) return;
    await _rejoindreAvecCode(code);
  }

  Future<void> _rejoindreAvecCode(String code) async {
    final uid = _uid;
    if (uid == null) return;

    _afficherProgression();
    try {
      final groupe = await _groupes.rejoindreGroupe(code: code, uid: uid);
      if (!mounted) return;
      Navigator.of(context).pop();
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GroupeDetailScreen(groupeId: groupe.id),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _snack(messageErreurFirestore(e));
    }
  }

  void _afficherProgression() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  void _ouvrirGroupe(Groupe groupe) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GroupeDetailScreen(groupeId: groupe.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    final stream = _streamPour(uid);

    if (uid == null || stream == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_afficherArchives ? 'Groupes archivés' : 'Mes groupes'),
        actions: [
          IconButton(
            tooltip: _afficherArchives
                ? 'Masquer les archives'
                : 'Afficher les archives',
            icon: Icon(
              _afficherArchives ? Icons.unarchive : Icons.archive_outlined,
            ),
            onPressed: () =>
                setState(() => _afficherArchives = !_afficherArchives),
          ),
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ProfilScreen())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ouvrirActions,
        icon: const Icon(Icons.add),
        label: const Text('Groupe'),
      ),
      body: StreamBuilder<List<Groupe>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EtatVide(
              icone: Icons.cloud_off,
              titre: 'Impossible de charger tes groupes',
              message: messageErreurFirestore(snapshot.error!),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final groupes = (snapshot.data ?? const <Groupe>[])
              .where(
                (groupe) =>
                    _afficherArchives ? groupe.archive : !groupe.archive,
              )
              .toList();
          if (groupes.isEmpty) {
            if (_afficherArchives) {
              return EtatVide(
                icone: Icons.archive_outlined,
                titre: 'Aucun groupe archivé',
                message:
                    'Un créateur peut archiver un groupe terminé depuis le '
                    'menu du groupe.',
                actions: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.groups),
                    label: const Text('Revenir à mes groupes'),
                    onPressed: () => setState(() => _afficherArchives = false),
                  ),
                ],
              );
            }
            return EtatVide(
              icone: Icons.groups,
              titre: 'Aucun groupe pour le moment',
              message:
                  'Crée un groupe pour commencer, ou rejoins celui d’un ami '
                  'avec son code d’invitation.',
              actions: [
                FilledButton.icon(
                  icon: const Icon(Icons.group_add),
                  label: const Text('Créer un groupe'),
                  onPressed: _creerGroupe,
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Rejoindre un groupe'),
                  onPressed: _rejoindreGroupe,
                ),
              ],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            itemCount: groupes.length,
            itemBuilder: (context, index) {
              final groupe = groupes[index];
              final initiale = groupe.nom.trim().isEmpty
                  ? '?'
                  : groupe.nom.trim()[0].toUpperCase();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: couleurAvatar(groupe.nom),
                    foregroundColor: Palette.texte,
                    child: Text(initiale),
                  ),
                  title: Text(groupe.nom),
                  subtitle: Text(
                    '${groupe.membres.length} membre(s) · '
                    'code ${groupe.codeInvitation}'
                    '${groupe.archive ? ' · archivé' : ''}',
                  ),
                  trailing: SoldeGroupe(groupe: groupe, uid: uid),
                  onTap: () => _ouvrirGroupe(groupe),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
