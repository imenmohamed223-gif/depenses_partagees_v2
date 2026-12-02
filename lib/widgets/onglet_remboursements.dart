import 'package:flutter/material.dart';

import '../models/modeles.dart';
import '../services/calcul.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/money.dart';
import 'noms_membres.dart';

/// Onglet « Remboursements » : les virements suggérés pour remettre les
/// comptes à zéro, puis l'historique des remboursements déjà effectués.
class OngletRemboursements extends StatelessWidget {
  const OngletRemboursements({
    super.key,
    required this.groupe,
    required this.depenses,
    required this.remboursements,
    required this.noms,
    required this.uid,
    required this.onEnregistrer,
    required this.onSupprimer,
  });

  final Groupe groupe;
  final List<Depense> depenses;
  final List<Remboursement> remboursements;
  final Map<String, String> noms;
  final String uid;
  final void Function(Virement virement) onEnregistrer;
  final void Function(Remboursement remboursement) onSupprimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soldes = calculerSoldes(groupe.membres, depenses, remboursements);
    final virements = calculerVirements(soldes);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text('À régler', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Le plus petit nombre de virements pour que tout le monde soit à jour.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (virements.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Palette.soldePositif),
              title: Text('Tout le monde est à jour'),
              subtitle: Text('Aucun remboursement à faire.'),
            ),
          )
        else
          for (final virement in virements)
            Card(
              child: ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(
                  '${nomDe(noms, virement.de)} doit '
                  '${formatDT(virement.montant)} à '
                  '${nomDe(noms, virement.a)}',
                ),
                subtitle: const Text('Virement suggéré'),
                trailing: FilledButton.tonal(
                  onPressed: () => onEnregistrer(virement),
                  child: const Text('Payé'),
                ),
              ),
            ),
        const SizedBox(height: 24),
        Text('Historique', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (remboursements.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.history),
              title: Text('Aucun remboursement enregistré'),
              subtitle: Text(
                'Quand un virement est fait, enregistre-le pour mettre les '
                'soldes à jour.',
              ),
            ),
          )
        else
          for (final remboursement in remboursements)
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Palette.soldePositif),
                title: Text(
                  '${nomDe(noms, remboursement.de)} a remboursé '
                  '${formatDT(remboursement.montant)} à '
                  '${nomDe(noms, remboursement.a)}',
                ),
                subtitle: Text(
                  '${dateCourte(remboursement.date)} · enregistré par '
                  '${nomDe(noms, remboursement.auteur)}',
                ),
                trailing: remboursement.auteur == uid || groupe.estCreateur(uid)
                    ? IconButton(
                        tooltip: 'Supprimer ce remboursement',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => onSupprimer(remboursement),
                      )
                    : null,
              ),
            ),
      ],
    );
  }
}
