import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/ticket.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/money.dart';

/// Données renvoyées au formulaire après vérification du ticket.
///
/// [ecartConfirme] vaut vrai si l'utilisateur a explicitement accepté un écart
/// entre la somme des lignes et le total.
class ResultatTicket {
  const ResultatTicket({required this.ticket, required this.ecartConfirme});

  final TicketLu ticket;
  final bool ecartConfirme;
}

/// Écran de vérification : photo, champs lus, écart éventuel et confirmation.
class VerificationTicketScreen extends StatefulWidget {
  const VerificationTicketScreen({
    super.key,
    required this.photo,
    required this.ticket,
  });

  final Uint8List photo;
  final TicketLu ticket;

  @override
  State<VerificationTicketScreen> createState() =>
      _VerificationTicketScreenState();
}

class _VerificationTicketScreenState extends State<VerificationTicketScreen> {
  bool _confirmeEcart = false;

  void _corriger() {
    Navigator.of(context)
        .pop(ResultatTicket(ticket: widget.ticket, ecartConfirme: false));
  }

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ticket = widget.ticket;

    return Scaffold(
      appBar: AppBar(title: const Text('Vérification du ticket')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'L’IA a prérempli ces informations. Vérifie-les avant de les '
            'utiliser : tu restes maître de la dépense.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 260),
              color: theme.colorScheme.surfaceContainerHighest,
              child: Image.memory(
                widget.photo,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Photo non enregistrée : elle sert uniquement à la lecture.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.storefront),
                  title: const Text('Commerce'),
                  subtitle: Text(ticket.commerce),
                ),
                ListTile(
                  leading: const Icon(Icons.event),
                  title: const Text('Date'),
                  subtitle: Text(dateCourte(ticket.date)),
                ),
                ListTile(
                  leading: const Icon(Icons.payments),
                  title: const Text('Total'),
                  subtitle: Text(formatDT(ticket.total)),
                ),
                ListTile(
                  leading: const Icon(Icons.category),
                  title: const Text('Catégorie'),
                  subtitle: Text(ticket.libelleCategorie),
                ),
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Devise'),
                  subtitle: Text(ticket.devise),
                ),
              ],
            ),
          ),
          if (ticket.aDesDoutes) ...[
            const SizedBox(height: 8),
            _CarteDoutes(ticket: ticket),
          ],
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lignes lues', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (ticket.lignes.isEmpty)
                    const Text(
                      'Aucune ligne lisible. Le total ne peut pas être '
                      'recoupé avec le détail des articles.',
                    )
                  else
                    for (final ligne in ticket.lignes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(child: Text(ligne.libelle)),
                            const SizedBox(width: 12),
                            Text(formatDT(ligne.montant)),
                          ],
                        ),
                      ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Somme des lignes',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        formatDT(ticket.sommeLignes),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        ticket.coherent ? Icons.check_circle : Icons.warning,
                        color: ticket.coherent
                            ? Palette.soldePositif
                            : theme.colorScheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ticket.coherent
                              ? 'La somme des lignes correspond au total.'
                              : 'La somme des lignes ne correspond pas au '
                                    'total.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (!ticket.coherent) ...[
            const SizedBox(height: 8),
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Écart de ${formatDT(ticket.ecartLignes.abs())}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onErrorContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'La somme des lignes est de '
                      '${formatDT(ticket.sommeLignes)} alors que le total lu '
                      'est de ${formatDT(ticket.total)}. Un ticket mal lu ne '
                      'doit pas être enregistré sans confirmation.',
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        'Je confirme le total malgré l’écart',
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                      value: _confirmeEcart,
                      onChanged: (valeur) {
                        setState(() => _confirmeEcart = valeur ?? false);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _corriger,
                  icon: const Icon(Icons.edit),
                  label: const Text('Corriger'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _valider,
                  icon: const Icon(Icons.check),
                  label: const Text('Valider'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '« Corriger » renvoie au formulaire pour modifier les champs. '
            '« Valider » utilise ces valeurs telles quelles.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CarteDoutes extends StatelessWidget {
  const _CarteDoutes({required this.ticket});

  final TicketLu ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                'Champs à vérifier : ${ticket.doutesLisibles}.',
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
}
