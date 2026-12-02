import 'package:flutter/material.dart';

import '../models/modeles.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/money.dart';
import 'etat_vide.dart';
import 'noms_membres.dart';

/// Onglet « Dépenses » : la liste des dépenses du groupe, filtrable par
/// catégorie. Seul l'auteur d'une dépense peut la modifier ou la supprimer.
class OngletDepenses extends StatefulWidget {
  const OngletDepenses({
    super.key,
    required this.depenses,
    required this.noms,
    required this.uid,
    required this.onModifier,
    required this.onSupprimer,
  });

  final List<Depense> depenses;
  final Map<String, String> noms;
  final String uid;
  final void Function(Depense depense) onModifier;
  final void Function(Depense depense) onSupprimer;

  @override
  State<OngletDepenses> createState() => _OngletDepensesState();
}

class _OngletDepensesState extends State<OngletDepenses> {
  String? _categorie;

  @override
  Widget build(BuildContext context) {
    final depenses = _categorie == null
        ? widget.depenses
        : widget.depenses
              .where((depense) => depense.categorie == _categorie)
              .toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Toutes'),
                selected: _categorie == null,
                onSelected: (_) => setState(() => _categorie = null),
              ),
              for (final entree in libellesCategories.entries) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(entree.value),
                  selected: _categorie == entree.key,
                  onSelected: (_) => setState(
                    () => _categorie = _categorie == entree.key
                        ? null
                        : entree.key,
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: depenses.isEmpty
              ? EtatVide(
                  icone: Icons.receipt_long,
                  titre: _categorie == null
                      ? 'Aucune dépense'
                      : 'Aucune dépense dans cette catégorie',
                  message: _categorie == null
                      ? 'Appuie sur « Dépense » pour ajouter la première.'
                      : 'Choisis « Toutes » pour voir les autres dépenses.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: depenses.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final depense = depenses[index];
                    final peutModifier = depense.auteur == widget.uid;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: couleurAvatar(depense.categorie),
                        foregroundColor: Palette.texte,
                        child: Icon(iconeCategorie(depense.categorie)),
                      ),
                      title: Text(depense.libelle),
                      subtitle: Text(
                        'Payé par ${nomDe(widget.noms, depense.payeur)} · '
                        '${dateCourte(depense.date)} · '
                        '${depense.libelleCategorie}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatDT(depense.montant),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (peutModifier)
                            PopupMenuButton<String>(
                              tooltip: 'Actions',
                              onSelected: (action) {
                                if (action == 'modifier') {
                                  widget.onModifier(depense);
                                }
                                if (action == 'supprimer') {
                                  widget.onSupprimer(depense);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'modifier',
                                  child: Text('Modifier'),
                                ),
                                PopupMenuItem(
                                  value: 'supprimer',
                                  child: Text('Supprimer'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Icône associée à une catégorie de dépense.
IconData iconeCategorie(String categorie) {
  switch (categorie) {
    case 'courses':
      return Icons.shopping_cart;
    case 'restauration':
      return Icons.restaurant;
    case 'transport':
      return Icons.directions_car;
    case 'logement':
      return Icons.home;
    case 'factures':
      return Icons.receipt;
    case 'loisirs':
      return Icons.sports_esports;
    default:
      return Icons.category;
  }
}
