import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/modeles.dart';
import '../models/ticket.dart';
import '../repositories/depense_repository.dart';
import '../services/auth_service.dart';
import '../services/erreurs.dart';
import '../services/image_ticket.dart';
import '../services/lecture_ticket.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/money.dart';
import '../widgets/noms_membres.dart';
import 'verification_ticket_screen.dart';

/// Formulaire d'ajout ou de modification d'une dépense.
class NouvelleDepenseScreen extends StatefulWidget {
  const NouvelleDepenseScreen({
    super.key,
    required this.groupe,
    this.depenseExistante,
  });

  final Groupe groupe;
  final Depense? depenseExistante;

  @override
  State<NouvelleDepenseScreen> createState() => _NouvelleDepenseScreenState();
}

class _NouvelleDepenseScreenState extends State<NouvelleDepenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AuthService _auth = context.read<AuthService>();
  final _depot = DepenseRepository();
  final _libelle = TextEditingController();
  final _montant = TextEditingController();
  final Map<String, TextEditingController> _parts = {};
  final _picker = ImagePicker();

  late String _payeur;
  late String _categorie;
  late DateTime _date;
  late Set<String> _participants;
  bool _repartitionEgal = true;
  bool _enregistrement = false;

  /// Vrai pendant l'appel à l'IA : le formulaire reste utilisable mais on ne
  /// peut ni relancer un scan ni enregistrer tant que la réponse n'est pas là.
  bool _lectureEnCours = false;

  /// Champs que l'IA n'a pas lus avec certitude, à faire vérifier.
  Set<String> _champsDouteux = <String>{};

  /// Somme des lignes du ticket, en millimes. Null si aucune lecture IA n'a été
  /// appliquée : l'écart n'est alors pas affiché.
  int? _sommeLignesTicket;

  /// Confirmation explicite de l'utilisateur quand les lignes et le total lus
  /// ne correspondent pas.
  bool _ecartConfirme = false;

  LectureTicketService? _serviceLecture;

  LectureTicketService get _lecture =>
      _serviceLecture ??= LectureTicketService();

  /// Écart actuel entre les lignes lues et le montant saisi, si calculable.
  int? get _ecartCourant {
    final somme = _sommeLignesTicket;
    if (somme == null) return null;
    final montant = parseMillimes(_montant.text);
    if (montant == null) return null;
    return somme - montant;
  }

  @override
  void initState() {
    super.initState();
    final groupe = widget.groupe;
    final existante = widget.depenseExistante;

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

    final participants = existante == null
        ? groupe.membres.toSet()
        : existante.parts.keys.where(groupe.membres.contains).toSet();
    _participants = participants.isEmpty
        ? groupe.membres.toSet()
        : participants;

    _repartitionEgal = existante == null || _estRepartitionEgal(existante);

    for (final uid in groupe.membres) {
      _parts[uid] = TextEditingController(
        text: existante != null && !_repartitionEgal
            ? formatSaisieMontant(existante.parts[uid] ?? 0)
            : '',
      );
    }
  }

  @override
  void dispose() {
    _libelle.dispose();
    _montant.dispose();
    for (final controleur in _parts.values) {
      controleur.dispose();
    }
    super.dispose();
  }

  /// Vrai si les parts de [depense] sont une répartition égale (à l'ordre des
  /// participants près).
  bool _estRepartitionEgal(Depense depense) {
    if (depense.parts.isEmpty) return true;
    final reference = partageEgal(depense.montant, depense.parts.length)
      ..sort();
    final valeurs = depense.parts.values.toList()..sort();
    if (reference.length != valeurs.length) return false;
    for (var i = 0; i < reference.length; i++) {
      if (reference[i] != valeurs[i]) return false;
    }
    return true;
  }

  String? get _uid => _auth.utilisateurActuel?.uid;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Parts correspondant à la saisie actuelle (vides comptées comme zéro).
  Map<String, int> _partsActuelles() {
    final montant = parseMillimes(_montant.text) ?? 0;
    final participants = widget.groupe.membres
        .where(_participants.contains)
        .toList();

    if (_repartitionEgal) {
      if (participants.isEmpty || montant <= 0) return {};
      final parts = partageEgal(montant, participants.length);
      return {
        for (var i = 0; i < participants.length; i++) participants[i]: parts[i],
      };
    }

    return {
      for (final uid in participants)
        uid: parseMillimes(_parts[uid]?.text ?? '') ?? 0,
    };
  }

  /// Remplit les champs avec la répartition égale avant de passer en mode
  /// personnalisé, pour éviter de tout retaper.
  void _preparerRepartitionLibre() {
    final parts = _partsActuelles();
    for (final uid in widget.groupe.membres) {
      _parts[uid]?.text = formatSaisieMontant(parts[uid] ?? 0);
    }
  }

  void _basculerParticipant(String uid, bool? coche) {
    setState(() {
      if (coche ?? false) {
        _participants.add(uid);
      } else {
        _participants.remove(uid);
      }
    });
  }

  Future<void> _choisirDate() async {
    final choisie = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (choisie != null) {
      setState(() {
        _date = choisie;
        _champsDouteux.remove('date');
      });
    }
  }

  /// Propose l'appareil photo ou la galerie, puis lance la lecture par l'IA.
  Future<void> _scannerTicket() async {
    if (_lectureEnCours || _enregistrement) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Prendre une photo'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choisir dans la galerie'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
    if (source == null || !mounted) return;

    XFile? fichier;
    try {
      fichier = await _picker.pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 90,
      );
    } catch (_) {
      _snack(
        'Impossible d’ouvrir la photo. Réessaie ou saisis la dépense à la main.',
      );
      return;
    }
    if (fichier == null || !mounted) return;

    setState(() => _lectureEnCours = true);
    try {
      final photo = await preparerImageTicket(fichier);
      final ticket = await _lecture.lireTicket(
        photo.octets,
        mimeType: photo.mimeType,
      );
      if (!mounted) return;
      setState(() => _lectureEnCours = false);

      final resultat = await Navigator.of(context).push<ResultatTicket>(
        MaterialPageRoute(
          builder: (context) =>
              VerificationTicketScreen(photo: photo.octets, ticket: ticket),
        ),
      );
      if (resultat == null || !mounted) return;
      _appliquerTicket(resultat);
    } on LectureTicketException catch (e) {
      if (!mounted) return;
      setState(() => _lectureEnCours = false);
      _snack(e.message);
    } catch (e, pile) {
      debugPrint('LectureTicket (écran) : erreur inattendue : $e\n$pile');
      if (!mounted) return;
      setState(() => _lectureEnCours = false);
      _snack(
        'Lecture du ticket impossible. Réessaie ou saisis la dépense à la '
        'main.',
      );
    }
  }

  /// Préremplit le formulaire avec le ticket validé ou à corriger.
  void _appliquerTicket(ResultatTicket resultat) {
    final ticket = resultat.ticket;
    setState(() {
      _libelle.text = ticket.commerce;
      _montant.text = formatSaisieMontant(ticket.total);
      _categorie = ticket.categorie;
      _date = ticket.date;
      _champsDouteux = {...ticket.champsDouteux};
      _sommeLignesTicket = ticket.sommeLignes;
      _ecartConfirme = resultat.ecartConfirme;
      _repartitionEgal = true;
      _participants = widget.groupe.membres.toSet();
      for (final controleur in _parts.values) {
        controleur.text = '';
      }
    });
  }

  Future<void> _enregistrer() async {
    if (_lectureEnCours) return;
    if (!_formKey.currentState!.validate()) return;

    if (_participants.isEmpty) {
      _snack('Sélectionne au moins un participant.');
      return;
    }

    final uid = _uid;
    if (uid == null) {
      _snack('Tu dois être connecté pour enregistrer.');
      return;
    }

    final montant = parseMillimes(_montant.text);
    if (montant == null || montant <= 0) {
      _snack('Saisis un montant supérieur à zéro.');
      return;
    }

    final ecart = _ecartCourant;
    if (ecart != null && ecart != 0 && !_ecartConfirme) {
      _snack(
        'La somme des lignes du ticket ne correspond pas au total. Coche la '
        'case de confirmation ou corrige le montant.',
      );
      return;
    }

    final parts = _partsActuelles();
    final total = parts.values.fold(0, (somme, part) => somme + part);
    if (total != montant) {
      _snack(
        'La somme des parts (${formatDT(total)}) doit être égale au montant '
        '(${formatDT(montant)}).',
      );
      return;
    }

    final depense = Depense(
      id: widget.depenseExistante?.id ?? '',
      groupeId: widget.groupe.id,
      libelle: _libelle.text.trim(),
      montant: montant,
      payeur: _payeur,
      parts: parts,
      categorie: _categorie,
      date: _date,
      auteur: widget.depenseExistante?.auteur ?? uid,
    );

    setState(() => _enregistrement = true);
    try {
      if (widget.depenseExistante == null) {
        await _depot.ajouter(depense);
      } else {
        await _depot.modifier(depense);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _enregistrement = false);
      _snack(messageErreurFirestore(e));
    }
  }

  Widget _apercu(Map<String, String> noms) {
    final theme = Theme.of(context);
    final montant = parseMillimes(_montant.text) ?? 0;
    final parts = _partsActuelles();
    final total = parts.values.fold(0, (somme, part) => somme + part);
    final equilibre = montant > 0 && total == montant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aperçu de la répartition',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (parts.isEmpty)
              const Text('Sélectionne au moins un participant.')
            else
              for (final entry in parts.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(nomDe(noms, entry.key))),
                      Text(formatDT(entry.value)),
                    ],
                  ),
                ),
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total des parts',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  formatDT(total),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: equilibre
                        ? Palette.soldePositif
                        : theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            if (montant > 0 && !equilibre) ...[
              const SizedBox(height: 4),
              Text(
                total < montant
                    ? 'Il reste ${formatDT(montant - total)} à répartir.'
                    : 'Tu as dépassé le montant de '
                          '${formatDT(total - montant)}.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _carteScan(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Lire un ticket avec l’IA',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Prends une photo : les champs du formulaire seront préremplis. '
              'Tu vérifies et corriges avant d’enregistrer.',
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _lectureEnCours || _enregistrement
                  ? null
                  : _scannerTicket,
              icon: _lectureEnCours
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.document_scanner),
              label: Text(
                _lectureEnCours ? 'Lecture du ticket…' : 'Scanner un ticket',
              ),
            ),
            if (_lectureEnCours) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
              const SizedBox(height: 4),
              Text(
                'Envoi de la photo et lecture en cours. Tu peux annuler en '
                'quittant cet écran.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _carteDoutes(ThemeData theme) {
    return Card(
      color: Palette.avertissementFond,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: Palette.avertissement),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Champs à vérifier : ${_champsDouteux.map((code) => libellesChampsTicket[code] ?? code).join(', ')}. '
                'Corrige-les si besoin avant d’enregistrer.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Palette.avertissementTexte,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _carteEcart(ThemeData theme) {
    final ecart = _ecartCourant;
    final somme = _sommeLignesTicket;
    if (ecart == null || ecart == 0 || somme == null) {
      return const SizedBox.shrink();
    }

    return Card(
      color: theme.colorScheme.errorContainer,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.warning_amber,
              color: theme.colorScheme.onErrorContainer,
            ),
            title: Text(
              'Écart de ${formatDT(ecart.abs())} avec les lignes du ticket',
              style: TextStyle(
                color: theme.colorScheme.onErrorContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              'La somme des lignes lues est de ${formatDT(somme)}, alors que '
              'le montant saisi est de ${formatDT(parseMillimes(_montant.text) ?? 0)}.',
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
          ),
          CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Je confirme le montant malgré l’écart',
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
            value: _ecartConfirme,
            onChanged: (valeur) {
              setState(() => _ecartConfirme = valeur ?? false);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enModification = widget.depenseExistante != null;

    return NomsMembres(
      uids: widget.groupe.membres,
      builder: (noms) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              enModification ? 'Modifier la dépense' : 'Nouvelle dépense',
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (!enModification) ...[
                  _carteScan(theme),
                  const SizedBox(height: 12),
                ],
                if (_champsDouteux.isNotEmpty) ...[
                  _carteDoutes(theme),
                  const SizedBox(height: 12),
                ],
                if (_ecartCourant != null && _ecartCourant != 0) ...[
                  _carteEcart(theme),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _libelle,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Libellé',
                    hintText: 'Ex. Courses Carrefour',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    if (_champsDouteux.contains('commerce')) {
                      setState(() => _champsDouteux.remove('commerce'));
                    }
                  },
                  validator: (valeur) {
                    if (valeur == null || valeur.trim().isEmpty) {
                      return 'Donne un libellé à la dépense.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _montant,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Montant',
                    suffixText: 'DT',
                    hintText: 'Ex. 47,350',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    setState(() {
                      _champsDouteux.remove('total');
                      _ecartConfirme = false;
                    });
                  },
                  validator: (valeur) {
                    final montant = parseMillimes(valeur ?? '');
                    if (montant == null || montant <= 0) {
                      return 'Saisis un montant valide, supérieur à zéro.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _payeur,
                  decoration: const InputDecoration(
                    labelText: 'Payé par',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final uid in widget.groupe.membres)
                      DropdownMenuItem(
                        value: uid,
                        child: Text(nomDe(noms, uid)),
                      ),
                  ],
                  onChanged: (valeur) {
                    if (valeur != null) setState(() => _payeur = valeur);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('categorie-$_categorie'),
                  initialValue: _categorie,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final entree in libellesCategories.entries)
                      DropdownMenuItem(
                        value: entree.key,
                        child: Text(entree.value),
                      ),
                  ],
                  onChanged: (valeur) {
                    if (valeur != null) {
                      setState(() {
                        _categorie = valeur;
                        _champsDouteux.remove('categorie');
                      });
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: const Text('Date'),
                  subtitle: Text(dateCourte(_date)),
                  trailing: const Icon(Icons.edit),
                  onTap: _choisirDate,
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Participants',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(
                        () => _participants = widget.groupe.membres.toSet(),
                      ),
                      child: const Text('Tout'),
                    ),
                    TextButton(
                      onPressed: () => setState(_participants.clear),
                      child: const Text('Aucun'),
                    ),
                  ],
                ),
                for (final uid in widget.groupe.membres)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(nomDe(noms, uid)),
                    value: _participants.contains(uid),
                    onChanged: (coche) => _basculerParticipant(uid, coche),
                  ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Répartition égale'),
                  subtitle: const Text(
                    'Chaque participant paie la même part. Désactive pour '
                    'saisir les parts à la main.',
                  ),
                  value: _repartitionEgal,
                  onChanged: (valeur) {
                    setState(() {
                      if (!valeur && _repartitionEgal) {
                        _preparerRepartitionLibre();
                      }
                      _repartitionEgal = valeur;
                    });
                  },
                ),
                if (!_repartitionEgal) ...[
                  const SizedBox(height: 8),
                  Text('Part de chacun', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final uid in widget.groupe.membres)
                    if (_participants.contains(uid))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextFormField(
                          key: ValueKey('part-$uid'),
                          controller: _parts[uid],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: nomDe(noms, uid),
                            suffixText: 'DT',
                            border: const OutlineInputBorder(),
                          ),
                          validator: (valeur) {
                            if (valeur == null || valeur.trim().isEmpty) {
                              return null;
                            }
                            if (parseMillimes(valeur) == null) {
                              return 'Montant invalide.';
                            }
                            return null;
                          },
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                ],
                const SizedBox(height: 8),
                _apercu(noms),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _enregistrement || _lectureEnCours
                      ? null
                      : _enregistrer,
                  icon: _enregistrement
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    enModification
                        ? 'Enregistrer les modifications'
                        : 'Ajouter la dépense',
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
