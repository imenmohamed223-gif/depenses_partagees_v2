import 'package:flutter/material.dart';

import '../models/modeles.dart';
import '../repositories/depense_repository.dart';
import '../repositories/remboursement_repository.dart';
import '../services/calcul.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';

/// Solde de l'utilisateur courant dans un groupe, affiché sur la liste des
/// groupes. Écoute les dépenses et remboursements du groupe en temps réel.
class SoldeGroupe extends StatefulWidget {
  const SoldeGroupe({super.key, required this.groupe, required this.uid});

  final Groupe groupe;
  final String uid;

  @override
  State<SoldeGroupe> createState() => _SoldeGroupeState();
}

class _SoldeGroupeState extends State<SoldeGroupe> {
  late final Stream<List<Depense>> _depenses = DepenseRepository()
      .observerDepenses(widget.groupe.id);
  late final Stream<List<Remboursement>> _remboursements =
      RemboursementRepository().observerRemboursements(widget.groupe.id);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<List<Depense>>(
      stream: _depenses,
      builder: (context, depensesSnap) {
        return StreamBuilder<List<Remboursement>>(
          stream: _remboursements,
          builder: (context, remboursementsSnap) {
            if (depensesSnap.hasError || remboursementsSnap.hasError) {
              return const Text('—');
            }
            final depenses = depensesSnap.data;
            final remboursements = remboursementsSnap.data;
            if (depenses == null || remboursements == null) {
              return const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            }

            final solde =
                calculerSoldes(
                  widget.groupe.membres,
                  depenses,
                  remboursements,
                )[widget.uid] ??
                0;
            final couleur = solde > 0
                ? Palette.soldePositif
                : solde < 0
                ? Palette.soldeNegatif
                : Palette.soldeNul;

            return Column(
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
                  'mon solde',
                  style: theme.textTheme.labelSmall?.copyWith(color: couleur),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
