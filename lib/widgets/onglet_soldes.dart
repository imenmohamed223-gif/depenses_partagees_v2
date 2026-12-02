import 'package:flutter/material.dart';

import '../models/modeles.dart';
import '../services/calcul.dart';
import '../services/regles_groupe.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';
import 'noms_membres.dart';

/// Onglet « Soldes » : ce que chacun a payé, sa part, et son solde.
class OngletSoldes extends StatelessWidget {
  const OngletSoldes({
    super.key,
    required this.groupe,
    required this.depenses,
    required this.remboursements,
    required this.noms,
    required this.uid,
    required this.onQuitter,
  });

  final Groupe groupe;
  final List<Depense> depenses;
  final List<Remboursement> remboursements;
  final Map<String, String> noms;
  final String uid;
  final VoidCallback onQuitter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soldes = calculerSoldes(groupe.membres, depenses, remboursements);

    final totalPaye = {for (final membre in groupe.membres) membre: 0};
    final partDue = {for (final membre in groupe.membres) membre: 0};
    for (final depense in depenses) {
      totalPaye[depense.payeur] =
          (totalPaye[depense.payeur] ?? 0) + depense.montant;
      depense.parts.forEach((membre, part) {
        partDue[membre] = (partDue[membre] ?? 0) + part;
      });
    }

    final membres = [...groupe.membres]
      ..sort((a, b) => (soldes[b] ?? 0).compareTo(soldes[a] ?? 0));
    final monSolde = soldes[uid] ?? 0;
    final estCreateur = groupe.estCreateur(uid);
    final jePeuxQuitter = !estCreateur && peutQuitterGroupe(soldes, uid);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Solde positif : on te doit de l’argent. '
                    'Solde négatif : tu dois de l’argent.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final membre in membres)
          _CarteMembre(
            nom: nomDe(noms, membre),
            estMoi: membre == uid,
            paye: totalPaye[membre] ?? 0,
            part: partDue[membre] ?? 0,
            solde: soldes[membre] ?? 0,
          ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mon solde', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  formatDT(monSolde),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: monSolde > 0
                        ? Palette.soldePositif
                        : monSolde < 0
                        ? Palette.soldeNegatif
                        : Palette.soldeNul,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text('Quitter le groupe'),
                    onPressed: estCreateur ? null : onQuitter,
                  ),
                ),
                if (!jePeuxQuitter) ...[
                  const SizedBox(height: 8),
                  Text(
                    estCreateur
                        ? 'Le créateur ne peut pas quitter le groupe : '
                              'supprime-le depuis le menu.'
                        : monSolde < 0
                        ? 'Tu dois encore ${formatDT(-monSolde)} avant de pouvoir quitter.'
                        : 'On te doit encore ${formatDT(monSolde)} avant de pouvoir quitter.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CarteMembre extends StatelessWidget {
  const _CarteMembre({
    required this.nom,
    required this.estMoi,
    required this.paye,
    required this.part,
    required this.solde,
  });

  final String nom;
  final bool estMoi;
  final int paye;
  final int part;
  final int solde;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = solde > 0
        ? Palette.soldePositif
        : solde < 0
        ? Palette.soldeNegatif
        : Palette.soldeNul;
    final initiale = nom.trim().isEmpty ? '?' : nom.trim()[0].toUpperCase();

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: couleurAvatar(nom),
          foregroundColor: Palette.texte,
          child: Text(initiale),
        ),
        title: Text(estMoi ? '$nom (moi)' : nom),
        subtitle: Text('A payé ${formatDT(paye)} · Part ${formatDT(part)}'),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatDT(solde),
              style: theme.textTheme.titleSmall?.copyWith(
                color: couleur,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              solde == 0
                  ? 'à jour'
                  : estMoi
                  ? (solde > 0 ? 'on me doit' : 'je dois')
                  : (solde > 0 ? 'on lui doit' : 'doit'),
              style: theme.textTheme.labelSmall?.copyWith(color: couleur),
            ),
          ],
        ),
      ),
    );
  }
}
